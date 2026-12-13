extends "res://art.gd"

# Additional art layer. All gameplay nodes and their names remain compatible.
var selection_mesh: TorusMesh
var loaded_props: Dictionary = {}

func unit(parent: Node3D, hostile: bool, heavy: bool = false) -> Node3D:
	var root = super.unit(parent,hostile,heavy)
	var body = root.get_node("Body")
	var accent = "d68c64" if hostile else "8ccec1"
	var shell = "774944" if hostile else "476760"
	for side in [-1,1]:
		var shoulder = box(body,Vector3(side*0.37,1.19,-0.01),Vector3(0.26,0.12,0.30),shell,0.15)
		shoulder.rotation.z = side*-0.22
		box(body,Vector3(side*0.24,0.98,-0.23),Vector3(0.055,0.22,0.04),"b6aaa0")
		box(body,Vector3(side*0.24,0.73,0.04),Vector3(0.13,0.19,0.20),"343a38")
		box(body,Vector3(side*0.17,1.49,-0.11),Vector3(0.065,0.12,0.15),shell)
		box(body,Vector3(side*0.15,0.95,0.37),Vector3(0.055,0.30,0.04),"263636")
	box(body,Vector3(0,1.51,-0.20),Vector3(0.13,0.045,0.10),"263636",0.4)
	box(body,Vector3(0,1.15,-0.235),Vector3(0.17,0.025,0.025),accent,0,0.6)
	box(body,Vector3(0,1.14,0.385),Vector3(0.20,0.045,0.025),accent,0,0.6)
	if heavy:
		box(body,Vector3(0,1.05,-0.30),Vector3(0.43,0.31,0.14),"54413d",0.35)
		for x in [-0.38,0.38]:
			box(body,Vector3(x,1.18,0.0),Vector3(0.30,0.25,0.39),"70524a",0.3)
	var generated = "res://assets/generated/%s_rig.glb" % ("hostile" if hostile else "vanguard")
	if ResourceLoader.exists(generated):
		var packed = load(generated)
		if packed is PackedScene:
			var rig = packed.instantiate()
			var torso = rig.find_child("TorsoRig",true,false)
			var left = rig.find_child("LeftLegRig",true,false)
			var right = rig.find_child("RightLegRig",true,false)
			if torso is Node3D and left is Node3D and right is Node3D:
				# Retain the gameplay's pivots and replace only their visuals.
				_swap_visuals(body,torso)
				_swap_visuals(body.get_node("LeftLeg"),left)
				_swap_visuals(body.get_node("RightLeg"),right)
				rig.free()
			else:
				rig.free()
	if not hostile:
		if selection_mesh == null:
			selection_mesh = TorusMesh.new()
			selection_mesh.inner_radius = 0.32
			selection_mesh.outer_radius = 0.36
			selection_mesh.rings = 16
			selection_mesh.ring_segments = 8
		var ring = MeshInstance3D.new()
		ring.mesh = selection_mesh
		ring.material_override = mat("71c6b7",0,0.5)
		root.add_child(ring)
		ring.position.y = 0.02
		ring.scale.y = 0.3
	return root

func equip(weapon: Node3D,tier: int) -> void:
	super.equip(weapon,tier)
	var palette = ["809c96","aacbbb","e7b66c","71d6f5"]
	box(weapon,Vector3(0,0.125,-0.04),Vector3(0.10,0.065,0.10),"263036",0.4)
	box(weapon,Vector3(0,0.159,-0.04),Vector3(0.075,0.03,0.075),palette[tier],0.5)
	for i in range(3+tier):
		box(weapon,Vector3(0.1+0.013*tier,0.035,-0.11-i*0.045),Vector3(0.015,0.05,0.018),palette[tier],0.5)

func crate(parent: Node3D,kind: int) -> Node3D:
	var root = super.crate(parent,kind)
	var color = ["72e6b0","f7c470","72baff"][kind]
	for side in [-1,1]:
		for z in [-0.52,0.52]:
			box(root,Vector3(side*0.91,1.48,z),Vector3(0.22,0.10,0.20),"93a09c",0.45)
		box(root,Vector3(side*0.77,0.18,0.67),Vector3(0.22,0.10,0.11),color,0.1,1.0)
		box(root,Vector3(side*0.77,1.17,0.67),Vector3(0.22,0.10,0.11),color,0.1,1.0)
	for x in [-0.45,0.45]:
		box(root,Vector3(x,0.39,0.68),Vector3(0.18,0.09,0.06),"788b8a",0.5)
	var emblem = Label3D.new()
	emblem.text = ["+","▲","×"][kind]
	emblem.font_size = 100
	emblem.pixel_size = 0.005
	emblem.modulate = Color(color)
	root.add_child(emblem)
	emblem.position = Vector3(0,0.72,0.70)
	return root

