extends Node3D

const Art = preload("res://invasion_art.gd")
const Rules = preload("res://invasion_rules.gd")
const HUD = preload("res://hud.gd")
const WEAPONS = Rules.WEAPONS
const MAX_SQUAD = 48

var art = Art.new()
var hud
var squad: Array[Node3D] = []
var enemies: Array[Dictionary] = []
var crates: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var moving_marks: Array[Node3D] = []
var battlefield: Node3D
var dynamic: Node3D
var camera: Camera3D
var rng = RandomNumberGenerator.new()
var status = "menu"
var elapsed = 0.0
var fire_clock = 0.0
var enemy_clock = 0.0
var crate_clock = 0.0
var lane_x = 0.0
var target_x = 0.0
var weapon_tier = 0
var damage_boost = 1.0
var kills = 0
var score = 0
var best = 0
var boss_spawned = false
var drag = false
var smoke_test = false
var audio: Dictionary = {}
var notice_clock = 0.0
var shake = 0.0
var capture_preview = false
var captured = false
var preview_dir = ""
var step_counter = 0
var aim_guide: MeshInstance3D
var preview_stage = 0
var hazards: Array[Dictionary] = []
var next_boss = 70.0
var next_choice = 22.0
var difficulty = 1
var armor_level = 0
var damage_level = 0
var cadence_level = 0
var pending_choices: Array[int] = []
var boss_count = 0
var combat_test = false
var arsenal_test = false

func _ready() -> void:
	rng.randomize()
	smoke_test = "--smoke-test" in OS.get_cmdline_user_args()
	combat_test = "--combat-test" in OS.get_cmdline_user_args()
	arsenal_test = "--arsenal-test" in OS.get_cmdline_user_args()
	capture_preview = "--capture-preview" in OS.get_cmdline_user_args()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--preview-dir="):
			preview_dir = arg.trim_prefix("--preview-dir=")
	_setup_world()
	_setup_audio()
	_load_best()
	hud = HUD.new()
	add_child(hud)
	hud.start_requested.connect(start_game)
	hud.pause_requested.connect(toggle_pause)
	hud.difficulty_requested.connect(_set_difficulty)
	hud.upgrade_requested.connect(_choose_upgrade)
	hud.show_menu(best)
	if smoke_test or capture_preview or combat_test or arsenal_test:
		start_game()
	if arsenal_test:
		_run_arsenal_test.call_deferred()
		return
	if combat_test:
		_run_combat_test()
		return
	if capture_preview:
		rng.seed = 707
		_add_soldiers(9)
		weapon_tier = 5
		for soldier in squad:
			art.equip(soldier.get_node("Body/Weapon"),weapon_tier)
		_spawn_crates()
		for crate in crates:
			crate.node.position.z = -9.0
		for i in range(10):
			_spawn_enemy(-5.0+float(i%5)*2.5,-13.0-float(i/5)*3.5,[0,1,3,4,5,6,7,0,3,4][i])
		_spawn_enemy(0.0,-20.0,8)
		_add_hazard(-3.8,4.0,1.8,2.0,0.28)
		boss_spawned = true
		enemy_clock = 4.0
		crate_clock = 4.0
		_notice("COASTAL HIGHWAY  /  SECTOR 07")

func _setup_world() -> void:
	var world_env = WorldEnvironment.new()
	var environment = Environment.new()
	var sky = Sky.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("192f48")
	sky_mat.sky_horizon_color = Color("9b7761")
	sky_mat.ground_bottom_color = Color("17282e")
	sky_mat.ground_horizon_color = Color("594e44")
	sky.sky_material = sky_mat
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("8da5b5")
	environment.ambient_light_energy = 0.28
	environment.fog_enabled = true
	environment.fog_light_color = Color("626e77")
	environment.fog_density = 0.0035
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.18
	environment.adjustment_saturation = 0.96
	world_env.environment = environment
	add_child(world_env)
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-28,-52,0)
	sun.light_color = Color("ffe0b6")
	sun.light_energy = 0.72
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 55.0
	add_child(sun)
	var fill = DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-25,130,0)
	fill.light_color = Color("8ac4ed")
	fill.light_energy = 0.12
	add_child(fill)
	battlefield = Node3D.new()
	add_child(battlefield)
	art.world(battlefield)
	for i in range(12):
		for x in [-2.45,2.45]:
			var mark = art.box(battlefield,Vector3(x,0.025,20-i*6),Vector3(0.10,0.025,2.5),"d8bd83")
			moving_marks.append(mark)
	camera = Camera3D.new()
	add_child(camera)
	camera.position = Vector3(0,13.5,17.8)
	camera.look_at(Vector3(0,0,-6.8))
	camera.fov = 47.0
	camera.current = true
	dynamic = Node3D.new()
	add_child(dynamic)
	aim_guide = MeshInstance3D.new()
	var guide_mesh = QuadMesh.new()
	guide_mesh.size = Vector2(2.6,13.0)
	aim_guide.mesh = guide_mesh
	var guide_mat = ShaderMaterial.new()
	guide_mat.shader = preload("res://aim_guide.gdshader")
	aim_guide.material_override = guide_mat
	add_child(aim_guide)
	aim_guide.rotation.x = -PI/2
	aim_guide.position = Vector3(0,0.038,-3.3)
	aim_guide.hide()

