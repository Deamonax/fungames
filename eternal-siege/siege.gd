extends Node3D
const Rules = preload("res://rules.gd")
const Art = preload("res://art.gd")
const HUD = preload("res://hud.gd")
const ROUTES = [
	[Vector2(-12.4,-4.6),Vector2(-7.3,-4.6),Vector2(-7.3,-1.6),Vector2(-2.2,-1.6),Vector2(-2.2,-4.6),Vector2(4.0,-4.6),Vector2(4.0,0),Vector2(11.2,0)],
	[Vector2(-12.4,4.6),Vector2(-8.1,4.6),Vector2(-8.1,1.8),Vector2(-3.8,1.8),Vector2(-3.8,5.1),Vector2(1.7,5.1),Vector2(1.7,0),Vector2(11.2,0)]
]
const PADS = [
	Vector2(-10.2,-2.8),Vector2(-5.3,-3.5),Vector2(-4.4,0),Vector2(-0.2,-2.5),Vector2(1.1,-6.2),Vector2(6.0,-2.4),Vector2(8.7,-1.8),
	Vector2(-10.6,2.7),Vector2(-6.3,3.8),Vector2(-1.7,3.4),Vector2(-0.6,6.6),Vector2(3.7,3.0),Vector2(6.5,2.0),Vector2(9.4,2.0)
]
var art = Art.new()
var hud
var camera: Camera3D
var dynamic: Node3D
var hero: Node3D
var hero_goal = Vector2(6.4,2.8)
var hero_cd = 0.0
var hero_move = false
var spell_mode = 0
var meteor_cd = 0.0
var frost_cd = 0.0
var selected = -1
var range_ring: MeshInstance3D
var towers: Dictionary = {}
var enemies: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var relics: Array[int] = []
var offers: Array[int] = []
var queue: Array = []
var gold = 280
var lives = 20
var wave = 0
var kills = 0
var mode = 1
var speed = 1.0
var spawn_cd = 0.0
var state = "menu"
var paused = false
var auto_wave = false
var next_wave_cd = 0.0
var clock = 0.0
var reactions = 0
var best = 0
var rng = RandomNumberGenerator.new()
var test_mode = false
var preview = false
var preview_dir = ""
var captured = false
var notice_timer = 0.0

func _ready() -> void:
	rng.randomize()
	test_mode = "--test-siege" in OS.get_cmdline_user_args()
	preview = "--capture-preview" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--preview-dir="): preview_dir = arg.trim_prefix("--preview-dir=")
	_make_world()
	if FileAccess.file_exists("user://siege.save"):
		var f = FileAccess.open("user://siege.save",FileAccess.READ)
		if f: best = f.get_32()
	hud = HUD.new()
	add_child(hud)
	hud.action.connect(_action)
	hud.show_menu(best)
	if test_mode:
		_run_test.call_deferred()
	elif preview:
		start_game(1)
		gold = 3000
		for i in range(6):
			selected = i
			_build(i)
		selected = 3
		_upgrade(-1)
		_upgrade(0)
		wave = 9
		_start_wave()
		queue.clear()
		for i in range(16):
			_spawn(i%8,i%2,3.0+float(i%8)*2.1)
		_spawn(8,0,8.0)
		_spawn(9,1,5.0)
		_select(3)
		_note("HYDRA SIEGE / ELEMENTAL DEFENSE")

func _make_world() -> void:
	var we = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("294c58")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("d0e4dd")
	env.ambient_light_energy = 0.64
	we.environment = env
	add_child(we)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48,-35,0)
	sun.light_color = Color("fff0d4")
	sun.light_energy = 0.9
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 42
	add_child(sun)
	var terrain = Node3D.new()
	add_child(terrain)
	art.world(terrain,ROUTES,PADS)
	camera = Camera3D.new()
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 19.8
	camera.position = Vector3(0,27,22)
	camera.look_at(Vector3(0,0,0))
	camera.current = true
	dynamic = Node3D.new()
	add_child(dynamic)
	range_ring = MeshInstance3D.new()
	var ring = TorusMesh.new()
	ring.inner_radius = 0.985
	ring.outer_radius = 1.0
	ring.rings = 48
	ring.ring_segments = 5
	range_ring.mesh = ring
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color("f5d894")
	range_ring.material_override = m
	add_child(range_ring)
	range_ring.hide()

