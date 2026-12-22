extends Node3D

const Rules = preload("res://scripts/combat.gd")
const Progress = preload("res://scripts/progression.gd")
const Art = preload("res://scripts/art.gd")
const World = preload("res://scripts/world.gd")
const Enemy = preload("res://scripts/enemy.gd")
const HUD = preload("res://scripts/hud.gd")
const Character = preload("res://scripts/character.gd")

var combat = Rules.new()
var progression = Progress.new()
var hero: Node3D
var hero_visual: Node3D
var ally: Node3D
var ally_visual: Node3D
var camera: Camera3D
var hud: CanvasLayer
var enemies: Array = []
var pickups: Array = []
var effects: Array = []
var barriers: Array = []
var cooldowns := {"taunt":0.0,"air":0.0,"prison":0.0,"bash":0.0,"focus":0.0,"potion":0.0}
var yaw := 0.0
var pitch := 0.48
var facing := Vector3.FORWARD
var running := false
var paused := false
var wheel := false
var selected: Node3D
var ally_hp := 140.0
var ally_cooldown := 0.0
var command := "Focus"
var fear := false
var courage := 0
var stage := 0
var defeated := 0
var potions := 3
var herbs := 0
var absorb_time := 0.0
var notice := ""
var notice_time := 0.0
var hit_stop := 0.0
var elapsed := 0.0
var footsteps := 0.0
var result := ""
var audio: AudioStreamPlayer
var scenery: Node3D
var campaign = preload("res://scripts/campaign.gd").new()
var shop := false
var muted := false
var core_collected := false

func _ready() -> void:
	scenery = Node3D.new()
	add_child(scenery)
	World.build(scenery)
	campaign.game = self
	hero = Node3D.new()
	add_child(hero)
	hero.position = Vector3(0,0,10)
	hero_visual = Character.new()
	hero.add_child(hero_visual)
	hero_visual.build(false)
	Art.ring(hero,0.65,Color("9bdfbc"))
	ally = Node3D.new()
	add_child(ally)
	ally.position = Vector3(2,0,11)
	ally_visual = Character.new()
	ally.add_child(ally_visual)
	ally_visual.build(true)
	camera = Camera3D.new()
	add_child(camera)
	camera.fov = 62
	camera.far = 180
	update_camera(1)
	progression.load_progress()
	for item in [["Medicinal Herb",Vector3(-4,0,9)],["Rusted Pipe",Vector3(4,0,7)],["Iron Ore",Vector3(5,0,12)]]:
		spawn_pickup(item[0],item[1])
	hud = HUD.new()
	hud.game = self
	add_child(hud)
	audio = AudioStreamPlayer.new()
	add_child(audio)
	if "--smoke" in OS.get_cmdline_user_args():
		start_run()
		get_tree().create_timer(2).timeout.connect(func(): get_tree().quit())
	if "--capture" in OS.get_cmdline_user_args():
		start_run()
		get_tree().create_timer(1).timeout.connect(capture)

func capture() -> void:
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://../first-oath-preview.png"))
	get_tree().quit()

func start_run(continue_saved: bool = false) -> void:
	running = true
	paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	combat.parry_window = 0.35 if hud.story.button_pressed else 0.22
	if continue_saved and progression.checkpoint >= 3:
		campaign.restore()
	else:
		campaign.reset_inventory()
		spawn_enemy("balloon",Vector3(0,0,0))
		spawn_enemy("balloon",Vector3(5,0,-3))
		spawn_enemy("balloon",Vector3(-5,0,-5))
	message("Absorb the camp supplies with E. Protect Raphtalia; she is your sword.")
	hud.menu.hide()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and running:
		pause_game(true)