func start_game() -> void:
	for child in dynamic.get_children():
		dynamic.remove_child(child)
		child.queue_free()
	squad.clear()
	enemies.clear()
	crates.clear()
	effects.clear()
	hazards.clear()
	pending_choices.clear()
	next_boss = 70.0
	next_choice = 22.0
	boss_count = 0
	armor_level = 0
	damage_level = 0
	cadence_level = 0
	elapsed = 0.0
	fire_clock = 0.1
	enemy_clock = 2.0
	crate_clock = 0.8
	lane_x = 0.0
	target_x = 0.0
	weapon_tier = 0
	damage_boost = 1.0
	kills = 0
	score = 0
	boss_spawned = false
	notice_clock = 0.0
	shake = 0.0
	status = "playing"
	aim_guide.show()
	_add_soldiers(1)
	hud.show_game()
	_notice("MOVE TO AIM  •  SHOOT SUPPLY CRATES")
	_update_hud()

func toggle_pause() -> void:
	if status == "playing":
		status = "paused"
		hud.show_pause(true)
	elif status == "paused":
		status = "playing"
		hud.show_pause(false)

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		toggle_pause()
	if status != "playing":
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		drag = event.pressed
		if drag:
			_set_pointer(event.position.x)
	elif event is InputEventMouseMotion and drag:
		_set_pointer(event.position.x)
	elif event is InputEventScreenTouch:
		if event.pressed:
			_set_pointer(event.position.x)
	elif event is InputEventScreenDrag:
		_set_pointer(event.position.x)

func _set_pointer(x: float) -> void:
	target_x = clampf((x/get_viewport().get_visible_rect().size.x*2.0-1.0)*6.5,-5.6,5.6)

func _physics_process(delta: float) -> void:
	if status != "playing":
		return
	elapsed += delta
	var move = Input.get_axis("ui_left","ui_right")
	if Input.is_physical_key_pressed(KEY_A):
		move = -1.0
	if Input.is_physical_key_pressed(KEY_D):
		move = 1.0
	if absf(move) > 0.01:
		target_x = clampf(target_x+move*9.5*delta,-5.6,5.6)
	if smoke_test:
		target_x = sin(elapsed*0.8)*4.0
	lane_x = move_toward(lane_x,target_x,delta*11.0)
	aim_guide.position.x = lane_x
	for mark in moving_marks:
		mark.position.z += delta*4.4
		if mark.position.z > 22:
			mark.position.z -= 72
	_formation(delta)
	enemy_clock -= delta
	if enemy_clock <= 0.0:
		_spawn_wave()
		enemy_clock = maxf(0.52,2.6-elapsed*0.014-float(difficulty)*0.20)
	crate_clock -= delta
	if crate_clock <= 0.0:
		_spawn_crates()
		crate_clock = 10.0
	if elapsed >= next_boss:
		var boss_kind = 8 if boss_count%2==0 else 2
		boss_count += 1
		next_boss += 95.0
		_spawn_enemy(0.0,-27.0,boss_kind)
		_notice("BOSS INBOUND / "+Rules.ENEMIES[boss_kind].name)
	if not smoke_test and not capture_preview and elapsed >= next_choice:
		next_choice += 28.0
		_offer_upgrade()
		return

	_move_enemies(delta)
	_update_hazards(delta)
	_move_crates(delta)
	if squad.is_empty():
		_end(false)
		return
	fire_clock -= delta
	if fire_clock <= 0:
		_fire()
		fire_clock = float(WEAPONS[weapon_tier].interval)/(1.0+0.07*cadence_level)
	_update_effects(delta)
	shake = move_toward(shake,0.0,delta*1.6)
	camera.position.x = lane_x*0.10 + sin(elapsed*61.0)*shake
	if notice_clock > 0:
		notice_clock -= delta
		if notice_clock <= 0:
			hud.notice("")
	_update_hud()
	if capture_preview and elapsed >= 0.32 and not captured:
		captured = true
		_capture_frame()
	if smoke_test and elapsed >= 4.0:
		if squad.is_empty() or enemies.is_empty() or crates.is_empty():
			push_error("Smoke test: expected squad, enemies and supply crates")
			get_tree().quit(1)
			return
		print("OVERRUN_SMOKE_OK")
		get_tree().quit(0)