func start_game(difficulty: int) -> void:
	for child in dynamic.get_children():
		dynamic.remove_child(child)
		child.queue_free()
	towers.clear()
	enemies.clear()
	effects.clear()
	queue.clear()
	relics.clear()
	offers.clear()
	gold = 280
	lives = 20
	wave = 0
	kills = 0
	reactions = 0
	mode = difficulty
	speed = 1.0
	paused = false
	auto_wave = false
	next_wave_cd = 0
	clock = 0
	meteor_cd = 0
	frost_cd = 0
	hero_cd = 0
	spell_mode = 0
	hero_move = false
	selected = -1
	hero_goal = Vector2(6.4,2.8)
	hero = art.hero(dynamic)
	hero.position = _v(hero_goal)
	state = "ready"
	range_ring.hide()
	hud.show_game()
	_note("Tap a stone pad to build. Start wave when ready.")
	_refresh()

func _v(p: Vector2,y: float = 0.0) -> Vector3:
	return Vector3(p.x,y,p.y)

func _p(n: Node3D) -> Vector2:
	return Vector2(n.position.x,n.position.z)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		if state!="ready" and state!="wave": return
		if paused: return
		var origin = camera.project_ray_origin(event.position)
		var direction = camera.project_ray_normal(event.position)
		var hit = Plane(Vector3.UP,0).intersects_ray(origin,direction)
		if hit==null: return
		var p = Vector2(hit.x,hit.z)
		if spell_mode>0:
			_cast(p)
			return
		if hero_move:
			hero_goal = Vector2(clampf(p.x,-11.5,10.5),clampf(p.y,-6.8,6.8))
			hero_move = false
			_note("Hero moving")
			_refresh()
			return
		var nearest = -1
		var distance = 1.2
		for i in range(PADS.size()):
			var pad_screen = camera.unproject_position(_v(PADS[i],0.2))
			var tower_screen = camera.unproject_position(_v(PADS[i],1.6))
			var screen_distance = minf(event.position.distance_to(pad_screen),event.position.distance_to(tower_screen) if towers.has(i) else INF)
			var ground_distance = p.distance_to(PADS[i])
			if ground_distance<distance or (screen_distance<33 and nearest<0):
				nearest = i
				distance = ground_distance
		_select(nearest)

func _select(i: int) -> void:
	selected = i
	range_ring.hide()
	if towers.has(i):
		range_ring.position = _v(PADS[i],0.1)
		var r = _range(towers[i])
		range_ring.scale = Vector3(r,0.12,r)
		range_ring.show()
	_refresh()

func _action(command: String,value: int) -> void:
	match command:
		"start": start_game(value)
		"wave": _start_wave()
		"build": _build(value)
		"upgrade": _upgrade(value)
		"sell": _sell()
		"target": 
			if towers.has(selected):
				towers[selected].target = (towers[selected].target+1)%3
		"speed": speed = 2.0 if speed==1.0 else 1.0
		"pause": paused = not paused
		"hero":
			spell_mode = 0
			hero_move = not hero_move
			if hero_move: _note("Tap battlefield to move the Storm Mage")
		"meteor":
			if meteor_cd<=0:
				hero_move = false
				spell_mode = 0 if spell_mode==1 else 1
				if spell_mode==1: _note("Tap battlefield to summon a meteor")
		"frost":
			if frost_cd<=0:
				hero_move = false
				spell_mode = 0 if spell_mode==2 else 2
				if spell_mode==2: _note("Tap battlefield to freeze enemies")
		"relic": _choose_relic(value)
		"close": _select(-1)
		"auto": auto_wave = not auto_wave
		"menu":
			state = "menu"
			hud.show_menu(best)
	_refresh()

func _build(kind: int) -> void:
	if state!="ready" and state!="wave": return
	if selected<0 or selected>=PADS.size() or towers.has(selected): return
	if kind<0 or kind>=Rules.TOWERS.size(): return
	var cost = int(Rules.TOWERS[kind].cost)
	if gold<cost: return
	gold -= cost
	towers[selected] = {"node":art.tower(dynamic,PADS[selected],kind,1,-1),"kind":kind,"level":1,"spec":-1,"cd":0.0,"target":0,"spent":cost}
	_ring_effect(PADS[selected],0.8,"e9d39b")
	_select(selected)