func world(parent: Node3D) -> void:
	super.world(parent)
	# Overlay the road with procedural asphalt and cracks without replacing the base.
	var surface = box(parent,Vector3(0,-0.008,-25),Vector3(13.9,0.02,112),"4d5351")
	var shader = ShaderMaterial.new()
	shader.shader = load("res://asphalt.gdshader")
	surface.material_override = shader
	var rng = RandomNumberGenerator.new()
	rng.seed = 709
	for side in [-1,1]:
		for i in range(16):
			var z = 21-i*6.5
			var x = side*7.0
			box(parent,Vector3(x,0.075,z),Vector3(0.35,0.12,0.65),"c5a363",0.1)
			if i%3==0:
				_barrier(parent,Vector3(side*7.65,0,z),side)
			if i%4==0:
				_debris(parent,Vector3(side*6.7,0,z-2.0),rng)
		for i in range(6):
			var z = 11-i*17.0
			_support(parent,Vector3(side*5.7,-1.7,z))
		_wreck(parent,Vector3(side*10.0,-0.05,-7.0-side*9.0),side)
		_wreck(parent,Vector3(side*10.0,-0.05,-43.0+side*7.0),-side)
		for i in range(5):
			var x = side*(18.0+i*5.5)
			var z = -45.0-i*6.0
			box(parent,Vector3(x,-1.6,z),Vector3(8.0,0.9,18.0),"657170")
			for j in range(2):
				_container(parent,Vector3(x+j*1.1,-0.75,z+j*4.5),["83594c","54686b","8c8264"][(i+j)%3])
	# Buildings receive modular facade details and warm lit windows.
	for side in [-1,1]:
		for i in range(6):
			_facade(parent,Vector3(side*(18+i%2*6),0,-20-i*10),i)
	# Broken gantry beyond the combat area.
	for x in [-7.8,7.8]:
		box(parent,Vector3(x,3.3,-32),Vector3(0.30,6.6,0.44),"43565b",0.5)
	box(parent,Vector3(0,6.5,-32),Vector3(15.8,0.25,0.40),"43565b",0.5)
	var sign = box(parent,Vector3(-3.3,5.9,-31.72),Vector3(5.1,1.12,0.10),"244b50",0.1)
	var label = Label3D.new()
	label.text = "SECTOR 07   /   EVAC ROUTE"
	label.font_size = 48
	label.pixel_size = 0.008
	label.modulate = Color("bdcec5")
	parent.add_child(label)
	label.position = sign.position+Vector3(0,0,0.065)
	for i in range(24):
		var side = -1 if i%2==0 else 1
		var x = side*rng.randf_range(17,52)
		var z = rng.randf_range(-100,-48)
		var height = rng.randf_range(8,24)
		box(parent,Vector3(x,height*0.5-2,z),Vector3(rng.randf_range(4,8),height,rng.randf_range(4,8)),"586e72")
		for y in range(3,int(height),3):
			box(parent,Vector3(x,y-2,z+4.05),Vector3(2.4,0.08,0.04),"a99e7d")
	# Low shoreline silhouettes and distant smoke columns.
	for i in range(5):
		_smoke(parent,Vector3(-22.0+i*12.0,0,-66.0-i*4.0),i)

func _barrier(parent: Node3D,at: Vector3,side: int) -> void:
	var r = Node3D.new()
	parent.add_child(r)
	r.position = at
	box(r,Vector3(0,0.20,0),Vector3(0.52,0.40,2.20),"858b81")
	box(r,Vector3(0,0.44,0),Vector3(0.34,0.40,2.05),"a3a99c")
	for i in range(4):
		var stripe = box(r,Vector3(-side*0.178,0.52,-0.75+i*0.5),Vector3(0.018,0.20,0.25),"d6ae65")
		stripe.rotation.x = 0.55

func _support(parent: Node3D,at: Vector3) -> void:
	box(parent,at,Vector3(1.0,3.8,1.5),"67797c")
	box(parent,at+Vector3(0,1.6,0),Vector3(2.4,0.40,2.0),"52676c")

