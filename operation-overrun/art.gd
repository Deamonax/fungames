extends RefCounted

var materials: Dictionary = {}
var meshes: Dictionary = {}

func mat(hex: String, metallic: float = 0.0, glow: float = 0.0) -> StandardMaterial3D:
	var key = "%s/%s/%s" % [hex, metallic, glow]
	if materials.has(key):
		return materials[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.metallic = metallic
	m.roughness = 0.72 if metallic < 0.2 else 0.36
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = Color(hex)
		m.emission_energy_multiplier = glow
	materials[key] = m
	return m

func box(parent: Node3D, at: Vector3, size: Vector3, hex: String, metal: float = 0.0, glow: float = 0.0) -> MeshInstance3D:
	var key = str(size)
	if not meshes.has(key):
		var b = BoxMesh.new()
		b.size = size
		meshes[key] = b
	var n = MeshInstance3D.new()
	n.mesh = meshes[key]
	n.material_override = mat(hex, metal, glow)
	parent.add_child(n)
	n.position = at
	return n

func sphere(parent: Node3D, at: Vector3, size: Vector3, hex: String) -> MeshInstance3D:
	var key = "sphere"
	if not meshes.has(key):
		var s = SphereMesh.new()
		s.radius = 0.5
		s.height = 1.0
		s.radial_segments = 12
		s.rings = 6
		meshes[key] = s
	var n = MeshInstance3D.new()
	n.mesh = meshes[key]
	n.material_override = mat(hex)
	parent.add_child(n)
	n.position = at
	n.scale = size
	return n

func cylinder(parent: Node3D, at: Vector3, radius: float, height: float, hex: String) -> MeshInstance3D:
	var key = "cyl/%s/%s" % [radius,height]
	if not meshes.has(key):
		var c = CylinderMesh.new()
		c.top_radius = radius
		c.bottom_radius = radius
		c.height = height
		c.radial_segments = 12
		meshes[key] = c
	var n = MeshInstance3D.new()
	n.mesh = meshes[key]
	n.material_override = mat(hex,0.25)
	parent.add_child(n)
	n.position = at
	return n

func unit(parent: Node3D, hostile: bool, heavy: bool = false) -> Node3D:
	var root = Node3D.new()
	parent.add_child(root)
	var body = Node3D.new()
	body.name = "Body"
	root.add_child(body)
	var olive = "b65b45" if hostile else "628a80"
	var armor = "6a3937" if hostile else "34534e"
	var trim = "e8a26c" if hostile else "b2e1cd"
	var dark = "20292b"
	for side in [-1,1]:
		var leg = Node3D.new()
		leg.name = "LeftLeg" if side == -1 else "RightLeg"
		body.add_child(leg)
		leg.position = Vector3(side*0.16,0.56,0)
		box(leg,Vector3(0,-0.15,0),Vector3(0.23,0.33,0.26),olive)
		box(leg,Vector3(0,-0.32,-0.04),Vector3(0.25,0.18,0.25),armor)
		box(leg,Vector3(0,-0.47,0),Vector3(0.24,0.23,0.29),dark)
		box(leg,Vector3(0,-0.53,-0.07),Vector3(0.27,0.14,0.39),dark)
		box(body,Vector3(side*0.35,1.12,-0.03),Vector3(0.22,0.26,0.29),armor)
		var arm = box(body,Vector3(side*0.35,0.96,-0.23),Vector3(0.18,0.20,0.39),olive)
		arm.rotation.x = -0.15
		box(body,Vector3(side*0.33,0.95,-0.44),Vector3(0.18,0.17,0.17),dark)
	box(body,Vector3(0,0.88,0),Vector3(0.48,0.52,0.31),olive)
	box(body,Vector3(0,1.03,-0.13),Vector3(0.52,0.36,0.18),armor)
	box(body,Vector3(0,0.69,0),Vector3(0.52,0.12,0.37),dark)
	for x in [-0.16,0.0,0.16]:
		box(body,Vector3(x,0.86,-0.25),Vector3(0.12,0.18,0.12),dark)
	box(body,Vector3(0,1.06,0.24),Vector3(0.40,0.43,0.23),armor)
	sphere(body,Vector3(0,1.39,-0.02),Vector3(0.35,0.38,0.34),"c5a58b")
	sphere(body,Vector3(0,1.50,0.0),Vector3(0.47,0.35,0.46),armor)
	box(body,Vector3(0,1.41,-0.20),Vector3(0.35,0.10,0.09),dark,0.4)
	box(body,Vector3(0,1.42,-0.25),Vector3(0.28,0.045,0.02),trim,0.3,0.35)
	box(body,Vector3(0.19,1.16,0.22),Vector3(0.035,0.37,0.035),dark)
	var weapon = Node3D.new()
	weapon.name = "Weapon"
	body.add_child(weapon)
	weapon.position = Vector3(0.15,0.96,-0.46)
	equip(weapon,0)
	if heavy:
		root.scale = Vector3.ONE*1.35
	if hostile:
		root.rotation.y = PI
	return root

func equip(weapon: Node3D, tier: int) -> void:
	for child in weapon.get_children():
		weapon.remove_child(child)
		child.queue_free()
	var dark = "202b30"
	var color = ["7c8c8d","9ec5bd","d6b46d","79b6ef"][clampi(tier,0,3)]
	box(weapon,Vector3(0,0,0),Vector3(0.17+0.03*tier,0.17,0.57+0.08*tier),dark,0.6)
	box(weapon,Vector3(0,0.075,-0.13),Vector3(0.19,0.07,0.29),color,0.5)
	box(weapon,Vector3(0,-0.12,0.04),Vector3(0.11,0.18,0.16),dark)
	box(weapon,Vector3(0,0.01,0.34),Vector3(0.14,0.12,0.19),dark)
	var barrel = cylinder(weapon,Vector3(0,0,-0.48-0.09*tier),0.035+0.012*tier,0.38,color)
	barrel.rotation.x = PI/2.0
	if tier >= 2:
		for x in [-0.08,0.08]:
			var extra = cylinder(weapon,Vector3(x,0,-0.43),0.035,0.42,dark)
			extra.rotation.x = PI/2.0
	if tier == 3:
		box(weapon,Vector3(0,0,-0.25),Vector3(0.22,0.05,0.4),"70d8ff",0.0,1.8)

func crate(parent: Node3D, kind: int) -> Node3D:
	var root = Node3D.new()
	parent.add_child(root)
	var color = ["72e6b0","f7c470","72baff"][kind]
	box(root,Vector3(0,0.7,0),Vector3(2.15,1.4,1.20),"263a40",0.45)
	for x in [-1.0,1.0]:
		box(root,Vector3(x,0.7,0),Vector3(0.15,1.48,1.25),color,0.25,0.35)
	for y in [0.12,1.30]:
		box(root,Vector3(0,y,0.63),Vector3(2.0,0.12,0.1),"71848b",0.4)
	box(root,Vector3(0,0.73,0.63),Vector3(1.65,0.64,0.08),"172b32")
	box(root,Vector3(0,1.46,0),Vector3(1.7,0.07,0.80),color,0.25,0.9)
	var label = Label3D.new()
	label.name = "Counter"
	label.font_size = 82
	label.outline_size = 10
	label.modulate = Color(color)
	label.pixel_size = 0.007
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	root.add_child(label)
	label.position = Vector3(0,2.1,0)
	return root

func world(parent: Node3D) -> void:
	box(parent,Vector3(0,-0.35,-25),Vector3(18,0.6,112),"303c40")
	box(parent,Vector3(0,-0.035,-25),Vector3(14,0.06,112),"414a4a")
	for x in [-7.4,7.4]:
		box(parent,Vector3(x,0.07,-25),Vector3(0.55,0.16,112),"8a9693")
		box(parent,Vector3(x*1.11,0.49,-25),Vector3(0.27,0.98,112),"697878")
		for i in range(18):
			var z = 24-i*6
			box(parent,Vector3(x*1.11,0.92,z),Vector3(0.36,0.24,0.65),"b8b8a3")
	for x in [-2.45,2.45]:
		for i in range(20):
			box(parent,Vector3(x,0.009,27-i*5),Vector3(0.09,0.02,2.1),"bdac78")
	for x in [-6.65,6.65]:
		box(parent,Vector3(x,0.009,-25),Vector3(0.09,0.02,112),"d5d4bd")
	for i in range(10):
		for side in [-1,1]:
			var x = side*9.1
			var z = 16-i*10
			cylinder(parent,Vector3(x,1.9,z),0.10,3.8,"354b50")
			box(parent,Vector3(x-side*0.55,3.76,z),Vector3(1.2,0.16,0.24),"354b50")
			box(parent,Vector3(x-side*0.95,3.65,z),Vector3(0.34,0.1,0.28),"ffd7a0",0.0,1.4)
	var water = box(parent,Vector3(0,-2.5,-35),Vector3(230,0.2,200),"315c63")
	var shader = ShaderMaterial.new()
	shader.shader = load("res://water.gdshader")
	water.material_override = shader
	var rng = RandomNumberGenerator.new()
	rng.seed = 83
	for side in [-1,1]:
		for i in range(20):
			var x = side*rng.randf_range(24,62)
			var z = rng.randf_range(-100,-6)
			var h = rng.randf_range(4,17)
			var w = rng.randf_range(3,8)
			box(parent,Vector3(x,h/2-2,z),Vector3(w,h,w*0.8),"465c60")
			box(parent,Vector3(x,h-1.9,z),Vector3(w*0.9,0.32,w*0.75),"687d7e")
			for j in range(1,int(h/1.8)):
				box(parent,Vector3(x,j*1.8-1,z+w*0.41),Vector3(w*0.7,0.25,0.08),"293f46")