func _upgrade(spec: int) -> void:
	if state!="ready" and state!="wave": return
	if not towers.has(selected): return
	var t = towers[selected]
	if t.level>=3: return
	if t.level==2 and (spec<0 or spec>1): return
	var cost = Rules.upgrade_cost(t.kind,t.level)
	if gold<cost: return
	gold -= cost
	t.spent += cost
	t.level += 1
	t.spec = spec if t.level==3 else -1
	t.node.queue_free()
	t.node = art.tower(dynamic,PADS[selected],t.kind,t.level,t.spec)
	_ring_effect(PADS[selected],1.0,Rules.TOWERS[t.kind].color)
	_select(selected)

func _sell() -> void:
	if state!="ready" and state!="wave": return
	if not towers.has(selected): return
	var t = towers[selected]
	gold += floori(t.spent*0.68)
	t.node.queue_free()
	towers.erase(selected)
	_select(selected)

func _range(t: Dictionary) -> float:
	var r = float(Rules.TOWERS[t.kind].range)+0.23*(t.level-1)
	if t.kind==0 and t.spec==0: r += 1.0
	return r*(1.12 if relics.has(6) else 1.0)

func _start_wave() -> void:
	if state!="ready" or paused or wave>=20: return
	wave += 1
	queue = Rules.wave(wave)
	spawn_cd = 0.15
	state = "wave"
	_note("WAVE %02d / %s" % [wave,Rules.WAVE_NAMES[wave-1]])
	_refresh()

func _spawn(kind: int,route: int,progress: float = 0.0) -> void:
	var n = art.enemy(dynamic,kind)
	var hp = Rules.health(kind,wave,mode)
	var e = {"node":n,"kind":kind,"route":route,"segment":0,"offset":0.0,"distance":0.0,"hp":hp,"max_hp":hp,"slow":0.0,"burn":0.0,"poison":0,"poison_time":0.0,"shock":0.0,"corrosion":0.0,"phase":false,"heal_cd":0.9}
	enemies.append(e)
	_advance(e,progress)

func _advance(e: Dictionary,amount: float) -> void:
	var path = ROUTES[e.route]
	e.distance += amount
	while e.segment<path.size()-1:
		var a: Vector2 = path[e.segment]
		var b: Vector2 = path[e.segment+1]
		var len = a.distance_to(b)
		var remain = len-e.offset
		if amount<remain:
			e.offset += amount
			var p = a.lerp(b,e.offset/len)
			e.node.position = _v(p)
			e.node.rotation.y = atan2(b.x-a.x,b.y-a.y)
			return
		amount -= remain
		e.segment += 1
		e.offset = 0.0
	if enemies.has(e):
		lives = maxi(0,lives-int(Rules.FOES[e.kind].leak))
		_remove_enemy(e,false)

func _physics_process(delta: float) -> void:
	if state!="ready" and state!="wave": return
	if paused: return
	var dt = minf(delta,0.05)*speed
	clock += dt
	notice_timer = maxf(0,notice_timer-delta)
	if notice_timer<=0: hud.notice("")
	var recover = 1.3 if relics.has(4) else 1.0
	meteor_cd = maxf(0,meteor_cd-dt*recover)
	frost_cd = maxf(0,frost_cd-dt*recover)
	hero.position = hero.position.move_toward(_v(hero_goal),dt*4.8)
	_update_effects(dt)
	if state=="ready":
		if auto_wave:
			next_wave_cd -= dt
			if next_wave_cd<=0: _start_wave()
	else:
		spawn_cd -= dt
		if spawn_cd<=0 and not queue.is_empty():
			var item = queue.pop_front()
			_spawn(item.kind,item.route)
			spawn_cd = maxf(0.30,0.86-wave*0.020)
		_update_enemies(dt)
		_update_towers(dt)
		_hero_attack(dt)
		if lives<=0: _finish(false)
		elif enemies.is_empty() and queue.is_empty(): _wave_done()
	if is_instance_valid(hud):
		hud.update_values(gold,lives,wave,kills,reactions,meteor_cd,frost_cd,state,speed,paused,auto_wave)
	if preview and clock>=0.6 and not captured:
		captured = true
		_capture()

