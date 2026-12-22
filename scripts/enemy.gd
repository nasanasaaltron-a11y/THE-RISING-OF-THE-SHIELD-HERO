extends Node3D

const Art = preload("res://scripts/art.gd")
var game: Node3D
var kind := "balloon"
var hp := 90.0
var max_hp := 90.0
var threat := {"hero":30.0,"ally":0.0}
var target := "hero"
var forced := 0.0
var stagger := 0.0
var prison := 0.0
var timer := 1.2
var winding := false
var wind_total := 0.7
var visual: Node3D
var indicator: MeshInstance3D
var telegraph: MeshInstance3D
var label: Label3D
var phase_two := false

func _ready() -> void:
	if kind == "boss":
		hp = 720.0
	elif kind == "pup":
		hp = 75.0
	elif kind == "invader":
		hp = 95.0
	elif kind == "elite":
		hp = 240.0
	elif kind == "chimera":
		hp = 1350.0
	if kind in ["invader","elite","chimera"]: threat["village"] = 45.0
	max_hp = hp
	if kind == "balloon":
		visual = Node3D.new()
		add_child(visual)
		Art.sphere(visual,Vector3(0,0.8,0),0.6,Color("e4a063"))
		for x in [-0.2,0.2]:
			Art.sphere(visual,Vector3(x,0.95,-0.51),0.085,Color("352a38"))
		Art.box(visual,Vector3(0,0.65,-0.57),Vector3(0.3,0.06,0.06),Color("52303b"))
	elif kind in ["boss","pup","chimera"]:
		visual = Art.dog(self,kind == "boss")
		if kind == "chimera":
			visual.scale = Vector3.ONE*2.1
			for side in [-1,1]:
				var wing := Art.cone(visual,Vector3(side*0.9,1.5,0.3),0.65,2.5,Color("785f8c"))
				wing.rotation.z = -side*0.9
			Art.cone(visual,Vector3(0,1.1,1.2),0.25,2,Color("587b62")).rotation.x = 1.1
	else:
		visual = Node3D.new()
		add_child(visual)
		Art.cone(visual,Vector3(0,0.9,0),0.6,1.7,Color("686187") if kind=="elite" else Color("617477"))
		Art.sphere(visual,Vector3(0,1.6,0),0.32,Color("dfdabd"))
		for x in [-0.13,0.13]: Art.sphere(visual,Vector3(x,1.64,-0.28),0.065,Color("cb87e2"))
		Art.box(visual,Vector3(0.5,1,0),Vector3(0.1,1.9,0.1),Color("9e8da6"))
		if kind=="elite": Art.sphere(visual,Vector3(0.5,2,0),0.24,Color("e3a0df"))
	indicator = Art.ring(self,1.5 if kind == "boss" else 0.8,Color("69dfbb"))
	telegraph = Art.ring(self,1.8 if kind == "boss" else 1.05,Color("ffca7a"))
	telegraph.visible = false
	label = Label3D.new()
	label.position.y = 3.1 if kind == "boss" else 2.0
	label.font_size = 28
	label.pixel_size = 0.008
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(label)

func tick(dt: float) -> void:
	if hp <= 0:
		return
	forced = maxf(0,forced-dt)
	stagger = maxf(0,stagger-dt)
	prison = maxf(0,prison-dt)
	if not winding:
		target = "hero" if forced > 0 or threat.hero >= threat.ally or game.ally_hp <= 0 else "ally"
		if "village" in threat and forced<=0 and game.campaign.evacuated<5:
			if threat.village>maxf(threat.hero,threat.ally): target = "village"
	var tint := Color("65e0b2") if target == "hero" else Color("ff6f7d")
	if target == "hero" and threat.ally > threat.hero * 0.85 and forced <= 0:
		tint = Color("f7c779")
	indicator.material_override.albedo_color = tint
	label.text = ("STAGGERED" if stagger > 0 else ("STRIKE IN %.1f" % timer if winding else ({"hero":"NAOFUMI","ally":"RAPHTALIA","village":"VILLAGERS"}[target])))
	label.modulate = Color("f7ce85") if winding else tint
	if stagger > 0 or prison > 0:
		winding = false
		telegraph.visible = prison > 0
		return
	var destination: Vector3 = game.campaign.position_for(target)
	var direction := destination-position
	direction.y = 0
	if direction.length() > 0.1:
		visual.rotation.y = atan2(-direction.x,-direction.z)
	if winding:
		timer -= dt
		telegraph.visible = true
		telegraph.scale = Vector3.ONE * (0.7 + 0.5 * (1-timer/wind_total))
		if timer <= 0:
			winding = false
			telegraph.visible = false
			timer = 1.45 if kind == "boss" else 1.6
			if kind == "elite":
				game.campaign.shoot(position,target)
			elif direction.length() < (4.8 if kind == "chimera" else (3.8 if kind == "boss" else 2.5)):
				game.enemy_strike(self,target,40.0 if kind == "chimera" else (32.0 if kind == "boss" else 16.0))
		return
	timer -= dt
	if direction.length() > (10.0 if kind=="elite" else (3.6 if kind=="chimera" else (2.7 if kind == "boss" else 1.65))):
		var step := direction.normalized() * dt * (2.6 if kind == "boss" else 2.2)
		if not game.barrier_blocks(position+step) and not game.campaign.obstructed(position+step):
			position += step
	elif timer <= 0:
		winding = true
		wind_total = (0.65 if phase_two else 0.85) if kind == "boss" else 0.8
		timer = wind_total
	if kind == "boss" and hp <= max_hp * 0.6 and not phase_two:
		phase_two = true
		game.spawn_enemy("pup",position+Vector3(3,0,2))
		game.spawn_enemy("pup",position+Vector3(-3,0,2))
		game.message("PACK FRENZY  /  Press 2 to send Raphtalia after the hounds.")
	if kind == "chimera" and hp <= max_hp*0.5 and not phase_two:
		phase_two = true
		game.spawn_enemy("elite",position+Vector3(-4,0,2))
		game.spawn_enemy("invader",position+Vector3(4,0,2))
		game.message("RIFT SURGE  /  Reinforcements! Use Prison, then command Raphtalia to flank.",6)

func take_damage(amount: float, source: String = "ally") -> void:
	if hp <= 0:
		return
	var applied := amount * (1.5 if stagger > 0 else 1.0)
	hp = maxf(0,hp-applied)
	threat[source] += applied
	if hp <= 0:
		game.enemy_defeated(self)
		queue_free()
