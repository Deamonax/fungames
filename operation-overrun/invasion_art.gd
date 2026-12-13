extends "res://cinematic_art.gd"

const Rules = preload("res://invasion_rules.gd")

func _joint(parent: Node3D, at: Vector3, name: String) -> Node3D:
	var node = Node3D.new()
	node.name = name
	parent.add_child(node)
	node.position = at
	return node

func _link(parent: Node3D,a: Vector3,b: Vector3,r: float,color: String) -> MeshInstance3D:
	var n = cylinder(parent,(a+b)*0.5,r,a.distance_to(b),color)
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	return n

func _spike(parent: Node3D,a: Vector3,b: Vector3,r: float,color: String) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	var key = "spike/%s/%s" % [r,snappedf(a.distance_to(b),0.01)]
	if not meshes.has(key):
		var m = CylinderMesh.new()
		m.top_radius = 0.008
		m.bottom_radius = r
		m.height = a.distance_to(b)
		m.radial_segments = 8
		meshes[key] = m
	n.mesh = meshes[key]
	n.material_override = mat(color,0.12)
	parent.add_child(n)
	n.position = (a+b)*0.5
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	return n

func _glow(parent: Node3D, at: Vector3,size: Vector3,color: String) -> MeshInstance3D:
	var n = sphere(parent,at,size,color)
	n.material_override = mat(color,0.1,2.1)
	return n

func equip(weapon: Node3D,tier: int) -> void:
	super.equip(weapon,clampi(tier,0,3))
	if tier==0: return
	var color: String = Rules.WEAPONS[tier].color
	if tier==1:
		for x in [-0.08,0.08]:
			var barrel = cylinder(weapon,Vector3(x,0,-0.45),0.065,0.52,"38434a")
			barrel.rotation.x = PI/2
	elif tier==2:
		for i in range(5):
			var angle = TAU*i/5.0
			var barrel = cylinder(weapon,Vector3(cos(angle)*0.09,sin(angle)*0.09,-0.55),0.028,0.55,"31383b")
			barrel.rotation.x = PI/2
	elif tier==3:
		box(weapon,Vector3(0,0,-0.28),Vector3(0.31,0.31,0.65),"3c4647",0.5)
		for x in [-0.08,0.08]:
			for y in [-0.08,0.08]:
				var tube = cylinder(weapon,Vector3(x,y,-0.65),0.062,0.18,color)
				tube.rotation.x = PI/2
	elif tier==4:
		for x in [-0.14,0.14]:
			cylinder(weapon,Vector3(x,0.04,0.14),0.07,0.25,"a06a3f")
		_glow(weapon,Vector3(0,0,-0.69),Vector3.ONE*0.12,color)
	elif tier==5:
		for i in range(4):
			var coil = cylinder(weapon,Vector3(0,0,-0.22-i*0.12),0.15,0.055,color)
			coil.rotation.x = PI/2
			coil.material_override = mat(color,0.2,1.3)
	elif tier==6:
		for x in [-0.13,0.13]:
			box(weapon,Vector3(x,0,-0.60),Vector3(0.065,0.12,0.70),"38434c",0.55)
			box(weapon,Vector3(x,0.07,-0.60),Vector3(0.025,0.02,0.65),color,0.2,1.7)
	elif tier==7:
		for x in [-0.13,0.13]:
			var tank = cylinder(weapon,Vector3(x,0,0.03),0.085,0.38,"678e9b")
			tank.rotation.x = PI/2
		_glow(weapon,Vector3(0,0,-0.64),Vector3(0.20,0.20,0.26),color)

