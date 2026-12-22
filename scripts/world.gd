extends RefCounted

const Art = preload("res://scripts/art.gd")

static func build(root: Node3D, village: bool = false) -> void:
	var env := WorldEnvironment.new()
	var settings := Environment.new()
	settings.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color("3b839d")
	sky_material.sky_horizon_color = Color("e5d6b0")
	sky_material.ground_horizon_color = Color("b3c19a")
	sky_material.ground_bottom_color = Color("648e79")
	sky.sky_material = sky_material
	settings.sky = sky
	settings.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	settings.ambient_light_color = Color("b4c7c3")
	settings.ambient_light_energy = 0.32
	settings.fog_enabled = true
	settings.fog_light_color = Color("9cbbc0")
	settings.fog_density = 0.0018
	env.environment = settings
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-32,0)
	sun.light_color = Color("ffdcad")
	sun.light_energy = 0.7
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 45
	root.add_child(sun)
	Art.box(root,Vector3(0,-0.3,0),Vector3(140,0.6,140),Color("61945a"))
	Art.box(root,Vector3(0,0.01,0),Vector3(14,0.04,45),Color("ad9c76"))
	Art.box(root,Vector3(0,0.03,3),Vector3(30,0.04,24),Color("ad9c76"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 72
	for i in range(65):
		var angle := rng.randf_range(0,TAU)
		var radius := rng.randf_range(23,58)
		var p := Vector3(sin(angle)*radius,0,cos(angle)*radius)
		if p.z < -20 and absf(p.x) < 13:
			continue
		Art.box(root,p+Vector3(0,1.3,0),Vector3(0.5,2.6,0.5),Color("5a5147"))
		if i%3 == 0:
			Art.cone(root,p+Vector3(0,3.1,0),rng.randf_range(1.7,2.7),4.5,Color("365c52"))
			Art.cone(root,p+Vector3(0,4.8,0),1.6,3.1,Color("4c7964"))
		else:
			for j in range(4):
				var leaves := Art.sphere(root,p+Vector3(rng.randf_range(-1.1,1.1),3.4+j*0.55,rng.randf_range(-1,1)),rng.randf_range(1.7,2.6),Color("528354") if j%2 else Color("719753"))
				leaves.scale.y = 0.75
	for i in range(20):
		var p := Vector3(rng.randf_range(-35,35),0,rng.randf_range(-35,35))
		if absf(p.x)<16 and absf(p.z)<20:
			continue
		var rock := Art.sphere(root,p,1.7,Color("778c86"))
		rock.scale = Vector3(1.8,0.8,1)
	# Ruined mine gate: the encounter's destination, visible from the camp.
	for x in [-5,5]:
		Art.box(root,Vector3(x,3.5,-22),Vector3(2,7,3),Color("728781"))
		Art.box(root,Vector3(x,7.2,-22),Vector3(2.5,0.5,3.5),Color("a1afa0"))
	Art.box(root,Vector3(0,6.7,-22),Vector3(10,1.2,3),Color("728781"))
	Art.box(root,Vector3(0,2.8,-24),Vector3(8,5.6,0.5),Color("253f3e"))
	for x in [-12,12]:
		for z in [-12,-3,6]:
			Art.box(root,Vector3(x,1,z),Vector3(0.25,2,0.25),Color("675e4d"))
			Art.box(root,Vector3(x,1.2,z+2),Vector3(0.18,0.22,4),Color("776f59"))
	for x in [-8,8]:
		Art.box(root,Vector3(x,2.6,-16),Vector3(0.16,5.2,0.16),Color("514e48"))
		Art.box(root,Vector3(x+0.65,4,-16),Vector3(1.3,2,0.06),Color("245d50"))
		Art.box(root,Vector3(x+0.65,4,-16.05),Vector3(0.15,1.3,0.03),Color("d3c18a"))
	# Camp and lanterns.
	for i in range(8):
		var a := i*TAU/8
		Art.sphere(root,Vector3(-7+cos(a)*0.7,0.15,10+sin(a)*0.7),0.24,Color("98a097"))
	Art.cone(root,Vector3(-7,0.65,10),0.45,1.2,Color("edb66c"))
	Art.box(root,Vector3(-7,0.4,13),Vector3(3,0.6,0.6),Color("625c4d"))
	for x in [-5,5]:
		Art.box(root,Vector3(x,1.3,-18),Vector3(0.2,2.6,0.2),Color("544e44"))
		Art.sphere(root,Vector3(x,2.7,-18),0.24,Color("f1cb86"))
	for i in range(9):
		var p := Vector3((i-4)*15,4,-52-rng.randf_range(0,10))
		Art.cone(root,p,rng.randf_range(12,18),rng.randf_range(18,30),Color("698d86"))
	details(root,rng)
	if village:
		for x in [-12,12]:
			for z in [-8,4]:
				house(root,Vector3(x,0,z),x>0)
		# Welcoming town banner and a cobbled central path.
		for i in range(60):
			var tile := Art.box(root,Vector3(rng.randf_range(-4,4),0.075,rng.randf_range(-18,17)),Vector3(rng.randf_range(0.4,1.1),0.06,rng.randf_range(0.3,0.8)),Color("b9b49a"))
			tile.rotation.y = rng.randf_range(-0.2,0.2)
		var sign := Label3D.new()
		sign.text = "RIYUTE VILLAGE"
		sign.font_size = 44
		sign.position = Vector3(0,5.9,-20)
		sign.pixel_size = 0.02
		root.add_child(sign)
		for x in [-6,6]:
			Art.box(root,Vector3(x,0.65,13),Vector3(1.3,1.3,1.3),Color("82694b"))
			Art.box(root,Vector3(x,1.34,13),Vector3(1.4,0.08,1.4),Color("aa8c61"))

static func details(root: Node3D,rng: RandomNumberGenerator) -> void:
	# Shared low-poly grass geometry in one MultiMesh draw call.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(3):
		var x := float(i-1)*0.13
		for v in [Vector3(x-0.06,0,0),Vector3(x+0.08,0,0),Vector3(x+0.1,0.35+(i%2)*0.2,0),Vector3(x,0,-0.08),Vector3(x,0,0.08),Vector3(x+0.08,0.4,0)]:
			surface.add_vertex(v)
	surface.generate_normals()
	var mesh := surface.commit()
	var mat := Art.material(Color("729e52"))
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.surface_set_material(0,mat)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = mesh
	multi.instance_count = 1800
	for i in range(1800):
		var pos := Vector3(rng.randf_range(-42,42),0.07,rng.randf_range(-40,40))
		if absf(pos.x)<15 and absf(pos.z)<20: pos.x += 17*signf(pos.x)
		var basis := Basis(Vector3.UP,rng.randf_range(0,TAU)).scaled(Vector3.ONE*rng.randf_range(0.7,1.6))
		multi.set_instance_transform(i,Transform3D(basis,pos))
	var grass := MultiMeshInstance3D.new()
	grass.multimesh = multi
	grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(grass)
	for i in range(65):
		var x := rng.randf_range(15.5,20.5)*(1 if i%2 else -1)
		var p := Vector3(x,0.22,rng.randf_range(-18,18))
		Art.sphere(root,p,0.12,Color("e9c174") if i%3 else Color("c4a4cf"))
		Art.box(root,p-Vector3(0,0.12,0),Vector3(0.035,0.24,0.035),Color("476d43"))
	# Distant castle silhouette.
	for i in range(5):
		var x := (i-2)*4
		var height := 12.0 if i==2 else 7.0
		Art.box(root,Vector3(x,8+height/2,-63),Vector3(2.7,height,3),Color("b2b7a2"))
		Art.cone(root,Vector3(x,8+height+1.5,-63),2.3,4,Color("597e88"))
	Art.box(root,Vector3(0,10,-63),Vector3(19,5,4),Color("a6b2a1"))

static func house(root: Node3D,pos: Vector3,flipped: bool) -> void:
	var h := Node3D.new()
	root.add_child(h)
	h.position = pos
	Art.box(h,Vector3(0,2,0),Vector3(5.8,4,5),Color("e0c99d"))
	Art.box(h,Vector3(0,0.35,0),Vector3(6,0.7,5.2),Color("919784"))
	for x in [-2.8,0,2.8]:
		for z in [-2.53,2.53]:
			Art.box(h,Vector3(x,2,z),Vector3(0.18,4,0.16),Color("5f4939"))
	for y in [1.2,3.8]:
		for z in [-2.55,2.55]: Art.box(h,Vector3(0,y,z),Vector3(5.8,0.17,0.17),Color("66503d"))
	for side in [-1,1]:
		var roof := Art.box(h,Vector3(side*1.65,4.8,0),Vector3(3.8,0.20,6.2),Color("9b654f"))
		roof.rotation.z = side*-0.48
		for row in range(5):
			var trim := Art.box(roof,Vector3((row-2)*0.7,0.11,0),Vector3(0.07,0.08,6.2),Color("b77c5b"))
			trim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	Art.box(h,Vector3(1.5,5,0.8),Vector3(0.7,2.5,0.7),Color("9a9885"))
	for x in [-1.6,1.6]:
		Art.box(h,Vector3(x,2.35,2.57),Vector3(1.0,1.25,0.12),Color("544e42"))
		Art.box(h,Vector3(x,2.35,2.65),Vector3(0.82,1.07,0.04),Color("deb67b"))
		Art.box(h,Vector3(x,2.35,2.69),Vector3(0.07,1.1,0.03),Color("655b44"))
		Art.box(h,Vector3(x,2.35,2.69),Vector3(0.9,0.06,0.03),Color("655b44"))
	Art.box(h,Vector3(0,1.1,2.59),Vector3(1,2.2,0.15),Color("72543b"))
	Art.sphere(h,Vector3(0.3,1.05,2.71),0.06,Color("e9c983"))
	if flipped: h.rotation.y = PI
