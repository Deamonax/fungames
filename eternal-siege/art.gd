extends RefCounted

const Rules = preload("res://rules.gd")
var mats: Dictionary = {}
var meshes: Dictionary = {}
var rng = RandomNumberGenerator.new()

func material(hex: String, glow: float = 0.0) -> StandardMaterial3D:
	var key = hex+str(glow)
	if mats.has(key): return mats[key]
	var m = StandardMaterial3D.new()
	m.albedo_color = Color(hex)
	m.roughness = 0.83
	if glow>0:
		m.emission_enabled = true
		m.emission = Color(hex)
		m.emission_energy_multiplier = glow
	mats[key] = m
	return m

func node(parent: Node3D, at: Vector3) -> Node3D:
	var n = Node3D.new()
	parent.add_child(n)
	n.position = at
	return n

func shape(parent: Node3D, at: Vector3, mesh: Mesh, color: String, glow: float = 0.0) -> MeshInstance3D:
	var n = MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material(color,glow)
	parent.add_child(n)
	n.position = at
	return n

func box(parent: Node3D, at: Vector3, size: Vector3, color: String) -> MeshInstance3D:
	var key = "box"+str(size)
	if not meshes.has(key):
		var m = BoxMesh.new()
		m.size = size
		meshes[key] = m
	return shape(parent,at,meshes[key],color)

func ball(parent: Node3D,at: Vector3,size: Vector3,color: String,glow: float = 0.0) -> MeshInstance3D:
	if not meshes.has("sphere"):
		var m = SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = 12
		m.rings = 7
		meshes["sphere"] = m
	var n = shape(parent,at,meshes["sphere"],color,glow)
	n.scale = size
	return n

func pillar(parent: Node3D,at: Vector3,bot: float,top: float,height: float,color: String,sides: int = 8,glow: float = 0.0) -> MeshInstance3D:
	var key = "cyl/%s/%s/%s/%s" % [bot,top,height,sides]
	if not meshes.has(key):
		var m = CylinderMesh.new()
		m.bottom_radius = bot
		m.top_radius = top
		m.height = height
		m.radial_segments = sides
		meshes[key] = m
	return shape(parent,at,meshes[key],color,glow)

func crystal(parent: Node3D,at: Vector3,r: float,h: float,color: String) -> Node3D:
	var n = node(parent,at)
	pillar(n,Vector3(0,h*0.14,0),r,r,h*0.55,color,5,0.5)
	pillar(n,Vector3(0,h*0.60,0),r,0.0,h*0.38,color,5,0.7)
	pillar(n,Vector3(0,-h*0.25,0),0.0,r,h*0.24,color,5,0.4)
	return n

func link(parent: Node3D,a: Vector3,b: Vector3,r: float,color: String) -> MeshInstance3D:
	var n = pillar(parent,(a+b)*0.5,r,r,a.distance_to(b),color,6)
	n.quaternion = Quaternion(Vector3.UP,(b-a).normalized())
	return n

func pad(parent: Node3D,p: Vector2) -> Node3D:
	var n = node(parent,Vector3(p.x,0,p.y))
	pillar(n,Vector3(0,0.06,0),0.78,0.78,0.15,"606957",8)
	pillar(n,Vector3(0,0.15,0),0.68,0.68,0.07,"b2a57d",8)
	pillar(n,Vector3(0,0.195,0),0.52,0.52,0.03,"555f53",8)
	box(n,Vector3(0,0.22,0),Vector3(0.65,0.03,0.09),"dbc68c")
	box(n,Vector3(0,0.22,0),Vector3(0.09,0.03,0.65),"dbc68c")
	return n

