extends Node3D
## Articulated, original anime-inspired character model made from tapered meshes.
## Named joints make the greybox replaceable with a skinned model later.
const Art = preload("res://scripts/art.gd")
var companion := false
var joints := {}
var phase := 0.0
var attack_time := 0.0
var cloak: MeshInstance3D
var shield: Node3D

func pivot(id: String,pos: Vector3,parent: Node3D = self) -> Node3D:
	var n := Node3D.new()
	n.name = id
	parent.add_child(n)
	n.position = pos
	joints[id] = n
	return n

func ellipsoid(parent: Node3D,pos: Vector3,size: Vector3,color: Color) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radial_segments = 16
	m.rings = 10
	var instance := Art.shape(parent,m,pos,color)
	instance.scale = size
	return instance

func taper(parent: Node3D,pos: Vector3,bottom: Vector2,top: Vector2,height: float,color: Color) -> MeshInstance3D:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points: Array[Vector3] = []
	for level in [0,1]:
		var r: Vector2 = bottom if level == 0 else top
		for i in range(12):
			var a := TAU*i/12
			points.append(Vector3(sin(a)*r.x,height*level,cos(a)*r.y))
	for i in range(12):
		var j := (i+1)%12
		for index in [i,j,i+12,j,j+12,i+12]:
			surface.add_vertex(points[index])
		for p in [Vector3.ZERO,points[j],points[i],Vector3(0,height,0),points[i+12],points[j+12]]:
			surface.add_vertex(p)
	surface.generate_normals()
	return Art.shape(parent,surface.commit(),pos,color)

func lock(parent: Node3D,base: Vector3,tip: Vector3,width: float,color: Color) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var left := base+Vector3(-width,0,0)
	var right := base+Vector3(width,0,0)
	var ridge := base+Vector3(0,0,-width*0.7)
	for p in [left,ridge,tip,ridge,right,tip,right,left,tip]:
		surface.add_vertex(p)
	surface.generate_normals()
	Art.shape(parent,surface.commit(),Vector3.ZERO,color)