func _formation(delta: float) -> void:
	var cols = mini(7,ceili(sqrt(float(squad.size()))))
	for i in range(squad.size()):
		var soldier = squad[i]
		var row = floori(float(i) / float(cols))
		var col = i % cols
		var count = mini(cols,squad.size()-row*cols)
		var width = (count-1)*0.82
		var center = clampf(lane_x,-6.4+width*0.5,6.4-width*0.5)
		var dest = Vector3(center+(col-(count-1)*0.5)*0.82,0,3.8+row*0.82)
		soldier.position = soldier.position.lerp(dest,minf(1.0,delta*12.0))
		var body = soldier.get_node("Body")
		var cycle = elapsed*13.0+i*0.78
		body.position.y = absf(sin(cycle))*0.065
		body.get_node("LeftLeg").rotation.x = sin(cycle)*0.34
		body.get_node("RightLeg").rotation.x = -sin(cycle)*0.34
		body.get_node("Weapon").position.z = move_toward(body.get_node("Weapon").position.z,-0.46,delta*1.4)

func _add_soldiers(amount: int) -> void:
	for i in range(mini(amount,MAX_SQUAD-squad.size())):
		var s = art.unit(dynamic,false)
		s.position = Vector3(lane_x,0,4.0)
		art.equip(s.get_node("Body/Weapon"),weapon_tier)
		squad.append(s)

func _lose_soldiers(amount: int) -> void:
	for i in range(mini(amount,squad.size())):
		var s = squad.pop_back()
		_burst(s.position+Vector3.UP*0.5,"e99072",5)
		s.queue_free()
	shake = 0.12

func _spawn_wave() -> void:
	if enemies.size() >= 78:
		return
	var count = mini(12,2+int(elapsed/15)+int(squad.size()/10)+difficulty)
	var center = rng.randf_range(-4.8,4.8)
	var available: Array[int] = [0,0,0,3]
	if elapsed > 12: available.append_array([1,4])
	if elapsed > 25: available.append_array([5,6])
	if elapsed > 42: available.append_array([7,1,4,5])
	if elapsed > 90: available.append_array([6,7,7,1])
	for i in range(mini(count,78-enemies.size())):
		var x = clampf(center+(i-(count-1)*0.5)*1.25,-6.1,6.1)
		var kind = available[rng.randi_range(0,available.size()-1)]
		_spawn_enemy(x,-31.0-rng.randf_range(0.0,5.0),kind)

func _spawn_enemy(x: float, z: float, kind: int) -> void:
	var n: Node3D
	if kind == 2:
		n = _make_boss()
	else:
		n = art.monster(dynamic,kind)
	n.position = Vector3(x,0,z)
	var def = Rules.ENEMIES[kind]
	var hp = float(def.hp)*Rules.pressure(elapsed,squad.size(),difficulty)
	enemies.append({"node":n,"hp":hp,"max_hp":hp,"kind":kind,"speed":float(def.speed),"attack":rng.randf_range(2.0,3.8),"slow":0.0,"burn":0.0,"phase":0,"summon":false})

