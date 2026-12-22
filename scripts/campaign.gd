extends RefCounted
## Owns the playable chapter: mine -> village preparation -> three-phase Wave.
const Art = preload("res://scripts/art.gd")
const World = preload("res://scripts/world.gd")
var game: Node3D
var coins := 0
var sword_level := 0
var village_hp := 100.0
var village_target := Vector3(0,0,12)
var preparation := 90.0
var evacuated := 0
var evacuation_clock := 0.0
var civilians: Array = []
var projectiles: Array = []
var rift: Node3D
var wave_clock := 0.0
var wave_batch := 0
var checkpoints_enabled := true
var last_checkpoint: Dictionary = {}

func reset_inventory() -> void:
	coins = 0
	sword_level = 0
	game.potions = 3
	game.herbs = 0
	game.progression.checkpoint = 0
	game.progression.inventory = {}
	last_checkpoint = {}

func enter_village(restoring: bool = false) -> void:
	game.stage = 3
	game.scenery.queue_free()
	game.scenery = Node3D.new()
	game.add_child(game.scenery)
	World.build(game.scenery,true)
	for p in game.pickups: p.node.queue_free()
	game.pickups.clear()
	for b in game.barriers: b.node.queue_free()
	game.barriers.clear()
	for e in game.enemies: e.queue_free()
	game.enemies.clear()
	game.selected = null
	game.hero.position = Vector3(0,0,10)
	game.ally.position = Vector3(2,0,11)
	game.combat.hp = game.combat.max_hp
	game.combat.sp = 100
	game.ally_hp = 140
	game.fear = false
	game.courage = 3
	game.yaw = 0
	game.update_camera(1)
	game.command = "Focus"
	game.combat.guard(false)
	preparation = 90
	if not restoring:
		game.herbs += 3
		coins += 40
	for i in range(5):
		var citizen := Node3D.new()
		game.scenery.add_child(citizen)
		citizen.position = Vector3(-2+i,0,11+float(i%2))
		Art.humanoid(citizen,Color("829c8c") if i%2 else Color("ab9276"),true)
		citizen.scale = Vector3.ONE*0.85
		civilians.append(citizen)
	game.message("RIYUTE VILLAGE  /  The Wave is coming. B: merchant  C: brew  N: defend now",10)
	if not restoring: save_checkpoint()

func begin_wave() -> void:
	if game.stage != 3: return
	game.shop = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	game.stage = 4
	game.progression.checkpoint = 4
	last_checkpoint = inventory_snapshot()
	save_checkpoint()
	spawn_rift()
	wave_batch = 1
	spawn_batch(4,"invader")
	game.message("WAVE I  /  EVACUATION  /  Draw the invaders away from the villagers.",7)

func spawn_rift() -> void:
	rift = Node3D.new()
	game.scenery.add_child(rift)
	rift.position = Vector3(0,8,-17)
	var circle := Art.ring(rift,4,Color("c088ed"))
	circle.rotation_degrees.x = 90
	var inner := Art.sphere(rift,Vector3.ZERO,3.7,Color(0.17,0.05,0.28,0.85))
	inner.scale.z = 0.08
	for i in range(6):
		var a := TAU*i/6
		var shard := Art.cone(rift,Vector3(sin(a)*4.8,cos(a)*4.8,0),0.35,2,Color("b78ed4"))
		shard.rotation.z = -a

func spawn_batch(count: int,kind: String) -> void:
	for i in range(count):
		var x := (i-(count-1)*0.5)*3
		game.spawn_enemy(kind,Vector3(x,0,-14-float(i%2)))

func tick(dt: float) -> void:
	if game.stage == 3:
		if game.combat.parry_window < 0.3: preparation -= dt
		if preparation <= 0: begin_wave()
	if game.stage >= 4 and game.stage <= 6:
		wave_clock += dt
		evacuation_clock += dt
		if is_instance_valid(rift): rift.rotation.z += dt*0.07
		if evacuation_clock >= 12 and evacuated < 5:
			evacuation_clock = 0
			evacuated += 1
			if is_instance_valid(civilians[evacuated-1]): civilians[evacuated-1].hide()
			game.message("EVACUATION  /  %d of 5 villagers reached safety"%evacuated)
		if village_hp <= 0:
			game.finish(false)
			return
		if game.enemies.is_empty():
			match game.stage:
				4:
					if wave_batch == 1:
						wave_batch = 2
						spawn_batch(4,"invader")
					else:
						game.stage = 5
						spawn_batch(2,"elite")
						game.message("WAVE II  /  SOUL VANGUARD  /  Air Strike Shield blocks their bolts.",7)
				5:
					game.stage = 6
					game.spawn_enemy("chimera",Vector3(0,0,-12))
					game.message("WAVE III  /  RIFT CHIMERA  /  Hold the line. Finish this together.",7)
				6:
					game.stage = 7
					evacuated = 5
					coins += 200
					game.progression.absorb("Chimera Core")
					game.finish(true)
	update_projectiles(dt)