func tower(parent: Node3D,p: Vector2,kind: int,level: int,spec: int,mastery: int = 0) -> Node3D:
	var n = node(parent,Vector3(p.x,0.19,p.y))
	var col: String = Rules.TOWERS[kind].color
	var h = 1.45+0.27*level+0.10*mastery
	pillar(n,Vector3(0,0.14,0),0.66,0.59,0.28,"7b827b",8)
	pillar(n,Vector3(0,h*0.5,0),0.46,0.35,h,["60786b","6a6e73","657f91","6d6689","795a4c","536c4d"][kind],8)
	for i in range(6):
		var a = TAU*i/6.0
		var buttress = box(n,Vector3(cos(a)*0.39,0.62,sin(a)*0.39),Vector3(0.15,0.95,0.18),"9a9b82")
		buttress.rotation.y = -a
	for y in [0.35,h-0.18]:
		pillar(n,Vector3(0,y,0),0.51,0.51,0.11,"aca18a",8)
	var head = node(n,Vector3(0,h+0.08,0))
	head.name = "Head"
	pillar(head,Vector3(0,0.01,0),0.62,0.62,0.22,"9ba59a",8)
	match kind:
		0:
			for i in range(6):
				var a = TAU*i/6
				box(head,Vector3(cos(a)*0.48,0.23,sin(a)*0.48),Vector3(0.22,0.30,0.22),"c9bb93")
			pillar(head,Vector3(0,0.6,0),0.58,0.0,0.75,"516f61",8)
			pillar(head,Vector3(0,0.23,0),0.08,0.08,0.50,"b5aa7f")
			for s in [-1,1]:
				link(head,Vector3(s*0.3,0.2,-0.15),Vector3(0,0.22,-0.52),0.04,col)
		1:
			pillar(head,Vector3(0,0.18,0),0.38,0.40,0.35,"444f58")
			var barrel = pillar(head,Vector3(0,0.40,-0.38),0.18,0.16,0.90,"3b4548")
			barrel.rotation.x = PI/2
			var rim = pillar(head,Vector3(0,0.40,-0.81),0.21,0.21,0.13,col)
			rim.rotation.x = PI/2
			for s in [-1,1]:
				ball(head,Vector3(s*0.39,0.22,0),Vector3(0.29,0.29,0.29),"596463")
		2:
			crystal(head,Vector3(0,0.62,0),0.32,0.94,col)
			for i in range(4):
				var a = TAU*i/4
				var shard = crystal(head,Vector3(cos(a)*0.40,0.30,sin(a)*0.40),0.13,0.46,"b7efff")
				shard.rotation.z = cos(a)*0.28
		3:
			pillar(head,Vector3(0,0.37,0),0.10,0.10,0.65,"d3bf91")
			ball(head,Vector3(0,0.67,0),Vector3.ONE*0.55,col,1.3)
			for i in range(4):
				var a = TAU*i/4
				var x = cos(a)*0.45
				var z = sin(a)*0.45
				link(head,Vector3(x,0.12,z),Vector3(x,0.64,z),0.055,"8b8b92")
				ball(head,Vector3(x,0.64,z),Vector3.ONE*0.17,col,1.0)
		4:
			pillar(head,Vector3(0,0.16,0),0.42,0.55,0.22,"422e2a")
			ball(head,Vector3(0,0.49,0),Vector3(0.49,0.75,0.49),col,1.5)
			ball(head,Vector3(0,0.43,0),Vector3(0.28,0.5,0.28),"ffe398",2.0)
			for i in range(5):
				var a = TAU*i/5
				pillar(head,Vector3(cos(a)*0.44,0.33,sin(a)*0.44),0.10,0.03,0.58,"a68b70")
		5:
			ball(head,Vector3(0,0.34,0),Vector3(0.85,0.58,0.85),"385a42")
			for i in range(5):
				var a = TAU*i/5
				var vine = ball(head,Vector3(cos(a)*0.40,0.51,sin(a)*0.40),Vector3(0.32,0.35,0.32),col)
				vine.rotation.y = a
			ball(head,Vector3(0,0.73,0),Vector3.ONE*0.40,"d1f6a0",0.7)
	if level>=2:
		for i in range(4):
			var a = TAU*i/4
			crystal(n,Vector3(cos(a)*0.52,0.5,sin(a)*0.52),0.08,0.28,col)
	if level>=3:
		pillar(n,Vector3(0,h-0.44,0),0.54,0.54,0.09,col,8,0.5)
		for i in range(3 if spec==0 else 5):
			var a = TAU*i/(3 if spec==0 else 5)
			ball(head,Vector3(cos(a)*0.51,0.9,sin(a)*0.51),Vector3.ONE*0.13,col,1.5)
	for i in range(mastery):
		var y = h-0.65-i*0.18
		pillar(n,Vector3(0,y,0),0.53,0.53,0.055,col,8,0.8)
		for j in range(3):
			var angle = TAU*j/3+i*0.6
			ball(head,Vector3(cos(angle)*0.63,0.90+i*0.14,sin(angle)*0.63),Vector3.ONE*0.11,col,1.3)
	return n