func _make_boss() -> Node3D:
	var root = Node3D.new()
	dynamic.add_child(root)
	var body = Node3D.new()
	body.name = "Body"
	root.add_child(body)
	for side in [-1,1]:
		art.box(body,Vector3(side*1.6,0.65,0),Vector3(1.2,1.3,3.3),"3b4548",0.6)
		for z in [-1.1,-0.35,0.35,1.1]:
			var wheel = art.cylinder(body,Vector3(side*2.25,0.65,z),0.38,0.16,"9c8272")
			wheel.rotation.z = PI/2.0
		art.box(body,Vector3(side*1.6,1.4,-0.2),Vector3(1.0,0.35,3.1),"935447",0.45)
	art.box(body,Vector3(0,1.3,0),Vector3(2.4,1.25,3.2),"6f534b",0.5)
	art.box(body,Vector3(0,2.2,-0.1),Vector3(2.2,0.75,1.9),"424e50",0.6)
	art.box(body,Vector3(0,2.25,1.23),Vector3(1.35,0.20,0.1),"ff8b60",0,2)
	for x in [-0.65,0.65]:
		var gun = art.cylinder(body,Vector3(x,2.15,1.7),0.16,2.1,"687677")
		gun.rotation.x = PI/2
	return root

func _move_enemies(delta: float) -> void:
	for i in range(enemies.size()-1,-1,-1):
		if i >= enemies.size(): continue
		var e = enemies[i]
		var n: Node3D = e.node
		var kind = int(e.kind)
		var def = Rules.ENEMIES[kind]
		if e.burn > 0.0:
			e.burn -= delta
			e.hp -= delta*float(e.max_hp)*0.045
			if e.hp <= 0.0:
				_kill(e)
				continue
		e.slow = maxf(0.0,e.slow-delta)
		var slowed = 0.45 if e.slow>0.0 else 1.0
		var boss = kind==2 or kind==8
		var ranged = kind==4 or kind==7 or boss
		var stop = -9.0 if boss else -5.0
		if not ranged or n.position.z<stop:
			n.position.z += delta*e.speed*slowed*(1.0+minf(0.4,elapsed/450.0))
		var chase = 0.85 if kind!=3 else 2.8
		if kind==6: chase = 1.9
		if not ranged:
			n.position.x = move_toward(n.position.x,lane_x,delta*chase*slowed)
		if kind!=2:
			art.animate_monster(n,kind,elapsed+n.position.x,slowed)
		if ranged and n.position.z > -22.0:
			e.attack -= delta
			if e.attack<=0:
				var radius = 2.15 if kind==4 else 2.8
				var damage = 0.30 if kind==4 else 0.40
				if boss:
					radius = 3.2 if e.hp<e.max_hp*0.5 else 2.5
					damage = 0.48
				_add_hazard(lane_x,5.0,radius,1.45 if boss else 1.8,damage)
				if boss and e.hp<e.max_hp*0.5:
					_add_hazard(clampf(lane_x+3.8,-5.7,5.7),4.3,1.6,2.1,0.33)
				e.attack = (3.4 if boss else 4.7)/ (1.0+0.15*difficulty)
		if kind==8 and not e.summon and e.hp<e.max_hp*0.5:
			e.summon = true
			_notice("HIVE QUEEN / BROOD RELEASE")
			for j in range(6):
				_spawn_enemy(clampf(n.position.x-4.0+j*1.6,-6.0,6.0),n.position.z+2.0,3)
		if n.position.z >= 3.2 and not ranged:
			var radius = float(def.radius)
			_hit_squad(n.position.x,4.4,radius,float(def.hit))
			_burst(n.position+Vector3.UP,"f7ab67",9)
			n.queue_free()
			enemies.remove_at(i)
			if squad.is_empty(): return

func _spawn_crates() -> void:
	for i in range(3):
		var kind = (i+2+int(elapsed/10.0))%3
		var n = art.crate(dynamic,kind)
		n.position = Vector3(-4.7+i*4.7,0,-25.0)
		var need = Rules.crate_hp(kind,elapsed,squad.size())
		var cap = Rules.recruit_cap(squad.size())
		var c = {"node":n,"kind":kind,"hp":need,"max_hp":need,"value":0,"cap":cap}
		crates.append(c)
		_crate_label(c)

func _crate_label(c: Dictionary) -> void:
	var label: Label3D = c.node.get_node("Counter")
	if c.kind == 0:
		label.text = "RECRUITS\n+%d / %d" % [int(c.value),int(c.cap)]
	elif c.kind == 1:
		label.text = "ARSENAL\n%d HP" % ceili(maxf(0.0,c.hp))
	else:
		label.text = "FIREPOWER\n%d HP" % ceili(maxf(0.0,c.hp))