func _update_enemies(dt: float) -> void:
	for e in enemies.duplicate():
		if not enemies.has(e): continue
		var k = int(e.kind)
		e.slow = maxf(0,e.slow-dt)
		e.shock = maxf(0,e.shock-dt)
		e.corrosion = maxf(0,e.corrosion-dt)
		if e.burn>0:
			e.burn -= dt
			_damage(e,dt*(10.0+wave*0.8),true)
		if not enemies.has(e): continue
		if e.poison_time>0:
			e.poison_time -= dt
			_damage(e,dt*e.poison*(4.8+wave*0.28),true)
		else: e.poison = 0
		if not enemies.has(e): continue
		var slow = (0.36 if relics.has(1) else 0.52) if e.slow>0 else 1.0
		if k==4:
			e.heal_cd -= dt
			if e.heal_cd<=0:
				e.heal_cd = 1.2
				for other in enemies:
					if other!=e and _p(other.node).distance_to(_p(e.node))<2.1:
						other.hp = minf(other.max_hp,other.hp+other.max_hp*0.055)
		if k>=8 and not e.phase and e.hp<e.max_hp*0.55:
			e.phase = true
			_note("BOSS ENRAGED / reinforcements!")
			for i in range(4): _spawn(5 if k==8 else 6,e.route,maxf(0,e.distance-i*0.6))
		if k==8 and e.phase and e.burn<=0: e.hp = minf(e.max_hp,e.hp+dt*e.max_hp*0.008)
		_advance(e,float(Rules.FOES[k].speed)*slow*dt*(1.18 if e.phase else 1.0))
		if not enemies.has(e): continue
		var body = e.node.get_node("Body")
		body.position.y = (0.35 if k==7 else 0.0)+absf(sin(clock*7.0+e.distance))*0.075
		if body.has_node("WingL"):
			body.get_node("WingL").rotation.z = sin(clock*8.0)*0.45
			body.get_node("WingR").rotation.z = -sin(clock*8.0)*0.45

func _target(pos: Vector2,r: float,priority: int,kind: int) -> Dictionary:
	var chosen: Dictionary = {}
	var best_value = -INF
	for e in enemies:
		var d = pos.distance_to(_p(e.node))
		if d>r: continue
		if kind==1 and (e.kind==3 or e.kind==7): continue
		var value = e.distance if priority==0 else (e.hp if priority==1 else -d)
		if value>best_value:
			best_value = value
			chosen = e
	return chosen

func _update_towers(dt: float) -> void:
	for i in towers.keys():
		var t = towers[i]
		t.cd -= dt
		if t.cd>0: continue
		var kind = int(t.kind)
		var def = Rules.TOWERS[kind]
		var target = _target(PADS[i],_range(t),t.target,kind)
		if target.is_empty(): continue
		var damage = float(def.damage)*[1.0,1.55,2.25][t.level-1]
		var rate = float(def.rate)/(1.0+0.12*(t.level-1))
		t.cd = rate
		_attack(t,target,damage)

func _attack(t: Dictionary,e: Dictionary,damage: float) -> void:
	if not enemies.has(e): return
	var k = int(t.kind)
	var p = _p(e.node)
	var src = t.node.position+Vector3.UP*(1.65+t.level*0.27)
	var end = _v(p,0.72)
	var color: String = Rules.TOWERS[k].color
	var head = t.node.get_node("Head")
	head.rotation.y = atan2(src.x-end.x,src.z-end.z)
	_beam(src,end,color)
	if k==0:
		_damage(e,damage*(1.3 if t.spec==0 else 1.0),t.spec==0)
		if t.spec==1:
			var extra = _target(p,2.3,2,-1)
			if not extra.is_empty() and extra!=e:
				_beam(src,_v(_p(extra.node),0.72),color)
				_damage(extra,damage*0.75)
	elif k==1:
		var radius = (2.1 if t.spec==1 else 1.45)*(1.35 if relics.has(7) else 1.0)
		_ring_effect(p,radius,color)
		for other in enemies.duplicate():
			if p.distance_to(_p(other.node))<=radius:
				var power = damage*(1.0 if other==e else 0.65)
				if other.slow>0:
					power *= 1.85 if relics.has(1) else 1.45
					_react("SHATTER",_p(other.node),"a8e8ff")
				_damage(other,power,t.spec==0)
	elif k==2:
		e.slow = 3.2 if t.spec==0 else 1.8
		_damage(e,damage*(1.65 if t.spec==1 else 1.0),true)
	elif k==3:
		var hit: Array = [e]
		var count = 2+(2 if t.spec==0 else 0)+(2 if relics.has(0) else 0)
		var previous = p
		for j in range(count):
			var next: Dictionary = {}
			var distance = 2.5
			for other in enemies:
				if hit.has(other): continue
				var d = previous.distance_to(_p(other.node))
				if d<distance:
					distance = d
					next = other
			if next.is_empty(): break
			hit.append(next)
			_beam(_v(previous,0.8),_v(_p(next.node),0.8),color)
			previous = _p(next.node)
		for other in hit:
			if not enemies.has(other): continue
			var power = damage*(1.0 if other==e else 0.65)
			if other.slow>0:
				power *= 1.8 if t.spec==1 else 1.35
				_react("FROST STORM",_p(other.node),color)
			other.shock = 2.5 if relics.has(0) else 1.3
			_damage(other,power,true)
	elif k==4:
		e.burn = 3.5
		if e.poison>0:
			_react("TOXIC IGNITION",p,"fbc85f")
			e.poison = 0
			_ring_effect(p,1.8,"fbb75d")
			for other in enemies.duplicate():
				if _p(other.node).distance_to(p)<1.8:
					_damage(other,damage*(1.5 if relics.has(2) else 1.0),true)
		if enemies.has(e): _damage(e,damage*(1.55 if t.spec==1 else 1.0),true)
		if t.spec==0:
			for other in enemies:
				if _p(other.node).distance_to(p)<1.45: other.burn = 3.0
	elif k==5:
		e.poison = mini(8 if t.spec==0 else 5,e.poison+1)
		e.poison_time = 5.0
		if t.spec==1: e.corrosion = 4.0
		_damage(e,damage,true)

