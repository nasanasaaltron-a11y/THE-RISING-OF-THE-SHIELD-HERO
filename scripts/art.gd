extends RefCounted
## Original procedural placeholder art. No downloaded franchise assets.

static func material(color: Color, glow: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if color.a < 1:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow:
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	return m

static func box(parent: Node3D, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return shape(parent, mesh, pos, color)

static func shape(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material(color)
	parent.add_child(n)
	n.position = pos
	return n

static func sphere(parent: Node3D, pos: Vector3, radius: float, color: Color) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2
	mesh.radial_segments = 12
	mesh.rings = 6
	return shape(parent, mesh, pos, color)

static func cone(parent: Node3D, pos: Vector3, radius: float, height: float, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.radial_segments = 7
	return shape(parent, mesh, pos, color)

static func ring(parent: Node3D, radius: float, color: Color) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - 0.045
	mesh.outer_radius = radius + 0.045
	mesh.rings = 24
	mesh.ring_segments = 6
	var n := shape(parent, mesh, Vector3(0, 0.07, 0), color)
	n.material_override = material(color, true)
	return n

static func humanoid(parent: Node3D, cloak: Color, ally: bool = false) -> Node3D:
	var visual := Node3D.new()
	parent.add_child(visual)
	box(visual, Vector3(-0.18,0.4,0), Vector3(0.24,0.8,0.3), Color("283139"))
	box(visual, Vector3(0.18,0.4,0), Vector3(0.24,0.8,0.3), Color("283139"))
	box(visual, Vector3(0,1.0,0), Vector3(0.65,0.65,0.4), cloak)
	box(visual, Vector3(0,0.9,0.24), Vector3(0.72,0.95,0.12), cloak.darkened(0.25))
	sphere(visual, Vector3(0,1.65,0), 0.28, Color("e7c6a5"))
	sphere(visual, Vector3(0,1.81,0.06), 0.27, Color("704735") if ally else Color("263734"))
	if ally:
		cone(visual, Vector3(-0.2,2.03,0),0.12,0.3,Color("9b6845"))
		cone(visual, Vector3(0.2,2.03,0),0.12,0.3,Color("9b6845"))
		box(visual,Vector3(0.48,0.9,-0.2),Vector3(0.08,0.85,0.1),Color("d3e6dc"))
	else:
		var shield := box(visual,Vector3(-0.36,1.05,-0.33),Vector3(0.64,0.85,0.14),Color("91b7a4"))
		shield.name = "Shield"
		sphere(shield,Vector3(0,0,-0.12),0.14,Color("5cf1bc"))
	return visual

static func dog(parent: Node3D, large: bool) -> Node3D:
	var v := Node3D.new()
	parent.add_child(v)
	box(v,Vector3(0,0.85,0),Vector3(1.0,0.85,1.65),Color("333346"))
	for x in [-0.38,0.38]:
		for z in [-0.55,0.55]:
			box(v,Vector3(x,0.35,z),Vector3(0.23,0.7,0.26),Color("252834"))
	for x in [-0.38,0.38] if large else [0.0]:
		sphere(v,Vector3(x,1.2,-0.8),0.42,Color("3d3d50"))
		box(v,Vector3(x,1.12,-1.13),Vector3(0.42,0.26,0.55),Color("232636"))
		cone(v,Vector3(x,1.68,-0.7),0.18,0.4,Color("282737"))
		for eye in [-0.15,0.15]:
			sphere(v,Vector3(x+eye,1.35,-1.13),0.065,Color("ff9575"))
	v.scale = Vector3.ONE * (1.35 if large else 0.65)
	return v