func _move_crates(delta: float) -> void:
	for i in range(crates.size()-1,-1,-1):
		var c = crates[i]
		c.node.position.z += delta*3.4
		if c.node.position.z >= 3.4:
			if c.kind==0 and absf(c.node.position.x-lane_x)<1.9:
				if c.value > 0:
					_add_soldiers(c.value)
					_notice("+%d RECRUITS" % c.value)
					_play("upgrade")

			c.node.queue_free()
			crates.remove_at(i)

func _pick_target(origin: Vector3) -> Dictionary:
	var best_target: Dictionary = {}
	var distance = INF
	for c in crates:
		var n: Node3D = c.node
		var dx = absf(n.position.x-origin.x)
		if dx <= 2.4 and n.position.z<origin.z-0.8 and origin.distance_to(n.position)<maxf(24.0,float(WEAPONS[weapon_tier].reach)):
			var cost = origin.z-n.position.z+dx*5.0-1.0
			if cost<distance:
				distance = cost
				best_target = {"data":c,"crate":true}
	for e in enemies:
		var n: Node3D = e.node
		var dx = absf(n.position.x-origin.x)
		if dx<4.2 and n.position.z<origin.z and origin.distance_to(n.position)<float(WEAPONS[weapon_tier].reach):
			var cost = origin.z-n.position.z+dx*3.8
			if cost<distance:
				distance = cost
				best_target = {"data":e,"crate":false}
	return best_target

func _fire() -> void:
	if squad.is_empty(): return
	var groups: Dictionary = {}
	var shot_count = 0
	var w = WEAPONS[weapon_tier]
	for soldier in squad:
		var origin = soldier.position+Vector3(0.15,0.98,-0.95)
		var target = _pick_target(origin)
		if target.is_empty(): continue
		var d = target.data
		var n: Node3D = d.node
		var id = n.get_instance_id()
		if not groups.has(id):
			groups[id] = {"data":d,"crate":target.crate,"hits":0}
		groups[id].hits += 1
		if shot_count<12:
			_tracer(origin,n.position+Vector3.UP*(1.3 if target.crate else 0.95))
			soldier.get_node("Body/Weapon").position.z = -0.36
			shot_count += 1
	if shot_count > 0: _play("shot")
	for group in groups.values():
		var d = group.data
		var power = float(w.damage)*damage_boost*group.hits*Rules.squad_efficiency(squad.size())
		if group.crate:
			if not crates.has(d): continue
			d.hp -= power
			if d.kind==0:
				d.value = mini(d.cap,floori((1.0-maxf(0.0,d.hp)/d.max_hp)*d.cap))
				_crate_label(d)
				if d.hp<=0: _reward(d)
			elif d.hp<=0: _reward(d)
			else: _crate_label(d)
		else:
			if not enemies.has(d): continue
			var pos: Vector3 = d.node.position
			_hit_enemy(d,power,weapon_tier)
			if float(w.area)>0:
				for e in enemies.duplicate():
					if e!=d and e.node.position.distance_to(pos)<float(w.area):
						_hit_enemy(e,power*float(w.splash),weapon_tier)
				_burst(pos+Vector3.UP,w.color,7)
			if weapon_tier==5:
				var chained = 0
				for e in enemies.duplicate():
					if e!=d and e.node.position.distance_to(pos)<5.0 and chained<3:
						_tracer(pos+Vector3.UP,e.node.position+Vector3.UP)
						_hit_enemy(e,power*0.55,weapon_tier)
						chained += 1
			if weapon_tier==6:
				for e in enemies.duplicate():
					if e!=d and absf(e.node.position.x-pos.x)<0.95 and e.node.position.z<pos.z:
						_hit_enemy(e,power*0.55,weapon_tier)

func _hit_enemy(e: Dictionary,power: float,weapon: int) -> void:
	if not enemies.has(e): return
	e.hp -= power*Rules.resistance(e.kind,weapon)
	if weapon==4: e.burn = 3.0
	if weapon==7: e.slow = 2.2
	if e.hp<=0:
		_kill(e)