func _tree(parent: Node3D,p: Vector3,size: float,variant: int) -> void:
	var n = node(parent,p)
	n.scale = Vector3.ONE*size
	pillar(n,Vector3(0,0.48,0),0.12,0.08,0.95,"6e5a44",6)
	if variant==0:
		for i in range(3):
			pillar(n,Vector3(0,0.9+i*0.37,0),0.64-i*0.13,0.035,0.72,["3c7359","477f5c","68966a"][i],7)
	else:
		ball(n,Vector3(0,1.18,0),Vector3(1.05,1.2,0.98),"4f8057")
		ball(n,Vector3(-0.25,0.95,0.11),Vector3(0.65,0.65,0.65),"61925e")
		ball(n,Vector3(0.23,1.32,-0.10),Vector3(0.63,0.72,0.62),"79a36a")

func world(parent: Node3D, routes: Array, pads: Array) -> void:
	rng.seed = 8271
	box(parent,Vector3(0,-0.92,0),Vector3(26.8,1.35,16.9),"625b50")
	var ground = box(parent,Vector3(0,-0.22,0),Vector3(26.3,0.45,16.4),"69845a")
	var grass = ShaderMaterial.new()
	grass.shader = preload("res://terrain.gdshader")
	ground.material_override = grass
	var water = box(parent,Vector3(0,-1.62,0),Vector3(65,0.22,55),"387d89")
	var sm = ShaderMaterial.new()
	sm.shader = preload("res://water.gdshader")
	water.material_override = sm
	for x in range(-13,14):
		for z in [-8.1,8.1]:
			box(parent,Vector3(x,-0.55,z),Vector3(0.9,0.7,0.6),["777767","777264","8b8270"][rng.randi_range(0,2)])
	var road_mat = ShaderMaterial.new()
	road_mat.shader = preload("res://road.gdshader")
	for route in routes:
		for i in range(route.size()-1):
			var a: Vector2 = route[i]
			var b: Vector2 = route[i+1]
			var d = b-a
			var mid = (a+b)*0.5
			var edge = box(parent,Vector3(mid.x,0.012,mid.y),Vector3(1.95,0.055,d.length()+1.65),"525f50")
			edge.rotation.y = atan2(d.x,d.y)
			var road = box(parent,Vector3(mid.x,0.045,mid.y),Vector3(1.61,0.035,d.length()+1.48),"c1a47a")
			road.rotation.y = atan2(d.x,d.y)
			road.material_override = road_mat
		for i in range(route.size()):
			var p: Vector2 = route[i]
			var corner = pillar(parent,Vector3(p.x,0.05,p.y),0.81,0.81,0.04,"c1a47a",12)
			corner.material_override = road_mat
	for i in range(390):
		var p = Vector2(rng.randf_range(-12.9,12.9),rng.randf_range(-7.7,7.7))
		var clear = true
		for route in routes:
			for j in range(route.size()-1):
				var close = Geometry2D.get_closest_point_to_segment(p,route[j],route[j+1])
				if p.distance_to(close)<1.17: clear = false
		for pos in pads:
			if p.distance_to(pos)<1.05: clear = false
		if p.x>10 and absf(p.y)<2.8: clear = false
		if not clear: continue
		var at = Vector3(p.x,0,p.y)
		if i<95:
			_tree(parent,at,rng.randf_range(0.55,1.10),i%2)
		elif i<170:
			ball(parent,at+Vector3.UP*0.11,Vector3(0.39,0.28,0.34),["879084","a39c83","647966"][i%3])
		else:
			var c = ["85a467","76955e","b3b57a"][i%3]
			pillar(parent,at+Vector3.UP*0.025,rng.randf_range(0.13,0.33),0.12,0.04,c,5)
	for p in pads: pad(parent,p)
	for i in range(28):
		var x = -12.8+i*0.92
		for side in [-1,1]:
			var rock = ball(parent,Vector3(x,-0.70,side*8.15),Vector3(rng.randf_range(0.7,1.3),rng.randf_range(0.65,1.4),0.78),"777b70")
			rock.rotation.y = rng.randf()*TAU
	# Gate and citadel at the converging paths.
	var castle = node(parent,Vector3(11.9,0,0))
	box(castle,Vector3(0,0.88,0),Vector3(1.6,1.75,3.8),"a6a99b")
	box(castle,Vector3(-0.83,0.54,0),Vector3(0.06,1.10,1.10),"333e40")
	for z in [-1.6,1.6]:
		pillar(castle,Vector3(-0.4,1.2,z),0.62,0.61,2.4,"919f99")
		pillar(castle,Vector3(-0.4,2.5,z),0.81,0.0,1.1,"507d85")
		pillar(castle,Vector3(-0.4,2.96,z),0.045,0.045,0.75,"ccb686")
		box(castle,Vector3(-0.13,3.2,z),Vector3(0.51,0.26,0.04),"d7bb6e")
	for z in [-1.0,0.0,1.0]:
		box(castle,Vector3(0,1.85,z),Vector3(0.62,0.35,0.32),"c5c6b0")
	for z in [-4.6,4.6]:
		var portal = node(parent,Vector3(-12.35,0,z))
		for y in [0.5,1.3]:
			for side in [-1,1]:
				box(portal,Vector3(0,y,side*0.72),Vector3(0.60,0.79,0.46),"8a9386")
		box(portal,Vector3(0,1.95,0),Vector3(0.65,0.55,1.93),"a1a794")
		ball(portal,Vector3(0,1.0,0),Vector3(0.18,1.62,1.06),"c181f2",0.6)
	# Magical ruined obelisks overlooking the island.
	for p in [Vector3(-3.8,0,-7.3),Vector3(4.0,0,7.2)]:
		pillar(parent,p+Vector3.UP*0.34,0.58,0.44,0.67,"8e9584")
		crystal(parent,p+Vector3.UP*1.12,0.29,1.0,"7acbce")

