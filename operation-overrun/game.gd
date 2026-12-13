extends Node3D

const Art = preload("res://cinematic_art.gd")
const HUD = preload("res://hud.gd")
const WEAPONS = ["MK-1 CARBINE","VANGUARD RIFLE","TWIN ROTARY","ARC CANNON"]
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

func _ready() -> void:
	rng.randomize()
	smoke_test = "--smoke-test" in OS.get_cmdline_user_args()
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
	hud.show_menu(best)
	if smoke_test or capture_preview:
		start_game()
	if capture_preview:
		rng.seed = 707
		_add_soldiers(9)
		weapon_tier = 1
		for soldier in squad:
			art.equip(soldier.get_node("Body/Weapon"),weapon_tier)
		_spawn_crates()
		for crate in crates:
			crate.node.position.z = -9.0
		for i in range(10):
			_spawn_enemy(-5.0+float(i%5)*2.5,-13.0-float(i/5)*3.5,1 if i%4==0 else 0)
		_spawn_enemy(0.0,-24.0,2)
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
		enemy_clock = maxf(0.7,2.3-elapsed*0.012)
	crate_clock -= delta
	if crate_clock <= 0.0:
		_spawn_crates()
		crate_clock = 9.0
	if elapsed >= 75.0 and not boss_spawned:
		boss_spawned = true
		_spawn_enemy(0.0,-29.0,2)
		_notice("WARNING  •  SIEGE WALKER INBOUND")
	_move_enemies(delta)
	_move_crates(delta)
	if squad.is_empty():
		_end(false)
		return
	fire_clock -= delta
	if fire_clock <= 0:
		_fire()
		fire_clock = [0.24,0.18,0.13,0.10][weapon_tier]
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
	if enemies.size() >= 65:
		return
	var count = mini(7,2+int(elapsed/15))
	var center = rng.randf_range(-4.8,4.8)
	for i in range(count):
		var x = clampf(center+(i-(count-1)*0.5)*1.15,-6.1,6.1)
		_spawn_enemy(x,-31.0-rng.randf_range(0.0,4.0),1 if elapsed>19 and rng.randf()<0.23 else 0)

func _spawn_enemy(x: float, z: float, kind: int) -> void:
	var n: Node3D
	if kind == 2:
		n = _make_boss()
	else:
		n = art.unit(dynamic,true,kind==1)
	n.position = Vector3(x,0,z)
	var hp = [28.0+elapsed*0.20,95.0+elapsed*0.6,2400.0][kind]
	enemies.append({"node":n,"hp":hp,"max_hp":hp,"kind":kind,"speed":[3.3,2.4,1.3][kind]})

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
		var e = enemies[i]
		var n: Node3D = e.node
		n.position.z += delta*e.speed
		n.position.x = move_toward(n.position.x,lane_x,delta*(0.6 if e.kind==2 else 1.1))
		if e.kind != 2:
			var body = n.get_node("Body")
			var c = elapsed*11+n.position.x
			body.get_node("LeftLeg").rotation.x = sin(c)*0.40
			body.get_node("RightLeg").rotation.x = -sin(c)*0.40
			body.position.y = absf(sin(c))*0.07
		if n.position.z >= 3.2:
			_lose_soldiers(8 if e.kind==2 else (2 if e.kind==1 else 1))
			_burst(n.position+Vector3.UP,"f7ab67",12)
			n.queue_free()
			enemies.remove_at(i)
			if squad.is_empty():
				return

func _spawn_crates() -> void:
	for i in range(3):
		var kind = (i+2+int(elapsed/9.0))%3
		var n = art.crate(dynamic,kind)
		n.position = Vector3(-4.7+i*4.7,0,-25.0)
		var need = [48.0,78.0,64.0][kind]+elapsed*0.22
		var c = {"node":n,"kind":kind,"hp":need,"max_hp":need,"value":-2}
		crates.append(c)
		_crate_label(c)

func _crate_label(c: Dictionary) -> void:
	var label: Label3D = c.node.get_node("Counter")
	if c.kind == 0:
		label.text = "RECRUITS\n%+d" % int(c.value)
	elif c.kind == 1:
		label.text = "WEAPON UP\n%d HP" % ceili(maxf(0.0,c.hp))
	else:
		label.text = "DAMAGE +25%\n%d HP" % ceili(maxf(0.0,c.hp))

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
				elif c.value < 0:
					_lose_soldiers(-c.value)
			c.node.queue_free()
			crates.remove_at(i)