func _reward(c: Dictionary) -> void:
	if not crates.has(c): return
	var n: Node3D = c.node
	_burst(n.position+Vector3.UP,"92e5c6",14)
	if c.kind==0:
		_add_soldiers(c.value)
		_notice("+%d RECRUITS" % c.value)
	elif c.kind==1:
		if smoke_test or capture_preview or combat_test:
			_set_weapon((weapon_tier+1)%WEAPONS.size())
		elif status=="playing":
			_offer_upgrade(true)
		else:
			_damage_upgrade()
	else:
		_damage_upgrade()
		_notice("FIREPOWER IMPROVED")
	score += 150
	_play("upgrade")
	crates.erase(c)
	n.queue_free()

func _kill(e: Dictionary) -> void:
	if not enemies.has(e): return
	var n: Node3D = e.node
	var is_boss = e.kind==2 or e.kind==8
	_burst(n.position+Vector3.UP,"f4ad76",16 if is_boss else 5)
	kills += 1
	score += int(Rules.ENEMIES[e.kind].score)
	enemies.erase(e)
	n.queue_free()
	if is_boss:
		_notice("BOSS DESTROYED / REINFORCEMENTS")
		_add_soldiers(3)
		_play("upgrade")
		shake = 0.22

func _tracer(a: Vector3,b: Vector3) -> void:
	var length = a.distance_to(b)
	if length<0.05:
		return
	var n = art.box(dynamic,(a+b)*0.5,Vector3(0.075 if weapon_tier==6 else 0.045,0.075 if weapon_tier==6 else 0.045,length),WEAPONS[weapon_tier].color,0,2.4)
	n.look_at(b)
	effects.append({"node":n,"life":0.065,"vel":Vector3.ZERO,"spark":false})
	var flash = art.sphere(dynamic,a,Vector3(0.19,0.19,0.32),"ffcc79")
	flash.material_override = art.mat("ffdcb2",0,3.0)
	effects.append({"node":flash,"life":0.045,"vel":Vector3.ZERO,"spark":false})

func _burst(at: Vector3,color: String,count: int) -> void:
	for i in range(count):
		var n = art.box(dynamic,at,Vector3(0.055,0.055,rng.randf_range(0.12,0.30)),color,0,1.8)
		n.rotation = Vector3(rng.randf()*TAU,rng.randf()*TAU,rng.randf()*TAU)
		effects.append({"node":n,"life":rng.randf_range(0.2,0.5),"vel":Vector3(rng.randf_range(-2.8,2.8),rng.randf_range(1.5,4.0),rng.randf_range(-2.8,2.8)),"spark":true})

func _update_effects(delta: float) -> void:
	for i in range(effects.size()-1,-1,-1):
		var e = effects[i]
		e.life -= delta
		if e.life<=0:
			e.node.queue_free()
			effects.remove_at(i)
		elif e.spark:
			e.node.position += e.vel*delta
			e.vel.y -= delta*8.0

func _notice(message: String) -> void:
	hud.notice(message)
	notice_clock = 2.8

func _update_hud() -> void:
	var boss_hp = -1.0
	for e in enemies:
		if e.kind==2 or e.kind==8:
			boss_hp = e.hp/e.max_hp
	hud.update_stats(squad.size(),WEAPONS[weapon_tier].name,damage_boost,kills,score,elapsed,boss_hp)

func _end(_won: bool) -> void:
	status = "ended"
	aim_guide.hide()
	best = maxi(best,score)
	var file = FileAccess.open("user://overrun.save",FileAccess.WRITE)
	if file:
		file.store_32(best)
	hud.show_results(score,kills,elapsed,best)
	if smoke_test:
		push_error("Smoke test ended before four seconds")
		get_tree().quit(1)

func _load_best() -> void:
	if FileAccess.file_exists("user://overrun.save"):
		var file = FileAccess.open("user://overrun.save",FileAccess.READ)
		if file:
			best = file.get_32()