func enemy(parent: Node3D,kind: int) -> Node3D:
	var root = node(parent,Vector3.ZERO)
	var body = node(root,Vector3.ZERO)
	body.name = "Body"
	var c: String = Rules.FOES[kind].color
	var dark = "404b46"
	if kind==3:
		ball(body,Vector3(0,0.9,0),Vector3(0.52,0.72,0.52),c,0.9)
		for i in range(3):
			var tail = ball(body,Vector3(0,0.73-i*0.14,-0.25-i*0.17),Vector3.ONE*(0.30-i*0.07),c,0.5)
		return root
	if kind==7 or kind==8:
		var big = kind==8
		ball(body,Vector3(0,0.63,0),Vector3(0.85,0.75,1.50),c)
		for i in range(4):
			ball(body,Vector3(0,0.51,-0.65-i*0.25),Vector3.ONE*(0.43-i*0.07),c)
		for side in [-1,1]:
			var wing = node(body,Vector3(side*0.25,0.75,0))
			wing.name = "WingL" if side<0 else "WingR"
			ball(wing,Vector3(side*0.52,0,-0.15),Vector3(1.18,0.11,0.71),c)
			link(wing,Vector3.ZERO,Vector3(side*1.12,0,-0.30),0.05,"d2b58a")
		for i in range(3 if big else 1):
			var x = (i-1)*0.49 if big else 0.0
			link(body,Vector3(x*0.3,0.72,0.37),Vector3(x,1.22,0.82),0.17,c)
			ball(body,Vector3(x,1.27,0.96),Vector3(0.37,0.33,0.52),c)
			for side in [-1,1]:
				ball(body,Vector3(x+side*0.11,1.32,1.14),Vector3.ONE*0.07,"ffd57b",1.3)
		root.scale = Vector3.ONE*(1.9 if big else 0.75)
		if not big: body.position.y = 0.45
		return root
	if kind==1 or kind==5:
		ball(body,Vector3(0,0.37,0),Vector3(0.50,0.49,0.95),c)
		ball(body,Vector3(0,0.43,0.47),Vector3(0.39,0.33,0.47),c)
		for side in [-1,1]:
			for i in range(3 if kind==5 else 2):
				var z = -0.3+i*0.3
				link(body,Vector3(side*0.17,0.38,z),Vector3(side*0.30,0.03,z+0.07),0.065,dark)
			pillar(body,Vector3(side*0.13,0.65,0.43),0.09,0,0.23,dark,5)
		return root
	var h = 0.9 if kind!=9 else 1.35
	ball(body,Vector3(0,h*0.55,0),Vector3(0.46,0.64,0.38),c)
	ball(body,Vector3(0,h*0.97,0.04),Vector3(0.37,0.36,0.34),c)
	for side in [-1,1]:
		ball(body,Vector3(side*0.10,h*1.0,0.17),Vector3.ONE*0.065,"ffe388",1.0)
		link(body,Vector3(side*0.12,h*0.35,0),Vector3(side*0.17,0.08,0.07),0.09,dark)
		link(body,Vector3(side*0.20,h*0.74,0),Vector3(side*0.31,h*0.36,0.10),0.095,c)
		pillar(body,Vector3(side*0.13,h*1.14,0),0.08,0.0,0.25,"a8a38c",5)
	if kind==2 or kind==6 or kind==9:
		box(body,Vector3(0,h*0.64,0.18),Vector3(0.50,0.38,0.13),"687b83")
		for side in [-1,1]:
			ball(body,Vector3(side*0.29,h*0.80,0),Vector3(0.32,0.28,0.35),"8c9898")
	if kind==6: box(body,Vector3(-0.30,h*0.52,0.25),Vector3(0.40,0.54,0.13),"b4a779")
	if kind==4:
		link(body,Vector3(0.31,0.17,0.13),Vector3(0.31,1.23,0.13),0.045,"b7a58d")
		crystal(body,Vector3(0.31,1.32,0.13),0.15,0.32,c)
	if kind==9:
		crystal(body,Vector3(0,h*0.65,0.29),0.24,0.55,c)
		for side in [-1,1]:
			pillar(body,Vector3(side*0.29,h*1.06,0),0.12,0.0,0.46,c,5,0.6)
	root.scale = Vector3.ONE*(2.2 if kind==9 else (1.2 if kind==2 else 0.83))
	return root

func hero(parent: Node3D) -> Node3D:
	var n = node(parent,Vector3.ZERO)
	pillar(n,Vector3(0,0.04,0),0.53,0.53,0.06,"cfb775",12,0.4)
	pillar(n,Vector3(0,0.52,0),0.36,0.20,0.80,"4b6991",8)
	ball(n,Vector3(0,1.02,0),Vector3.ONE*0.33,"d9b795")
	pillar(n,Vector3(0,1.29,0),0.37,0.015,0.52,"4b6991",8)
	link(n,Vector3(0.42,0.14,0),Vector3(0.42,1.48,0),0.06,"d7ba82")
	crystal(n,Vector3(0.42,1.53,0),0.15,0.32,"8de6ed")
	return n