func _pick_target(origin: Vector3) -> Dictionary:
	var best_target: Dictionary = {}
	var distance = INF
	for c in crates:
		var n: Node3D = c.node
		var dx = absf(n.position.x-origin.x)
		if dx <= 2.4 and n.position.z<origin.z-0.8:
			var cost = origin.z-n.position.z+dx*4.5-4.0
			if cost<distance:
				distance = cost
				best_target = {"data":c,"crate":true}
	for e in enemies:
		var n: Node3D = e.node
		var dx = absf(n.position.x-origin.x)
		if dx<4.2 and n.position.z<origin.z:
			var cost = origin.z-n.position.z+dx*3.8
			if cost<distance:
				distance = cost
				best_target = {"data":e,"crate":false}
	return best_target

func _fire() -> void:
	if squad.is_empty():
		return
	var groups: Dictionary = {}
	var shot_count = 0
	for soldier in squad:
		var origin = soldier.position+Vector3(0.15,0.98,-0.95)
		var target = _pick_target(origin)
		if target.is_empty():
			continue
		var d = target.data
		var n: Node3D = d.node
		var id = n.get_instance_id()
		if not groups.has(id):
			groups[id] = {"data":d,"crate":target.crate,"hits":0}
		groups[id].hits += 1
		if shot_count<14:
			_tracer(origin,n.position+Vector3.UP*(1.3 if target.crate else 0.95))
			soldier.get_node("Body/Weapon").position.z = -0.36
			shot_count += 1
	if shot_count > 0:
		_play("shot")
	for g in groups.values():
		var d = g.data
		var power = [8.0,12.0,17.0,25.0][weapon_tier]*damage_boost*g.hits
		d.hp -= power
		if not g.crate and d.hp>0:
			_burst(d.node.position+Vector3.UP*0.92,"ffc180",2)
		if g.crate:
			if d.kind==0:
				d.value = mini(18,-2+int((d.max_hp-d.hp)/7.0))
				_crate_label(d)
				if d.value>=18:
					_reward(d)
			elif d.hp<=0:
				_reward(d)
			else:
				_crate_label(d)
		elif d.hp<=0:
			_kill(d)

func _reward(c: Dictionary) -> void:
	if not crates.has(c):
		return
	var n: Node3D = c.node
	_burst(n.position+Vector3.UP,"92e5c6",14)
	if c.kind==0:
		_add_soldiers(c.value)
		_notice("+%d RECRUITS" % c.value)
	elif c.kind==1:
		if weapon_tier<3:
			weapon_tier += 1
			for s in squad:
				art.equip(s.get_node("Body/Weapon"),weapon_tier)
			_notice("WEAPON UNLOCKED  •  "+WEAPONS[weapon_tier])
		else:
			damage_boost += 0.25
			_notice("MAX WEAPON  •  DAMAGE +25%")
	else:
		damage_boost += 0.25
		_notice("FIREPOWER INCREASED  •  +25%")
	score += 150
	_play("upgrade")
	crates.erase(c)
	n.queue_free()

func _kill(e: Dictionary) -> void:
	if not enemies.has(e):
		return
	var n: Node3D = e.node
	_burst(n.position+Vector3.UP,"f4ad76",12 if e.kind==2 else 5)
	kills += 1
	score += [50,120,1500][e.kind]
	enemies.erase(e)
	n.queue_free()
	if e.kind==2:
		_notice("SIEGE WALKER DESTROYED  •  ENDLESS MODE")
		_play("upgrade")
		shake = 0.22

func _tracer(a: Vector3,b: Vector3) -> void:
	var length = a.distance_to(b)
	if length<0.05:
		return
	var n = art.box(dynamic,(a+b)*0.5,Vector3(0.045,0.045,length),"ffdc98" if weapon_tier<3 else "7cddff",0,2.4)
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
		if e.kind==2:
			boss_hp = e.hp/e.max_hp
	hud.update_stats(squad.size(),WEAPONS[weapon_tier],damage_boost,kills,score,elapsed,boss_hp)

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
	if not smoke_test and not capture_preview:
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