func _setup_audio() -> void:
	for type in ["shot","upgrade"]:
		var stream = AudioStreamWAV.new()
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		stream.mix_rate = 22050
		var dur = 0.085 if type=="shot" else 0.34
		var data = PackedByteArray()
		data.resize(int(dur*22050)*2)
		for i in range(data.size()/2):
			var t = float(i)/22050.0
			var sample = 0.0
			if type=="shot":
				sample = (rng.randf_range(-1,1)*0.65+sin(TAU*90*t)*0.35)*exp(-t*58)
			else:
				var f = 440.0 if t<0.1 else (554.37 if t<0.2 else 659.25)
				sample = (sin(TAU*f*t)+0.3*sin(TAU*f*2*t))*0.45*exp(-fmod(t,0.1)*12)
			data.encode_s16(i*2,int(clampf(sample,-1,1)*27000))
		stream.data = data
		var player = AudioStreamPlayer.new()
		player.stream = stream
		player.volume_db = -18 if type=="shot" else -11
		add_child(player)
		audio[type] = player

func _play(type: String) -> void:
	if not smoke_test and not capture_preview and not arsenal_test and not combat_test:
		audio[type].play()

func _capture_frame() -> void:
	# Only called by the graphical CI preview, never by headless smoke tests.
	status = "paused"
	await RenderingServer.frame_post_draw
	var image = get_viewport().get_texture().get_image()
	if preview_dir.is_empty():
		preview_dir = ProjectSettings.globalize_path("user://")
	DirAccess.make_dir_recursive_absolute(preview_dir)
	var result = image.save_png(preview_dir.path_join("operation-overrun.png"))
	if result != OK:
		push_error("Could not save preview: %s" % result)
	get_tree().quit(0 if result == OK else 1)

func _set_difficulty(value: int) -> void:
	difficulty = clampi(value,0,3)
	start_game()

func _set_weapon(id: int) -> void:
	weapon_tier = clampi(id,0,WEAPONS.size()-1)
	for s in squad:
		art.equip(s.get_node("Body/Weapon"),weapon_tier)
	_notice(WEAPONS[weapon_tier].name)

func _damage_upgrade() -> void:
	damage_level += 1
	damage_boost = 1.0+0.65*(1.0-exp(-float(damage_level)*0.18))

func _offer_upgrade(arsenal: bool = false) -> void:
	if status!="playing": return
	var pool: Array[int] = []
	for i in range(WEAPONS.size()):
		if i!=weapon_tier: pool.append(i)
	pool.shuffle()
	# Preserve Array[int] typing. A conditional array literal can produce an
	# untyped Array at runtime, leaving the game frozen in choosing state.
	pending_choices.clear()
	pending_choices.append(pool[0])
	if arsenal:
		pending_choices.append(pool[1])
		pending_choices.append(pool[2])
	else:
		pending_choices.append(8+rng.randi_range(0,1))
		pending_choices.append(10+rng.randi_range(0,1))
	var choices: Array[Dictionary] = []
	for id in pending_choices:
		choices.append(Rules.upgrade_info(id))
	if choices.size()!=3: return
	drag = false
	hud.show_choices(choices)
	status = "choosing"

func _choose_upgrade(index: int) -> void:
	if status!="choosing" or index<0 or index>=pending_choices.size(): return
	var id = pending_choices[index]
	if id<WEAPONS.size(): _set_weapon(id)
	elif id==8: _add_soldiers(Rules.recruit_cap(squad.size()))
	elif id==9: _damage_upgrade()
	elif id==10: armor_level = mini(5,armor_level+1)
	elif id==11: cadence_level = mini(6,cadence_level+1)
	pending_choices.clear()
	status = "playing"
	hud.show_game()
	_play("upgrade")

func _add_hazard(x: float,z: float,radius: float,delay: float,damage: float) -> void:
	if hazards.size()>=8: return
	var marker = art.danger_zone(dynamic,Vector3(x,0.07,z),radius)
	hazards.append({"node":marker,"x":x,"z":z,"radius":radius,"life":delay,"duration":delay,"damage":damage})
	_notice("DODGE THE RED ZONES")

func _update_hazards(delta: float) -> void:
	for i in range(hazards.size()-1,-1,-1):
		var h = hazards[i]
		h.life -= delta
		var progress = 1.0-clampf(h.life/h.duration,0,1)
		h.node.get_node("Fill").scale = Vector3(progress,1,progress)
		if h.life<=0:
			_hit_squad(h.x,h.z,h.radius,h.damage)
			_burst(Vector3(h.x,0.6,h.z),"ff7850",18)
			h.node.queue_free()
			hazards.remove_at(i)