func shoot(origin: Vector3,target: String) -> void:
	var node := Art.sphere(game,origin+Vector3(0,1.2,0),0.22,Color("df8de3"))
	var destination := position_for(target)+Vector3(0,1,0)
	projectiles.append({"node":node,"velocity":(destination-node.position).normalized()*8,"time":4.0,"target":target})

func update_projectiles(dt: float) -> void:
	for p in projectiles.duplicate():
		p.time -= dt
		p.node.position += p.velocity*dt
		var hit := false
		if game.barrier_blocks(p.node.position):
			game.ring_effect(p.node.position,Color("99ffe0"))
			hit = true
		elif p.node.position.distance_to(game.hero.position+Vector3(0,1,0))<0.85:
			var incoming: Vector3 = -p.velocity.normalized()
			var outcome: String = game.combat.receive(22,game.facing.dot(incoming),game.progression.shield().reduction,game.progression.bonus("bonus_def"))
			game.ring_effect(game.hero.position,Color("99ffe0") if outcome != "hit" else Color("ff847c"))
			if outcome == "parry":
				game.progression.add_mastery(12)
				game.message("PERFECT PARRY  /  Soul bolt deflected")
				hit = true
			else: hit = true
		elif p.target == "ally" and p.node.position.distance_to(game.ally.position+Vector3(0,1,0))<0.9:
			game.ally_hp = maxf(0,game.ally_hp-22)
			hit = true
		elif p.target == "village" and p.node.position.distance_to(village_target+Vector3(0,1,0))<1.5:
			village_hp = maxf(0,village_hp-10)
			hit = true
		if hit or p.time <= 0:
			p.node.queue_free()
			projectiles.erase(p)

func position_for(target: String) -> Vector3:
	if target == "village": return village_target
	return game.hero.position if target == "hero" else game.ally.position

func obstructed(pos: Vector3) -> bool:
	if game.stage < 3: return false
	return absf(pos.x)>8.3 and absf(pos.x)<15.7 and (absf(pos.z+8)<3.6 or absf(pos.z-4)<3.6)

func trade(action: String) -> void:
	if game.stage != 3: return
	match action:
		"potion":
			if coins < 12: game.message("You need 12 silver."); return
			coins -= 12
			game.potions += 1
			game.message("Purchased one healing potion.")
		"herb":
			if coins < 5: game.message("You need 5 silver."); return
			coins -= 5
			game.herbs += 1
			if "leaf" not in game.progression.unlocked: game.progression.absorb("Medicinal Herb")
			game.message("Purchased a herb. C: compound it outside combat.")
		"sell":
			if game.potions <= 0: game.message("No potion to sell."); return
			game.potions -= 1
			coins += 8
			game.message("Potion sold for 8 silver.")
		"sword":
			if sword_level >= 3: game.message("Raphtalia's sword is fully upgraded."); return
			if coins < 60: game.message("You need 60 silver."); return
			coins -= 60
			sword_level += 1
			game.message("Sword improved. Raphtalia gains +6 damage per strike.")
		"supplies":
			if "pipe" in game.progression.unlocked: game.message("Air Strike Shield is already unlocked."); return
			if coins < 15: game.message("You need 15 silver."); return
			coins -= 15
			game.progression.absorb("Rusted Pipe")
			game.message("Pipe Shield unlocked. F: Air Strike Shield.")
		"rest":
			if coins < 15: game.message("You need 15 silver."); return
			coins -= 15
			game.combat.hp = game.combat.max_hp
			game.combat.sp = 100
			game.ally_hp = 140
			game.message("The party is rested and ready.")
	save_checkpoint()

func inventory_snapshot() -> Dictionary:
	return {"coins":coins,"sword":sword_level,"herbs":game.herbs,"potions":game.potions,"story":game.combat.parry_window>0.3}

func save_checkpoint() -> void:
	if not checkpoints_enabled: return
	# Mid-raid saves replay the Wave from the same funded loadout, not a spent one.
	if game.stage >= 4 and game.stage <= 6:
		game.progression.checkpoint = 4
		game.progression.inventory = last_checkpoint.duplicate()
	else:
		game.progression.checkpoint = 3 if game.stage >= 3 else 0
		game.progression.inventory = inventory_snapshot()
	if not game.progression.save_progress(): game.message("Could not write save. Check available disk space.")

func restore() -> void:
	var data: Dictionary = game.progression.inventory
	coins = data.get("coins",0)
	sword_level = data.get("sword",0)
	game.herbs = data.get("herbs",0)
	game.potions = data.get("potions",3)
	game.combat.parry_window = 0.35 if data.get("story",false) else 0.22
	var checkpoint: int = game.progression.checkpoint
	enter_village(true)
	if checkpoint == 4: begin_wave()

func grade() -> String:
	if village_hp>=80 and game.combat.parries>=6: return "S"
	if village_hp>=60: return "A"
	if village_hp>=30: return "B"
	return "C"
