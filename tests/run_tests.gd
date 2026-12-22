extends SceneTree

const Rules = preload("res://scripts/combat.gd")
const Progress = preload("res://scripts/progression.gd")
var failures := 0
var checks := 0

func check(condition: bool,description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		printerr("FAIL: "+description)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var c = Rules.new()
	c.sp = 30
	c.guard(true)
	check(c.receive(50,1,0.8)=="parry","fresh frontal guard parries")
	check(c.hp==180 and c.sp==45,"parry negates damage and restores 15 SP")
	c.tick(0.23)
	check(c.receive(50,1,0.8)=="block","late guard blocks")
	check(is_equal_approx(c.hp,170),"standard guard reduces damage by 80 percent")
	c.guard(false)
	c.guard(true)
	check(c.receive(50,-1,0.8)=="hit","back attack bypasses parry")
	c.sp = 0
	c.tick(0.3)
	check(c.receive(20,1,0.8)=="hit" and c.recovery>0,"empty SP breaks guard")
	check(not c.spend(5),"stunned player cannot cast")
	c = Rules.new()
	c.guard(true)
	c.tick(0.3)
	var hp: float = c.hp
	c.receive(50,1,0.88)
	check(is_equal_approx(c.hp,hp-6),"Iron Ore guard reduces damage by 88 percent")
	c = Rules.new()
	c.parry_window = 0.35
	c.guard(true)
	c.tick(0.3)
	check(c.receive(50,1,0.8)=="parry","Story mode extends window")
	var p = Progress.new()
	check(p.absorb("Unknown")=="","unknown material does not unlock")
	p.absorb("Rusted Pipe")
	check("pipe" in p.unlocked,"pipe absorption unlocks shield")
	p.absorb("Rusted Pipe")
	check(p.unlocked.count("pipe")==1,"duplicate materials cannot duplicate unlocks")
	p.equipped = "pipe"
	p.add_mastery(100)
	p.equipped = "small"
	check(p.bonus("bonus_def")==6,"mastery bonus persists after unequip")
	p.equipped = "pipe"
	p.add_mastery(500)
	check(p.bonus("bonus_def")==6,"mastery caps and never double-awards stats")
	p.checkpoint = 4
	p.inventory = {"coins":80,"sword":2,"potions":6,"herbs":3,"story":true}
	p.save_path = "user://regression-test-only.json"
	check(p.save_progress(),"save writes successfully")
	var restored = Progress.new()
	restored.save_path = p.save_path
	restored.load_progress()
	check(restored.equipped=="pipe" and restored.checkpoint==4 and restored.inventory.coins==80,"save roundtrip retains equipment and checkpoint")
	var file := FileAccess.open(p.save_path,FileAccess.WRITE)
	file.store_string('{"version":1,"unlocked":["bad","small"],"mastery":{"small":"oops"},"inventory":{"coins":"bad"},"checkpoint":"bad"}')
	file.close()
	restored.load_progress()
	check(restored.unlocked==["small"] and restored.mastery.small==0 and restored.checkpoint==0,"invalid save values are sanitized")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(p.save_path))
	await integration()
	print("RESULT: %d checks, %d failures"%[checks,failures])
	quit(1 if failures else 0)

func integration() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.campaign.checkpoints_enabled = false
	game.progression = Progress.new()
	game.start_run()
	check(game.enemies.size()==3,"new chapter spawns three balloons")
	game.progression.absorb("Rusted Pipe")
	game.cast("air")
	check(game.barriers.size()==1 and game.combat.sp==85,"Air Shield spends 15 SP and creates barrier")
	check(game.barrier_blocks(game.hero.position+game.facing*4),"Air Shield collider blocks movement")
	var enemy = game.enemies[0]
	game.selected = enemy
	game.cast("prison")
	check(enemy.prison==8 and game.combat.sp==50,"Prison traps selected enemy for 8 seconds")
	game.combat.sp = 100
	game.cast("taunt")
	check(enemy.forced==12 and enemy.target=="hero","taunt forces correct target")
	game.combat.sp = 100
	for e in game.enemies.duplicate(): e.take_damage(1000)
	game._physics_process(1.0/60)
	check(game.stage==1 and game.fear,"clearing balloons starts fear boss")
	var boss = game.enemies[0]
	game.hero.position = boss.position+Vector3(0,0,2)
	game.facing = Vector3.FORWARD
	for i in range(3):
		game.combat.guard(false)
		game.combat.guard(true)
		game.enemy_strike(boss,"hero",32)
	check(not game.fear and game.courage==3,"three defended boss hits clear companion fear")
	boss.take_damage(320)
	boss.tick(3.1)
	check(boss.phase_two and game.enemies.size()==3,"boss phase two spawns two pups")
	for e in game.enemies.duplicate(): e.take_damage(10000)
	game._physics_process(1.0/60)
	check(game.stage==2,"boss death waits for core absorption")
	game.progression.absorb("Black Dog Core")
	game._physics_process(1.0/60)
	check(game.stage==2,"previously unlocked dog shield does not skip required pickup")
	game.core_collected = true
	game._physics_process(1.0/60)
	check(game.stage==3 and game.campaign.civilians.size()==5,"core collection leads to inhabited village")
	game.campaign.coins = 100
	game.campaign.trade("sword")
	check(game.campaign.sword_level==1 and game.campaign.coins==40,"merchant upgrade charges correctly")
	game.campaign.trade("sword")
	check(game.campaign.sword_level==1 and game.campaign.coins==40,"insufficient funds cannot purchase")
	game.campaign.begin_wave()
	check(game.stage==4 and game.enemies.size()==4,"Wave starts with four invaders")
	var invader = game.enemies[0]
	invader.tick(0.01)
	check(invader.target=="village","uncontrolled invaders target civilians")
	var safety: float = game.campaign.village_hp
	game.enemy_strike(invader,"village",20)
	check(game.campaign.village_hp<safety,"invaders can damage village safety")
	for batch in range(2):
		for e in game.enemies.duplicate(): e.take_damage(10000)
		game.campaign.tick(0.01)
	check(game.stage==5 and game.enemies.size()==2,"Wave phase two spawns elites after both batches")
	game.campaign.shoot(game.hero.position+Vector3(0,0,-3),"hero")
	check(game.campaign.projectiles.size()==1,"elite projectile spawns")
	for e in game.enemies.duplicate(): e.take_damage(10000)
	game.campaign.tick(0.01)
	check(game.stage==6 and game.enemies[0].kind=="chimera","Wave phase three spawns Chimera")
	game.enemies[0].take_damage(10000)
	game.campaign.tick(0.01)
	check(game.result=="victory" and game.progression.completed and "chimera" in game.progression.unlocked,"final victory awards shield and completes chapter")
	game.queue_free()
	await process_frame