func pause_game(value: bool) -> void:
	paused = value
	shop = false
	wheel = false
	combat.guard(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if value else Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE and running and result.is_empty():
			pause_game(not paused)
			return
		if not running or paused or shop or not result.is_empty():
			return
		match event.keycode:
			KEY_Q: cast("taunt")
			KEY_F: cast("air")
			KEY_R: cast("prison")
			KEY_H: drink_potion()
			KEY_C: craft()
			KEY_1:
				command = "Focus"
				focus_strike()
			KEY_2: command = "Flank"
			KEY_3: command = "Regroup"
			KEY_4: combo()
			KEY_TAB: wheel = true
			KEY_T: cycle_target()
			KEY_B:
				if stage == 3:
					shop = not shop
					combat.guard(false)
					Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if shop else Input.MOUSE_MODE_CAPTURED
			KEY_N:
				if stage == 3 and not shop: campaign.begin_wave()
			KEY_M:
				muted = not muted
				audio.volume_db = -80 if muted else 0
	if event is InputEventKey and event.keycode == KEY_TAB and not event.pressed:
		wheel = false
	if not running or paused or shop or not result.is_empty():
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED and not wheel:
		yaw -= event.relative.x * 0.003
		pitch = clampf(pitch + event.relative.y * 0.002,0.15,0.85)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			combat.guard(event.pressed)
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			bash()
		if wheel and event.pressed:
			if event.button_index == MOUSE_BUTTON_WHEEL_UP:
				equip_next(1)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				equip_next(-1)

func _physics_process(delta: float) -> void:
	if not running or paused or shop or not result.is_empty():
		return
	var dt := delta * (0.15 if wheel else 1.0)
	if hit_stop > 0:
		hit_stop -= delta
		dt *= 0.05
	elapsed += dt
	combat.tick(dt)
	combat.max_hp = 180 + progression.bonus("bonus_hp")
	for key in cooldowns:
		cooldowns[key] = maxf(0,cooldowns[key]-dt)
	notice_time -= delta
	var movement := Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	var world_move := Vector3(movement.x,0,movement.y).rotated(Vector3.UP,yaw).normalized()
	var speed := 3.0 if combat.guard_held else (7.0 if Input.is_physical_key_pressed(KEY_SHIFT) else 5.0)
	if combat.recovery > 0:
		speed *= 0.15
	var next_position := hero.position + world_move * speed * dt
	if not campaign.obstructed(next_position): hero.position = next_position
	hero.position.x = clampf(hero.position.x,-18,18)
	hero.position.z = clampf(hero.position.z,-19,17)
	if not is_instance_valid(selected) or selected.hp <= 0:
		selected = nearest_enemy(hero.position)
	if combat.guard_held:
		facing = Vector3.FORWARD.rotated(Vector3.UP,yaw)
	elif world_move.length() > 0:
		facing = world_move
	hero_visual.rotation.y = lerp_angle(hero_visual.rotation.y,atan2(-facing.x,-facing.z),dt*16)
	footsteps += dt * speed * 2
	hero_visual.position.y = absf(sin(footsteps))*0.045 if movement.length()>0 else 0
	hero_visual.animate(dt,movement.length()>0,combat.guard_held)
	for enemy in enemies.duplicate():
		if is_instance_valid(enemy):
			enemy.tick(dt)
	update_ally(dt)
	update_pickups(dt)
	for entry in barriers.duplicate():
		entry.time -= dt
		if entry.time <= 0:
			entry.node.queue_free()
			barriers.erase(entry)
	for effect in effects.duplicate():
		effect.time -= dt
		effect.node.scale += Vector3.ONE*dt*6
		if effect.time<=0:
			effect.node.queue_free()
			effects.erase(effect)
	update_camera(dt)
	campaign.tick(dt)
	if combat.hp <= 0:
		finish(false)
	if stage == 0 and enemies.is_empty():
		stage = 1
		fear = true
		courage = 0
		ally_hp = 140
		spawn_enemy("boss",Vector3(0,0,-13))
		message("THE TWO-HEADED BLACK DOG  /  Block 3 attacks to restore Raphtalia's courage.",8)
	elif stage == 1 and enemies.is_empty():
		stage = 2
		message("The mine is safe. Hold E near the violet core to claim your shield.",10)
	if stage == 2 and core_collected:
		campaign.enter_village()

func update_camera(dt: float) -> void:
	var focus := hero.position + Vector3(0,1.3,0)
	var offset := Vector3(0,sin(pitch)*8.2,cos(pitch)*8.2).rotated(Vector3.UP,yaw)
	camera.position = camera.position.lerp(focus+offset,minf(1,dt*9))
	camera.look_at(focus)

func spawn_enemy(kind: String, pos: Vector3) -> Node3D:
	var e := Enemy.new()
	e.kind = kind
	e.game = self
	add_child(e)
	e.position = pos
	enemies.append(e)
	return e

func nearest_enemy(pos: Vector3, exclude: Node3D = null) -> Node3D:
	var found: Node3D = null
	var distance := INF
	for e in enemies:
		if not is_instance_valid(e) or e == exclude or e.hp <= 0:
			continue
		var d: float = e.position.distance_to(pos)
		if d < distance:
			distance = d
			found = e
	return found

func cycle_target() -> void:
	if enemies.is_empty(): return
	var index := enemies.find(selected)
	selected = enemies[(index+1)%enemies.size()]

func enemy_strike(enemy: Node3D, target: String, damage: float) -> void:
	if target == "village":
		campaign.village_hp = maxf(0,campaign.village_hp-damage*0.6)
		ring_effect(campaign.village_target,Color("ff7f7f"))
		message("VILLAGERS UNDER ATTACK  /  Q: Taunt enemies away from the evacuation route")
		return
	if target == "ally":
		ally_hp = maxf(0,ally_hp-damage)
		ring_effect(ally.position,Color("ff7f7f"))
		message("Raphtalia is under attack! Q: Hate Reaction  /  3: Regroup")
		return
	var direction: Vector3 = (enemy.position-hero.position).normalized()
	var outcome: String = combat.receive(damage,facing.dot(direction),progression.shield().reduction,progression.bonus("bonus_def"))
	if outcome == "parry":
		enemy.stagger = 3
		enemy.threat.hero += 60
		hit_stop = 0.12
		progression.add_mastery(12)
		ring_effect(hero.position,Color("9cffe0"))
		sound(880,0.16)
		message("PERFECT PARRY  /  +15 SP  /  +50% party damage for 3 seconds")
		if progression.equipped == "dog":
			enemy.take_damage(20+progression.bonus("bonus_def")*0.5,"hero")
	elif outcome == "block":
		progression.add_mastery(5)
		enemy.threat.hero += 20
		ring_effect(hero.position,Color("c6ddb7"))
		sound(220,0.07)
		if progression.equipped == "balloon" and enemy.kind != "boss":
			enemy.position += direction*2
	else:
		courage = 0
		ring_effect(hero.position,Color("f7897f"))
		sound(110,0.13)
	if outcome != "hit" and fear:
		courage += 1
		if courage >= 3:
			fear = false
			message("RAPHTALIA  /  I can do this. I'll fight beside you!",6)

func update_ally(dt: float) -> void:
	ally_cooldown = maxf(0,ally_cooldown-dt)
	if ally_hp <= 0:
		ally_visual.rotation.z = PI/2
		if hero.position.distance_to(ally.position)<3 and Input.is_physical_key_pressed(KEY_E):
			ally_hp = 70
			ally_visual.rotation.z = 0
			message("Raphtalia revived. Keep their attention on your shield.")
		return
	var target: Node3D = selected if is_instance_valid(selected) else nearest_enemy(ally.position)
	if command == "Flank":
		target = nearest_enemy(ally.position,selected)
		if target == null: target = selected
	var destination: Vector3 = hero.position+Vector3(1.7,0,1.7)
	var can_attack := not fear and command != "Regroup" and is_instance_valid(target)
	if can_attack:
		destination = target.position+Vector3(1.2,0,0.8)
	var direction := destination-ally.position
	if direction.length()>0.5:
		var next_pos := ally.position + direction.normalized()*minf(dt*5.5,direction.length())
		if not campaign.obstructed(next_pos): ally.position = next_pos
		ally_visual.rotation.y = atan2(-direction.x,-direction.z)
	ally_visual.animate(dt,direction.length()>0.5)
	if can_attack and ally.position.distance_to(target.position)<2.5 and ally_cooldown<=0:
		target.take_damage(20+campaign.sword_level*6)
		ally_visual.attack_time = 0.45
		ally_cooldown = 0.85
		ring_effect(ally.position,Color("f1d3a4"),0.22)

func bash() -> void:
	if wheel or cooldowns.bash>0 or not combat.spend(5): return
	cooldowns.bash = 0.65
	combat.state = Rules.State.BASH
	combat.recovery = 0.22
	for e in enemies.duplicate():
		var direction: Vector3 = e.position-hero.position
		if direction.length()<3 and facing.dot(direction.normalized())>0.3:
			e.threat.hero += 40
			e.stagger = maxf(e.stagger,0.5)
			e.take_damage(2,"hero")
			ring_effect(e.position,Color("bedfcb"),0.2)

func cast(skill: String) -> void:
	if cooldowns[skill]>0: return
	if skill == "air" and "pipe" not in progression.unlocked:
		message("Absorb the Rusted Pipe near camp to unlock Air Strike Shield.")
		return
	if skill == "prison" and not is_instance_valid(selected): return
	var cost: float = {"taunt":10.0,"air":15.0,"prison":35.0}[skill]
	if not combat.spend(cost):
		message("Not enough SP. Lower your guard briefly to recover.")
		return
	match skill:
		"taunt":
			cooldowns.taunt = 12
			for e in enemies:
				if e.position.distance_to(hero.position)<15:
					e.threat.hero = maxf(e.threat.hero,e.threat.ally)+150
					e.forced = 12
					e.target = "hero"
					e.winding = false
					e.telegraph.visible = false
					e.timer = 0.4
			ring_effect(hero.position,Color("65e3c0"),0.8)
			message("HATE REACTION  /  Nearby enemies forced onto Naofumi for 12s")
		"air":
			cooldowns.air = 6
			var node := Art.box(self,hero.position+facing*4+Vector3(0,1.5,0),Vector3(3.8,3,0.22),Color(0.35,0.95,0.75,0.5))
			node.rotation.y = atan2(-facing.x,-facing.z)
			barriers.append({"node":node,"time":8.0})
			message("AIR STRIKE SHIELD  /  Barrier deployed for 8s")
		"prison":
			cooldowns.prison = 22
			selected.prison = 8
			var node := Node3D.new()
			add_child(node)
			node.position = selected.position
			for i in range(6):
				var a := i*TAU/6
				var wall := Art.box(node,Vector3(sin(a)*2,1.5,cos(a)*2),Vector3(2.1,3,0.12),Color(0.4,0.9,0.75,0.28))
				wall.rotation.y = a
			barriers.append({"node":node,"time":8.0,"prison":true})
			message("SHIELD PRISON  /  Target held for 8s. Create a damage window.")
	sound(440,0.12)

func barrier_blocks(pos: Vector3) -> bool:
	for b in barriers:
		if b.get("prison",false): continue
		var local: Vector3 = b.node.to_local(pos)
		if absf(local.x)<2.1 and absf(local.z)<0.6:
			return true
	return false

func focus_strike() -> void:
	if cooldowns.focus>0 or fear or ally_hp<=0 or not is_instance_valid(selected): return
	if ally.position.distance_to(selected.position)>3:
		message("Focus target set. Raphtalia must close in before her burst.")
		return
	selected.take_damage(45)
	ally_visual.attack_time = 0.6
	cooldowns.focus = 6
	sound(660,0.1)

func combo() -> void:
	if combat.synergy<100 or ally_hp<=0 or fear or not is_instance_valid(selected):
		message("Combo needs 100 synergy, a target, and Raphtalia ready to fight.")
		return
	combat.synergy = 0
	selected.stagger = 3
	selected.take_damage(120)
	ally_visual.attack_time = 0.8
	ring_effect(hero.position,Color("ffe2a3"),0.9)
	message("THE SHIELD'S SWORD  /  Raphtalia's synchronized finisher")

func spawn_pickup(material: String,pos: Vector3) -> void:
	var node := Node3D.new()
	add_child(node)
	node.position = pos
	var color := Color("b9d784") if material == "Medicinal Herb" else (Color("c4a6ed") if material == "Black Dog Core" else Color("e4ca8c"))
	var gem := Art.sphere(node,Vector3(0,0.6,0),0.25,color)
	gem.scale = Vector3(0.7,1.5,0.7)
	Art.ring(node,0.45,color)
	var label := Label3D.new()
	label.text = material
	label.position.y = 1.3
	label.font_size = 24
	label.pixel_size = 0.009
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	node.add_child(label)
	pickups.append({"node":node,"material":material})

func nearby_pickup() -> Dictionary:
	for p in pickups:
		if p.node.position.distance_to(hero.position)<2.5:
			return p
	return {}

func update_pickups(dt: float) -> void:
	var item := nearby_pickup()
	if not item.is_empty() and Input.is_physical_key_pressed(KEY_E):
		absorb_time += dt
		if absorb_time>=0.65:
			var unlocked: String = progression.absorb(item.material)
			if item.material=="Medicinal Herb": herbs+=3
			if item.material=="Black Dog Core": core_collected = true
			item.node.queue_free()
			pickups.erase(item)
			absorb_time = 0
			message("ABSORBED  /  "+unlocked+"  /  Hold Tab + scroll to equip",5)
			sound(990,0.18)
			campaign.save_checkpoint()
	else:
		absorb_time = 0

func equip_next(direction: int) -> void:
	var count: int = progression.unlocked.size()
	var index: int = progression.unlocked.find(progression.equipped)
	progression.equipped = progression.unlocked[posmod(index+direction,count)]

func drink_potion() -> void:
	if potions<=0 or cooldowns.potion>0: return
	potions -= 1
	combat.hp = minf(combat.max_hp,combat.hp+combat.max_hp*0.35)
	cooldowns.potion = 2
	message("Healing potion  /  +35% HP")

func craft() -> void:
	if "leaf" not in progression.unlocked or herbs<=0:
		message("Compounding needs the Leaf Shield unlock and one herb.")
		return
	if is_instance_valid(nearest_enemy(hero.position)) and nearest_enemy(hero.position).position.distance_to(hero.position)<8:
		message("Move away from enemies before compounding.")
		return
	herbs-=1
	potions+=1
	message("COMPOUNDED  /  One herb + camp water = one healing potion")

func enemy_defeated(enemy: Node3D) -> void:
	defeated += 1
	campaign.coins += 12 if enemy.kind != "boss" else 90
	enemies.erase(enemy)
	progression.add_mastery(10)
	if enemy.kind == "boss":
		spawn_pickup("Black Dog Core",enemy.position)
	elif enemy.kind == "balloon":
		spawn_pickup("Balloon Hide",enemy.position)

func ring_effect(pos: Vector3,color: Color,duration: float = 0.4) -> void:
	var node := Art.ring(self,0.5,color)
	node.position = pos+Vector3(0,0.15,0)
	effects.append({"node":node,"time":duration})

func message(text: String,duration: float = 4.0) -> void:
	notice = text
	notice_time = duration

func finish(won: bool) -> void:
	result = "victory" if won else "defeat"
	combat.guard(false)
	wheel = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if won: progression.completed = true
	campaign.save_checkpoint()

func sound(hz: float,duration: float) -> void:
	if muted or DisplayServer.get_name()=="headless": return
	# A short original synthesized tone; no external audio dependency.
	var wave := AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var bytes := PackedByteArray()
	var count := int(duration*22050)
	bytes.resize(count*2)
	for i in range(count):
		var t := float(i)/22050
		var value := sin(t*hz*TAU)*exp(-t*25)*0.18
		bytes.encode_s16(i*2,int(value*32767))
	wave.data = bytes
	audio.stream = wave
	audio.play()