func _damage(e: Dictionary,amount: float,magic: bool = false) -> void:
	if not enemies.has(e): return
	var armor = float(Rules.FOES[e.kind].armor)
	if e.corrosion>0: armor *= 0.25
	if e.kind!=6:
		for guard in enemies:
			if guard.kind==6 and _p(guard.node).distance_to(_p(e.node))<2.0:
				armor += 0.13
				break
	e.hp -= amount*(1.0 if magic else 1.0-minf(0.78,armor))
	if e.hp<=0: _remove_enemy(e,true)

func _remove_enemy(e: Dictionary,dead: bool) -> void:
	if not enemies.has(e): return
	var p = _p(e.node)
	if dead:
		kills += 1
		gold += roundi(float(Rules.FOES[e.kind].gold)*(1.15 if relics.has(3) else 1.0))
		_ring_effect(p,0.45 if e.kind<8 else 2.1,Rules.FOES[e.kind].color)
	enemies.erase(e)
	e.node.queue_free()

func _hero_attack(dt: float) -> void:
	hero_cd -= dt
	if hero_cd>0: return
	var e = _target(_p(hero),3.7,0,-1)
	if e.is_empty(): return
	hero_cd = 0.85
	_beam(hero.position+Vector3.UP*1.35,_v(_p(e.node),0.8),"8de6ed")
	_damage(e,20.0+wave*1.2,true)

func _cast(p: Vector2) -> void:
	var ability = spell_mode
	spell_mode = 0
	if ability==1 and meteor_cd<=0:
		meteor_cd = 24.0
		_ring_effect(p,2.8,"ff9964")
		_beam(_v(p,8.0),_v(p,0.4),"ffd38c")
		for e in enemies.duplicate():
			if _p(e.node).distance_to(p)<=2.8: _damage(e,110.0+wave*9.0,true)
	elif ability==2 and frost_cd<=0:
		frost_cd = 18.0
		_ring_effect(p,3.5,"8edcff")
		for e in enemies:
			if _p(e.node).distance_to(p)<=3.5: e.slow = 5.0
	_refresh()

func _react(label: String,p: Vector2,color: String) -> void:
	reactions += 1
	if reactions%4==1:
		_note(label+"!")
		_ring_effect(p,0.8,color)

func _wave_done() -> void:
	gold += 42+wave*5
	if wave>=20:
		_finish(true)
		return
	if wave%4==0:
		state = "relic"
		var pool: Array[int] = []
		for i in range(Rules.RELICS.size()):
			if not relics.has(i) or i==5: pool.append(i)
		pool.shuffle()
		offers.clear()
		for i in range(mini(3,pool.size())): offers.append(pool[i])
		hud.show_relics(offers)
	else:
		state = "ready"
		next_wave_cd = 3.0
		_note("Wave cleared. Prepare your defenses.")
	_refresh()