func _hit_squad(x: float,z: float,radius: float,fraction: float) -> void:
	var hit: Array[Node3D] = []
	for s in squad:
		if Vector2(s.position.x-x,s.position.z-z).length()<=radius:
			hit.append(s)
	if hit.is_empty(): return
	var amount = maxi(1,ceili(hit.size()*fraction*(1.0-0.08*armor_level)*Rules.DIFFICULTY[difficulty]))
	for i in range(mini(amount,hit.size())):
		var s = hit[i]
		squad.erase(s)
		_burst(s.position+Vector3.UP*0.5,"e99072",4)
		s.queue_free()
	shake = 0.17

func _run_combat_test() -> void:
	# Deterministic system tests use real nodes and combat functions.
	var errors: Array[String] = []
	_add_soldiers(23)
	_formation(1.0)
	var before = squad.size()
	_hit_squad(0,5.0,4.5,0.4)
	if squad.size()>=before: errors.append("Area attack failed to hurt large squad")
	if Rules.recruit_cap(40)>=Rules.recruit_cap(1): errors.append("Recruitment cost failed")
	if Rules.squad_efficiency(48)>=Rules.squad_efficiency(1): errors.append("Diminishing firepower failed")
	for i in range(WEAPONS.size()):
		_set_weapon(i)
		if i!=weapon_tier: errors.append("Weapon selection failed")
	for k in range(Rules.ENEMIES.size()):
		_spawn_enemy(0,-12.0-k,k)
	if enemies.size()!=Rules.ENEMIES.size(): errors.append("Monster spawn failed")
	var target = enemies[1]
	var hp = target.hp
	_hit_enemy(target,10.0,7)
	if target.hp>=hp or target.slow<=0.0: errors.append("Cryo effect failed")
	var original = damage_boost
	for i in range(40): _damage_upgrade()
	if damage_boost<=original or damage_boost>=1.66: errors.append("Damage cap failed")
	if errors.is_empty():
		print("OVERRUN_COMBAT_OK")
		get_tree().quit(0)
	else:
		push_error(str(errors))
		get_tree().quit(1)

func _run_arsenal_test() -> void:
	# Do not use smoke/combat flags here: they bypass the interactive arsenal.
	set_physics_process(false)
	rng.seed = 42051
	var errors: Array[String] = []
	for round_index in range(8):
		start_game()
		_add_soldiers(9)
		_formation(1.0)
		_spawn_crates()
		var arsenal: Dictionary = {}
		for c in crates:
			if c.kind==1:
				arsenal = c
				c.node.position = Vector3(0,0,-4.0)
				c.hp = 1.0
			else:
				c.node.position.z = -60.0
		if arsenal.is_empty():
			errors.append("No arsenal crate")
			break
		_fire()
		if status!="choosing" or pending_choices.size()!=3 or crates.has(arsenal):
			errors.append("Arsenal shots did not open a valid upgrade menu")
			break
		var offered: Array[int] = pending_choices.duplicate()
		if offered.has(weapon_tier) or offered[0]==offered[1] or offered[1]==offered[2] or offered[0]==offered[2]:
			errors.append("Arsenal offers invalid or duplicate weapons")
			break
		var buttons: Array[Button] = []
		for child in hud.stack.get_children():
			if child is Button: buttons.append(child)
		if buttons.size()!=3:
			errors.append("Arsenal UI missing choices")
			break
		var index = round_index%3
		var wanted = offered[index]
		buttons[index].pressed.emit()
		if status!="playing" or weapon_tier!=wanted or not pending_choices.is_empty():
			errors.append("Weapon button did not resume combat")
			break
		if is_instance_valid(hud.overlay):
			errors.append("Upgrade overlay did not close")
			break
		_spawn_enemy(0,-6,0)
		var hp_before = enemies[0].hp
		_fire()
		if enemies.size()>0 and enemies[0].hp>=hp_before:
			errors.append("Combat did not resume after arsenal")
			break
		_offer_upgrade(false)
		if status!="choosing" or pending_choices.size()!=3:
			errors.append("Timed requisition did not open")
			break
		_choose_upgrade(1)
		if status!="playing":
			errors.append("Timed requisition did not resume")
			break
		await get_tree().process_frame
	if errors.is_empty():
		print("OVERRUN_ARSENAL_OK: 8 crate destruction and selection cycles")
		get_tree().quit(0)
	else:
		push_error(str(errors))
		get_tree().quit(1)
