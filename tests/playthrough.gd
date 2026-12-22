extends SceneTree
## Deterministic input driver: no enemy damage, health or rewards are injected.
## Walks, guards, issues commands and uses the same skills as the player.
var game: Node3D
var previous_stage := -1

func _initialize() -> void:
	call_deferred("run")

func key(code: int,pressed: bool) -> void:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = pressed
	Input.parse_input_event(event)

func run() -> void:
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_physics_process(false)
	game.campaign.checkpoints_enabled = false
	game.progression = load("res://scripts/progression.gd").new()
	game.start_run()
	for frame in range(54000):
		if game.stage != previous_stage:
			print("Stage %d at %.1fs; HP %.0f; parries %d; potions %d"%[game.stage,game.elapsed,game.combat.hp,game.combat.parries,game.potions])
			previous_stage = game.stage
		key(KEY_E,false)
		key(KEY_W,false)
		if game.stage==3:
			game.campaign.trade("sword")
			game.campaign.trade("supplies")
			while game.campaign.coins>=12: game.campaign.trade("potion")
			game.campaign.begin_wave()
		elif game.stage==2:
			var p: Dictionary = {}
			for pickup in game.pickups:
				if pickup.material=="Black Dog Core": p=pickup
			if not p.is_empty():
				walk_toward(p.node.position,1.6)
				key(KEY_E,true)
			game.combat.guard(false)
		else:
			var target: Node3D = game.nearest_enemy(game.hero.position)
			if is_instance_valid(target):
				var incoming: Node3D = null
				var earliest := 99.0
				for e in game.enemies:
					if e.winding and e.target=="hero" and e.timer<earliest:
						earliest=e.timer
						incoming=e
				game.selected = target
				if is_instance_valid(incoming): target=incoming
				walk_toward(target.position,2.5 if target.kind in ["boss","chimera"] else 1.4)
				game.combat.guard(is_instance_valid(incoming) and earliest<0.17)
				if game.cooldowns.taunt<=0: game.cast("taunt")
				if not game.fear:
					game.focus_strike()
					if game.combat.synergy>=100: game.combo()
					if game.combat.hp<60 and game.cooldowns.prison<=0: game.cast("prison")
				if game.combat.hp<game.combat.max_hp*0.6: game.drink_potion()
				if game.ally_hp<=0:
					walk_toward(game.ally.position,1.8)
					key(KEY_E,true)
		game._physics_process(1.0/60)
		if not game.result.is_empty(): break
		if frame%120==0: await process_frame
	key(KEY_W,false)
	key(KEY_E,false)
	print("PLAYTHROUGH: %s, %.1fs, %d parries, village %.0f%%, HP %.0f"%[game.result,game.elapsed,game.combat.parries,game.campaign.village_hp,game.combat.hp])
	var won: bool = game.result=="victory"
	game.queue_free()
	await process_frame
	quit(0 if won else 1)

func walk_toward(destination: Vector3,stop: float) -> void:
	var direction: Vector3 = destination-game.hero.position
	direction.y=0
	game.yaw = atan2(-direction.x,-direction.z)
	key(KEY_W,direction.length()>stop)