func _choose_relic(i: int) -> void:
	if state!="relic" or i<0 or i>=offers.size(): return
	var id = offers[i]
	if id==5:
		lives = mini(20,lives+5)
		gold += 60
	else: relics.append(id)
	offers.clear()
	state = "ready"
	next_wave_cd = 3.0
	hud.show_game()
	_refresh()

func _finish(won: bool) -> void:
	state = "ended"
	best = maxi(best,wave if won else wave-1)
	var f = FileAccess.open("user://siege.save",FileAccess.WRITE)
	if f: f.store_32(best)
	hud.show_end(won,wave,kills,reactions,best)

func _beam(a: Vector3,b: Vector3,color: String) -> void:
	if effects.size()>120: return
	var length = a.distance_to(b)
	if length<0.03: return
	var n = art.box(dynamic,(a+b)*0.5,Vector3(0.055,0.055,length),color)
	n.material_override = art.material(color,1.2)
	n.look_at(b)
	effects.append({"node":n,"life":0.13,"duration":0.13,"ring":false})

func _ring_effect(p: Vector2,r: float,color: String) -> void:
	if effects.size()>120: return
	var n = art.pillar(dynamic,_v(p,0.10),1.0,1.0,0.025,color,18,0.7)
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(color,0.28)
	n.material_override = mat
	n.scale = Vector3(r*0.25,1,r*0.25)
	effects.append({"node":n,"life":0.36,"duration":0.36,"ring":true,"radius":r})

func _update_effects(dt: float) -> void:
	for i in range(effects.size()-1,-1,-1):
		var e = effects[i]
		e.life -= dt
		if e.life<=0:
			e.node.queue_free()
			effects.remove_at(i)
		elif e.ring:
			var f = 1.0-e.life/e.duration
			var r = e.radius*(0.25+f*0.75)
			e.node.scale = Vector3(r,1,r)
			var m = e.node.material_override
			var c = m.albedo_color
			c.a = (1.0-f)*0.38
			m.albedo_color = c

func _note(s: String) -> void:
	notice_timer = 3.0
	hud.notice(s)

func _refresh() -> void:
	if not is_instance_valid(hud): return
	hud.update_values(gold,lives,wave,kills,reactions,meteor_cd,frost_cd,state,speed,paused,auto_wave)
	hud.show_selection(selected,towers.get(selected,{}),gold,state)
	hud.set_modes(hero_move,spell_mode)

func _capture() -> void:
	paused = true
	await RenderingServer.frame_post_draw
	var image = get_viewport().get_texture().get_image()
	if preview_dir.is_empty(): preview_dir = ProjectSettings.globalize_path("user://")
	DirAccess.make_dir_recursive_absolute(preview_dir)
	var result = image.save_png(preview_dir.path_join("eternal-siege.png"))
	get_tree().quit(0 if result==OK else 1)

func _run_test() -> void:
	set_physics_process(false)
	var errors: Array[String] = []
	start_game(1)
	_select(0)
	_build(0)
	if not towers.has(0) or gold!=205: errors.append("build")
	gold = 5000
	_upgrade(-1)
	_upgrade(1)
	if towers[0].level!=3 or towers[0].spec!=1: errors.append("specialize")
	_sell()
	if towers.has(0): errors.append("sell")
	for i in range(6):
		_select(i)
		_build(i)
	_start_wave()
	if state!="wave" or queue.is_empty(): errors.append("wave")
	for i in range(10): _spawn(i,i%2,5.0)
	var e = enemies[0]
	e.slow = 2.0
	var old = reactions
	_attack(towers[3],e,25.0)
	if reactions<=old: errors.append("frost storm")
	var target = enemies[0]
	target.poison = 3
	old = reactions
	_attack(towers[4],target,25.0)
	if reactions<=old: errors.append("toxic ignition")
	spell_mode = 2
	_cast(_p(enemies[0].node))
	if frost_cd<=0: errors.append("spell")
	for foe in enemies.duplicate(): _remove_enemy(foe,true)
	queue.clear()
	wave = 4
	_wave_done()
	if state!="relic" or offers.size()!=3: errors.append("relic choices")
	_choose_relic(0)
	if state!="ready": errors.append("relic resume")
	wave = 20
	_wave_done()
	if state!="ended": errors.append("victory")
	if errors.is_empty():
		print("SIEGE_TEST_OK")
		get_tree().quit(0)
	else:
		push_error(str(errors))
		get_tree().quit(1)