func build(is_companion: bool) -> void:
	companion = is_companion
	var skin := Color("f1d1b5")
	var hair := Color("80432e") if companion else Color("172a29")
	var cloth := Color("f0e6cb") if companion else Color("254d3b")
	var leather := Color("7c4434") if companion else Color("28383c")
	var metal := Color("b4c9bc")
	# Feet, legs and jointed arms: proportions deliberately taller than the greybox.
	for side in [-1,1]:
		var leg := pivot("leg_%d"%side,Vector3(side*0.17,0.98,0))
		taper(leg,Vector3(0,-0.48,0),Vector2(0.11,0.12),Vector2(0.145,0.15),0.5,leather)
		taper(leg,Vector3(0,-0.87,0),Vector2(0.105,0.13),Vector2(0.115,0.12),0.44,Color("533e32"))
		ellipsoid(leg,Vector3(0,-0.89,-0.08),Vector3(0.26,0.17,0.46),Color("303738"))
		taper(leg,Vector3(0,-0.54,-0.03),Vector2(0.12,0.125),Vector2(0.12,0.125),0.08,metal)
		var arm := pivot("arm_%d"%side,Vector3(side*0.34,1.61,0))
		ellipsoid(arm,Vector3(0,-0.04,0),Vector3(0.32,0.31,0.34),metal if not companion else leather)
		taper(arm,Vector3(0,-0.36,0),Vector2(0.085,0.09),Vector2(0.12,0.12),0.32,cloth)
		var forearm := pivot("forearm_%d"%side,Vector3(0,-0.34,0),arm)
		taper(forearm,Vector3(0,-0.3,0),Vector2(0.08,0.09),Vector2(0.10,0.11),0.3,leather)
		ellipsoid(forearm,Vector3(0,-0.33,-0.01),Vector3(0.16,0.20,0.17),skin)
	taper(self,Vector3(0,0.95,0),Vector2(0.23,0.17),Vector2(0.30,0.18),0.6,cloth)
	taper(self,Vector3(0,1.12,-0.03),Vector2(0.25,0.19),Vector2(0.29,0.20),0.4,leather)
	taper(self,Vector3(0,1.0,0),Vector2(0.27,0.20),Vector2(0.27,0.20),0.09,Color("3e332b"))
	Art.box(self,Vector3(0,1.04,-0.21),Vector3(0.13,0.1,0.04),Color("cbb27b"))
	if companion:
		taper(self,Vector3(0,0.78,0),Vector2(0.36,0.26),Vector2(0.24,0.17),0.3,cloth)
		for side in [-1,1]:
			Art.box(self,Vector3(side*0.21,0.9,-0.24),Vector3(0.15,0.34,0.04),leather)
		var tail := ellipsoid(self,Vector3(0,0.65,0.52),Vector3(0.40,0.9,0.49),hair)
		tail.rotation.x = -0.65
		ellipsoid(self,Vector3(0,0.35,0.73),Vector3(0.30,0.38,0.30),Color("c29268"))
	else:
		# Angular breastplate and three articulated cape strips.
		taper(self,Vector3(0,1.16,-0.1),Vector2(0.22,0.16),Vector2(0.32,0.16),0.38,metal.darkened(0.3))
		for i in range(3):
			var cape_pivot := pivot("cape_%d"%i,Vector3((i-1)*0.24,1.56,0.20))
			var cape := taper(cape_pivot,Vector3(0,-1.1,0.14),Vector2(0.16,0.035),Vector2(0.12,0.035),1.1,Color("28583d"))
			cape.rotation.x = -0.14
		for i in range(10):
			var a := i*TAU/10
			ellipsoid(self,Vector3(sin(a)*0.31,1.61,cos(a)*0.19),Vector3(0.24,0.18,0.22),Color("e4ddc3"))
	# Face: almond eye shapes, irises, upper lashes, eyebrows and pointed chin.
	var head := pivot("head",Vector3(0,1.85,0))
	ellipsoid(head,Vector3.ZERO,Vector3(0.46,0.56,0.41),skin)
	ellipsoid(head,Vector3(0,-0.12,-0.06),Vector3(0.33,0.31,0.31),skin)
	for side in [-1,1]:
		ellipsoid(head,Vector3(side*0.24,-0.01,0),Vector3(0.09,0.14,0.08),skin)
		ellipsoid(head,Vector3(side*0.092,0.015,-0.186),Vector3(0.145,0.09,0.055),Color("fff9e8"))
		ellipsoid(head,Vector3(side*0.084,0.01,-0.215),Vector3(0.062,0.083,0.018),Color("bd6a2c") if companion else Color("509b6a"))
		ellipsoid(head,Vector3(side*0.084,0.012,-0.225),Vector3(0.025,0.061,0.012),Color("28352e"))
		ellipsoid(head,Vector3(side*0.084-0.012,0.032,-0.234),Vector3(0.018,0.022,0.01),Color.WHITE)
		var brow := Art.box(head,Vector3(side*0.096,0.10,-0.18),Vector3(0.13,0.018,0.025),hair)
		brow.rotation.z = side*(-0.12 if companion else 0.22)
		var lash := Art.box(head,Vector3(side*0.094,0.055,-0.205),Vector3(0.15,0.012,0.018),hair)
		lash.rotation.z = side*0.08
	ellipsoid(head,Vector3(0,-0.05,-0.21),Vector3(0.04,0.06,0.045),skin.darkened(0.03))
	Art.box(head,Vector3(0,-0.135,-0.185),Vector3(0.075,0.009,0.012),Color("a16755"))
	ellipsoid(head,Vector3(0,0.12,0.06),Vector3(0.5,0.45,0.44),hair)
	for i in range(9):
		var x := (i-4)*0.055
		var height := 0.07+0.05*sin(i*2.3)
		lock(head,Vector3(x,0.22,-0.16),Vector3(x-0.025,height,-0.225),0.063,hair.lightened(0.025*(i%3)))
	if companion:
		for i in range(9):
			var x := (i-4)*0.067
			lock(self,Vector3(x,1.96,0.17),Vector3(x*1.3,0.94+0.12*sin(i),0.26),0.085,hair.lightened((i%3)*0.03))
		for side in [-1,1]:
			lock(head,Vector3(side*0.22,0.07,0),Vector3(side*0.25,-0.40,-0.05),0.07,hair)
			var ear := Art.cone(head,Vector3(side*0.20,0.36,0.015),0.13,0.32,hair)
			ear.rotation.z = -side*0.22
			lock(head,Vector3(side*0.2,0.25,-0.095),Vector3(side*0.23,0.48,-0.02),0.065,Color("d4a283"))
		var sword := pivot("sword",Vector3(0,-0.34,0),joints["forearm_1"])
		sword.rotation.x = -0.2
		Art.box(sword,Vector3(0,-0.05,0),Vector3(0.055,0.22,0.055),Color("473b37"))
		Art.box(sword,Vector3(0,-0.18,0),Vector3(0.28,0.055,0.08),Color("bdab76"))
		lock(sword,Vector3(0,-0.2,0),Vector3(0,-1.13,0),0.085,Color("e5efe0"))
	else:
		for i in range(8):
			var a := TAU*i/8
			lock(head,Vector3(sin(a)*0.15,0.25,cos(a)*0.14),Vector3(sin(a)*0.32,0.28+(i%2)*0.09,cos(a)*0.28),0.09,hair)
		shield = pivot("shield",Vector3(-0.05,-0.17,-0.15),joints["forearm_-1"])
		# Tapered pointed shield silhouette with layered rim and central emerald.
		taper(shield,Vector3(0,-0.38,0),Vector2(0.08,0.045),Vector2(0.37,0.06),0.45,Color("d4e3d1"))
		taper(shield,Vector3(0,0.07,0),Vector2(0.37,0.06),Vector2(0.29,0.05),0.24,Color("d4e3d1"))
		taper(shield,Vector3(0,-0.29,-0.06),Vector2(0.06,0.025),Vector2(0.30,0.025),0.39,Color("456856"))
		ellipsoid(shield,Vector3(0,0.09,-0.095),Vector3(0.25,0.28,0.11),Color("dfd6a0"))
		ellipsoid(shield,Vector3(0,0.09,-0.16),Vector3(0.17,0.21,0.09),Color("36dc9b"))
	# Soft contact shadow gives silhouettes grounding even with shadows disabled.
	var shadow := Art.sphere(self,Vector3(0,0.02,0),0.5,Color(0.04,0.09,0.08,0.22))
	shadow.scale = Vector3(1.2,0.025,0.7)

func animate(dt: float,moving: bool,guarding: bool = false) -> void:
	phase += dt*(9 if moving else 1.8)
	attack_time = maxf(0,attack_time-dt)
	var stride := sin(phase)*0.48 if moving else sin(phase)*0.025
	joints["leg_-1"].rotation.x = stride
	joints["leg_1"].rotation.x = -stride
	joints["arm_1"].rotation.x = stride*0.6
	joints["arm_-1"].rotation.x = -stride*0.6
	joints["forearm_-1"].rotation.x = -0.18
	if guarding and not companion:
		joints["arm_-1"].rotation.x = -0.8
		joints["arm_-1"].rotation.z = -0.3
		joints["forearm_-1"].rotation.x = -0.55
	else:
		joints["arm_-1"].rotation.z = 0
	if attack_time>0:
		joints["arm_1"].rotation.x = -1.4+sin(attack_time*12)*1.5
		joints["arm_1"].rotation.z = -0.55
	else:
		joints["arm_1"].rotation.z = 0
	if not companion:
		for i in range(3):
			joints["cape_%d"%i].rotation.x = 0.08*sin(phase+i*0.6)+(0.18 if moving else 0)