func monster(parent: Node3D,kind: int) -> Node3D:
	var root = _joint(parent,Vector3.ZERO,"Creature")
	var body = _joint(root,Vector3.ZERO,"Body")
	var shell = ["3a5146","47403d","323941","492d40","344b36","6a4732","42374e","2b344e","584038"][kind]
	var flesh = ["73866a","8c6550","7d6554","a4656e","8a9b49","b57a44","867297","4e7196","9f6b52"][kind]
	var glow = ["a8ee79","ffad60","ff734c","fa8298","cfff47","ffae35","bf9aff","79dfff","fca05c"][kind]
	if kind==7:
		# Floating eye with a segmented crown and trailing tendrils.
		sphere(body,Vector3(0,1.35,0),Vector3(1.45,1.45,1.25),shell)
		_glow(body,Vector3(0,1.35,0.53),Vector3(0.83,0.83,0.28),glow)
		sphere(body,Vector3(0,1.35,0.68),Vector3(0.26,0.62,0.13),"202a34")
		for i in range(8):
			var angle = TAU*i/8.0
			var at = Vector3(cos(angle)*0.59,1.35+sin(angle)*0.59,0)
			_spike(body,at,at+Vector3(cos(angle)*0.47,sin(angle)*0.47,-0.35),0.13,flesh)
			var tentacle = _joint(body,at,"Limb%d" % i)
			_link(tentacle,Vector3.ZERO,Vector3(cos(angle)*0.26,sin(angle)*0.26,-0.55),0.075,flesh)
			_spike(tentacle,Vector3(cos(angle)*0.26,sin(angle)*0.26,-0.55),Vector3(cos(angle)*0.4,sin(angle)*0.4,-1.0),0.075,shell)
		return root
	if kind==6:
		sphere(body,Vector3(0,1.25,0),Vector3(0.72,0.65,1.45),shell)
		sphere(body,Vector3(0,1.24,0.65),Vector3(0.46,0.49,0.52),flesh)
		for side in [-1,1]:
			var wing = _joint(body,Vector3(side*0.24,1.33,-0.12),"Limb%d" % (0 if side==-1 else 1))
			var wing_mesh = sphere(wing,Vector3(side*0.68,0,-0.15),Vector3(1.55,0.10,0.76),flesh)
			wing_mesh.rotation.y = side*0.40
			_spike(wing,Vector3(side*0.10,0,0.18),Vector3(side*1.50,0,-0.28),0.085,shell)
			_spike(wing,Vector3(side*0.32,0,-0.3),Vector3(side*1.25,0,-0.87),0.07,shell)
			_glow(body,Vector3(side*0.12,1.32,0.87),Vector3(0.12,0.13,0.11),glow)
		_spike(body,Vector3(0,1.2,-0.55),Vector3(0,0.88,-1.35),0.14,flesh)
		return root
	var large = kind==8
	var scale_factor = 2.45 if large else (1.35 if kind==1 else 1.0)
	var leg_count = 8 if large or kind==1 else 6
	var width = 0.63 if kind!=3 else 0.44
	var height = 0.79 if kind!=3 else 0.48
	var length = 1.35 if kind!=3 else 1.65
	sphere(body,Vector3(0,height,-0.18),Vector3(width*1.55,height*1.42,length*1.15),shell)
	sphere(body,Vector3(0,height*0.8,0.54),Vector3(width*1.14,height*0.9,0.68),flesh)
	for i in range(4):
		var z = -0.75+i*0.29
		sphere(body,Vector3(0,height*1.37,z),Vector3(width*1.42,0.26,0.46),shell)
		_spike(body,Vector3(0,height*1.48,z),Vector3(0,height*1.88,z-0.18),0.12,flesh)
	for side in [-1,1]:
		for i in range(leg_count/2):
			var z = -0.55+i*0.44
			var pivot = _joint(body,Vector3(side*width*0.48,height*0.80,z),"Limb%d" % (i+(leg_count/2 if side==1 else 0)))
			var knee = Vector3(side*0.46,0.18,0.16 if i%2==0 else -0.18)
			var foot = Vector3(side*0.78,-height*0.78,0.38 if i%2==0 else -0.25)
			_link(pivot,Vector3.ZERO,knee,0.095,flesh)
			_spike(pivot,knee,foot,0.12,shell)
			sphere(pivot,knee,Vector3.ONE*0.22,shell)
		_glow(body,Vector3(side*0.15,height*0.91,0.84),Vector3(0.15,0.14,0.12),glow)
		_spike(body,Vector3(side*0.25,height*0.64,0.69),Vector3(side*0.43,height*0.44,1.14),0.11,shell)
		if kind==1 or large:
			for z in [-0.56,-0.16,0.24]:
				_spike(body,Vector3(side*0.35,height*1.3,z),Vector3(side*0.82,height*1.52,z-0.22),0.19,flesh)
	if kind==4:
		var sac = sphere(body,Vector3(0,0.94,-0.44),Vector3(0.85,0.92,1.02),glow)
		sac.material_override = mat("789d38",0,0.35)
		for side in [-1,1]:
			_link(body,Vector3(side*0.35,0.88,-0.45),Vector3(side*0.27,0.68,0.59),0.075,flesh)
	if kind==5:
		sphere(body,Vector3(0,0.86,-0.5),Vector3(1.17,1.23,1.38),flesh)
		for i in range(6):
			var angle = TAU*i/6.0
			_glow(body,Vector3(cos(angle)*0.46,0.91+sin(angle)*0.46,-0.78),Vector3.ONE*0.20,glow)
	if large:
		sphere(body,Vector3(0,0.77,-0.93),Vector3(1.28,1.12,1.75),flesh)
		for i in range(5):
			_glow(body,Vector3(-0.4+i*0.2,1.14,-1.13),Vector3.ONE*0.20,glow)
		for side in [-1,1]:
			_spike(body,Vector3(side*0.2,1.1,0.56),Vector3(side*0.65,1.8,0.48),0.16,shell)
	root.scale = Vector3.ONE*scale_factor
	return root

func animate_monster(root: Node3D,kind: int,t: float,speed: float) -> void:
	var body = root.get_node("Body")
	if kind==6 or kind==7:
		body.position.y = sin(t*3.0)*0.19
	else:
		body.position.y = absf(sin(t*8.0*speed))*0.06
	for child in body.get_children():
		if child is Node3D and str(child.name).begins_with("Limb"):
			var i = int(str(child.name).trim_prefix("Limb"))
			if kind==6:
				child.rotation.z = sin(t*11.0)*0.55*(1 if i==0 else -1)
			else:
				child.rotation.x = sin(t*9.0*speed+i*1.5)*0.28
				child.rotation.y = cos(t*7.0*speed+i)*0.16

func danger_zone(parent: Node3D,at: Vector3,radius: float) -> Node3D:
	var root = _joint(parent,at,"Danger")
	var outline = MeshInstance3D.new()
	var torus = TorusMesh.new()
	torus.inner_radius = radius-0.11
	torus.outer_radius = radius
	torus.rings = 32
	torus.ring_segments = 6
	outline.mesh = torus
	var outline_mat = StandardMaterial3D.new()
	outline_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	outline_mat.albedo_color = Color("ff453d")
	outline.material_override = outline_mat
	root.add_child(outline)
	outline.scale.y = 0.25
	var fill = MeshInstance3D.new()
	fill.name = "Fill"
	var disc = CylinderMesh.new()
	disc.top_radius = radius-0.1
	disc.bottom_radius = radius-0.1
	disc.height = 0.018
	disc.radial_segments = 32
	fill.mesh = disc
	var material = StandardMaterial3D.new()
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(1.0,0.10,0.06,0.46)
	fill.material_override = material
	root.add_child(fill)
	fill.scale = Vector3(0.01,1,0.01)
	return root