func _debris(parent: Node3D,at: Vector3,rng: RandomNumberGenerator) -> void:
	for i in range(6):
		var n = box(parent,at+Vector3(rng.randf_range(-0.3,0.3),0.05,rng.randf_range(-1,1)),Vector3(rng.randf_range(0.13,0.33),rng.randf_range(0.08,0.16),rng.randf_range(0.12,0.36)),"737774")
		n.rotation.y = rng.randf()*TAU

func _container(parent: Node3D,at: Vector3,color: String) -> void:
	var r = Node3D.new()
	parent.add_child(r)
	r.position = at
	box(r,Vector3(0,0.9,0),Vector3(2.4,1.8,4.2),color,0.3)
	for j in range(10):
		for x in [-1.22,1.22]:
			box(r,Vector3(x,0.91,-1.9+j*0.42),Vector3(0.065,1.6,0.09),color,0.4)
	for x in [-1.16,1.16]:
		for z in [-2.04,2.04]:
			box(r,Vector3(x,0.92,z),Vector3(0.13,1.84,0.13),"969b8c",0.3)

func _wreck(parent: Node3D,at: Vector3,side: int) -> void:
	var r = Node3D.new()
	parent.add_child(r)
	r.position = at
	r.rotation.y = side*0.22
	var asset_path = "res://assets/generated/armored_wreck.glb"
	if ResourceLoader.exists(asset_path):
		var asset = load(asset_path)
		if asset is PackedScene:
			r.add_child(asset.instantiate())
			return
	box(r,Vector3(0,0.65,0),Vector3(2.05,0.85,3.6),"65584a",0.5)
	box(r,Vector3(0,1.25,0.25),Vector3(1.8,0.65,1.8),"4d5149",0.45)
	box(r,Vector3(0,1.26,-0.69),Vector3(1.55,0.47,0.08),"273a3e",0.45)
	for x in [-1.04,1.04]:
		for z in [-1.16,1.16]:
			var wheel = cylinder(r,Vector3(x,0.40,z),0.43,0.29,"22292a")
			wheel.rotation.z = PI/2.0
		box(r,Vector3(x,0.83,0),Vector3(0.12,0.42,2.25),"9c8b6a",0.3)

func _smoke(parent: Node3D,at: Vector3,index: int) -> void:
	var r = Node3D.new()
	parent.add_child(r)
	r.position = at
	var mesh = QuadMesh.new()
	mesh.size = Vector2(7.5,17.0)
	var n = MeshInstance3D.new()
	n.mesh = mesh
	var shader = ShaderMaterial.new()
	shader.shader = load("res://smoke.gdshader")
	shader.set_shader_parameter("phase",float(index)*1.7)
	n.material_override = shader
	r.add_child(n)
	n.position.y = 8.5

func _swap_visuals(target: Node3D, source: Node3D) -> void:
	# Generated source groups are in matching local coordinates. No physics or
	# animation node is removed. Duplicate before the temporary scene is freed.
	for child in target.get_children():
		if child is MeshInstance3D:
			target.remove_child(child)
			child.queue_free()
	for child in source.get_children():
		if child is Node3D:
			target.add_child(child.duplicate())

func _facade(parent: Node3D,at: Vector3,index: int) -> void:
	var r = Node3D.new()
	parent.add_child(r)
	r.position = at
	var height = 8.0+float(index%3)*3.3
	var width = 4.8+float(index%2)*1.5
	box(r,Vector3(0,height*0.5-1.0,0),Vector3(width,height,5.2),"38464e")
	box(r,Vector3(0,height-0.8,0),Vector3(width+0.22,0.38,5.4),"56646a")
	for floor_index in range(1,int(height/1.5)):
		var y = float(floor_index)*1.5-0.6
		box(r,Vector3(0,y-0.55,2.63),Vector3(width,0.11,0.12),"657179")
		for col in range(3):
			var x = (col-1)*width/3.3
			var light = (floor_index+col+index)%7==0
			box(r,Vector3(x,y,2.64),Vector3(width*0.21,0.79,0.08),"b08b51" if light else "1b303a",0.15,0.25 if light else 0.0)
		for side in [-1,1]:
			box(r,Vector3(side*(width*0.5+0.015),y,0),Vector3(0.06,0.82,3.7),"233840",0.15)
	for x in [-width*0.5,width*0.5]:
		box(r,Vector3(x,height*0.5-1,2.65),Vector3(0.14,height,0.14),"77817d")
	box(r,Vector3(0,height-0.25,0.4),Vector3(1.7,0.7,1.8),"283d43")
