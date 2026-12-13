extends CanvasLayer
signal action(command: String,value: int)
const Rules = preload("res://rules.gd")
const INK = Color("f5edd8")
const MUTED = Color("bdc9bc")
const GOLD = Color("efce86")
const MINT = Color("94e2c6")
var root: Control
var overlay: PanelContainer
var top: HBoxContainer
var bottom: PanelContainer
var commands: HBoxContainer
var details: VBoxContainer
var stats: Label
var wave_label: Label
var note: Label
var boss_panel: PanelContainer
var boss_label: Label
var boss_bar: ProgressBar
var next_button: Button
var speed_button: Button
var pause_button: Button
var hero_button: Button
var meteor_button: Button
var frost_button: Button
var auto_button: Button
var mute_button: Button
var selection_title: Label
var selection_hint: Label
var active_buttons: Array[Button] = []
var last_gold = -1

func _ready() -> void:
	root = Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var header = PanelContainer.new()
	root.add_child(header)
	header.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	header.offset_left = 10
	header.offset_right = -10
	header.offset_top = 8
	header.offset_bottom = 72
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_theme_stylebox_override("panel",_style(Color("22343bd9"),Color("b19d72"),8))
	top = HBoxContainer.new()
	header.add_child(top)
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_theme_constant_override("separation",10)
	var identity = VBoxContainer.new()
	identity.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top.add_child(identity)
	identity.add_child(_label("ETERNAL SIEGE",19,GOLD))
	wave_label = _label("THE EMERALD GATE",13,MUTED)
	identity.add_child(wave_label)
	stats = _label("",18,INK)
	stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	top.add_child(stats)
	speed_button = _button("1×","speed",0)
	top.add_child(speed_button)
	pause_button = _button("Pause","pause",0)
	top.add_child(pause_button)
	auto_button = _button("Auto OFF","auto",0)
	top.add_child(auto_button)
	mute_button = _button("Sound","mute",0)
	top.add_child(mute_button)
	note = _label("",19,GOLD)
	root.add_child(note)
	note.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	note.offset_left = -500
	note.offset_right = 500
	note.offset_top = 80
	note.offset_bottom = 108
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.add_theme_color_override("font_outline_color",Color("1c2a2a"))
	note.add_theme_constant_override("outline_size",6)
	boss_panel = PanelContainer.new()
	root.add_child(boss_panel)
	boss_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	boss_panel.offset_left = -195
	boss_panel.offset_right = 195
	boss_panel.offset_top = 105
	boss_panel.offset_bottom = 148
	boss_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_panel.add_theme_stylebox_override("panel",_style(Color("253238df"),Color("c08275"),7))
	var boss_stack = VBoxContainer.new()
	boss_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_panel.add_child(boss_stack)
	boss_label = _label("",13,GOLD)
	boss_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_stack.add_child(boss_label)
	boss_bar = ProgressBar.new()
	boss_bar.max_value = 1.0
	boss_bar.show_percentage = false
	boss_bar.custom_minimum_size.y = 6
	boss_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss_bar.add_theme_stylebox_override("background",_style(Color("364349"),Color("364349"),2))
	boss_bar.add_theme_stylebox_override("fill",_style(Color("e18273"),Color("e18273"),2))
	boss_stack.add_child(boss_bar)
	boss_panel.hide()
	bottom = PanelContainer.new()
	root.add_child(bottom)
	bottom.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 10
	bottom.offset_right = -10
	bottom.offset_top = -151
	bottom.offset_bottom = -8
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_theme_stylebox_override("panel",_style(Color("20332fef"),Color("b19d72"),9))
	var v = VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom.add_child(v)
	v.add_theme_constant_override("separation",6)
	var bar = HBoxContainer.new()
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(bar)
	bar.add_theme_constant_override("separation",8)
	hero_button = _button("Move hero","hero",0)
	meteor_button = _button("Meteor","meteor",0)
	frost_button = _button("Blizzard","frost",0)
	next_button = _button("Start wave","wave",0)
	for b in [hero_button,meteor_button,frost_button]:
		bar.add_child(b)
	var spacer = Control.new()
	spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(spacer)
	bar.add_child(next_button)
	var strip = HBoxContainer.new()
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(strip)
	details = VBoxContainer.new()
	details.mouse_filter = Control.MOUSE_FILTER_IGNORE
	details.custom_minimum_size.x = 205
	strip.add_child(details)
	selection_title = _label("SELECT A PAD",16,GOLD)
	details.add_child(selection_title)
	selection_hint = _label("Tap a stone foundation",13,MUTED)
	selection_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	selection_hint.custom_minimum_size.x = 195
	details.add_child(selection_hint)
	commands = HBoxContainer.new()
	commands.mouse_filter = Control.MOUSE_FILTER_IGNORE
	commands.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	commands.add_theme_constant_override("separation",6)
	strip.add_child(commands)
	bottom.hide()
	top.hide()

func _style(bg: Color,border: Color,radius: int) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 11
	s.content_margin_right = 11
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s

func _label(s: String,size: int,color: Color) -> Label:
	var l = Label.new()
	l.text = s
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _button(s: String,cmd: String,value: int,color: Color = GOLD) -> Button:
	var b = Button.new()
	b.text = s
	b.custom_minimum_size.y = 42
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_color_override("font_color",INK)
	b.add_theme_color_override("font_disabled_color",Color("84918c"))
	b.add_theme_stylebox_override("normal",_style(Color("3a5148"),color,6))
	b.add_theme_stylebox_override("hover",_style(Color("486b5b"),color,6))
	b.add_theme_stylebox_override("pressed",_style(Color("24352e"),color,6))
	b.add_theme_stylebox_override("disabled",_style(Color("283a34"),Color("56625b"),6))
	b.pressed.connect(_emit.bind(cmd,value))
	return b

func _emit(cmd: String,value: int) -> void:
	action.emit(cmd,value)

func _clear_overlay() -> void:
	if is_instance_valid(overlay):
		root.remove_child(overlay)
		overlay.queue_free()
	overlay = null

func _modal(kicker: String,title: String,desc: String) -> VBoxContainer:
	_clear_overlay()
	overlay = PanelContainer.new()
	root.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	overlay.offset_left = -350
	overlay.offset_right = 350
	overlay.offset_top = -235
	overlay.offset_bottom = 235
	overlay.add_theme_stylebox_override("panel",_style(Color("1d2f32f2"),GOLD,12))
	var stack = VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation",14)
	overlay.add_child(stack)
	var k = _label(kicker,16,MINT)
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(k)
	var h = _label(title,43,GOLD)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(h)
	var d = _label(desc,18,INK)
	d.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(d)
	return stack

func show_menu(best: int,can_continue: bool = false) -> void:
	top.hide()
	bottom.hide()
	var stack = _modal("FUNGAMES / THE EMERALD GATE","ETERNAL SIEGE","Build your defenses. Combine elements. Defeat twenty waves of monsters.\n\nBest wave cleared: %d / 20" % best)
	if can_continue:
		stack.add_child(_button("CONTINUE SAVED BATTLE","continue",0,MINT))
	for i in range(3):
		var b = _button(["ADVENTURER / relaxed","VETERAN / balanced","NIGHTMARE / brutal"][i],"start",i)
		b.custom_minimum_size.y = 52
		stack.add_child(b)
	stack.add_child(_label("Touch or mouse • landscape recommended • no internet required after load",13,MUTED))

func show_game() -> void:
	_clear_overlay()
	top.show()
	bottom.show()

func show_relics(ids: Array[int]) -> void:
	var stack = _modal("ANCIENT TREASURE","CHOOSE A RELIC","One permanent effect for this battle. Make your build stronger.")
	for i in range(ids.size()):
		var r = Rules.RELICS[ids[i]]
		var b = _button(r.name+"  /  "+r.desc,"relic",i)
		b.custom_minimum_size.y = 52
		stack.add_child(b)

func show_end(won: bool,wave: int,kills: int,reactions: int,best: int) -> void:
	var stack = _modal("THE EMERALD GATE","VICTORY" if won else "THE GATE HAS FALLEN","Wave %d  /  Enemies defeated %d  /  Reactions %d\nBest wave cleared: %d" % [wave,kills,reactions,best])
	stack.add_child(_button("Return to campaign menu","menu",0))

func notice(s: String) -> void:
	note.text = s

func _clear_buttons() -> void:
	for child in commands.get_children():
		commands.remove_child(child)
		child.queue_free()
	active_buttons.clear()

func _cost_button(label: String,command: String,value: int,cost: int,color: Color,gold: int) -> void:
	var b = _button(label,command,value,color)
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.custom_minimum_size.y = 60
	b.set_meta("cost",cost)
	b.disabled = gold<cost
	commands.add_child(b)
	active_buttons.append(b)

func show_selection(index: int,tower: Dictionary,gold: int,state: String) -> void:
	_clear_buttons()
	if index<0:
		selection_title.text = "BUILD YOUR DEFENSE"
		selection_hint.text = "Tap a stone pad to open the tower shop."
		return
	if tower.is_empty():
		selection_title.text = "FOUNDATION %02d" % (index+1)
		selection_hint.text = "Choose a tower. Mix elements for reactions."
		for i in range(Rules.TOWERS.size()):
			var t = Rules.TOWERS[i]
			_cost_button("%s\n%d gold" % [t.name,t.cost],"build",i,t.cost,Color(t.color),gold)
	else:
		var t = Rules.TOWERS[tower.kind]
		selection_title.text = "%s  /  LV %d" % [t.name,tower.level]
		if tower.mastery>0: selection_title.text += " +"+str(tower.mastery)
		selection_hint.text = t.desc if tower.spec<0 else t.paths[tower.spec]
		if tower.level==1:
			var cost = Rules.upgrade_cost(tower.kind,1)
			_cost_button("Upgrade to II\n%d gold" % cost,"upgrade",-1,cost,Color(t.color),gold)
		elif tower.level==2:
			var cost = Rules.upgrade_cost(tower.kind,2)
			for i in range(2):
				_cost_button("%s • %d gold\n%s" % [t.paths[i],cost,t.tips[i]],"upgrade",i,cost,Color(t.color),gold)
		elif tower.mastery<3:
			var cost = Rules.mastery_cost(tower.mastery)
			_cost_button("Mastery %d  /  %d gold\nBoost damage, range and attack speed" % [tower.mastery+1,cost],"mastery",0,cost,Color(t.color),gold)
		commands.add_child(_button("Target\n"+["First","Strong","Nearest"][tower.target],"target",0,MINT))
		commands.add_child(_button("Sell\n%d gold" % floori(tower.spent*0.68),"sell",0))
	commands.add_child(_button("Close","close",0))
	last_gold = gold

func set_modes(hero_move: bool,spell_mode: int) -> void:
	hero_button.modulate = Color("a6f2c0") if hero_move else Color.WHITE
	meteor_button.modulate = Color("ffbe82") if spell_mode==1 else Color.WHITE
	frost_button.modulate = Color("a0e9ff") if spell_mode==2 else Color.WHITE

func update_values(gold: int,lives: int,wave: int,kills: int,reactions: int,meteor: float,frost: float,state: String,speed: float,paused: bool,auto: bool) -> void:
	stats.text = "G %d    HP %d    K %d    RX %d" % [gold,lives,kills,reactions]
	var n = mini(20,maxi(1,wave if state=="wave" else wave+1))
	wave_label.text = "%02d / 20  •  %s" % [n,Rules.WAVE_NAMES[n-1]]
	next_button.text = "Wave running" if state=="wave" else "Start wave %d" % n
	next_button.disabled = state!="ready" or paused
	speed_button.text = "%d×" % int(speed)
	pause_button.text = "Resume" if paused else "Pause"
	auto_button.text = "Auto ON" if auto else "Auto OFF"
	meteor_button.text = "Meteor %ds" % ceili(meteor) if meteor>0 else "Meteor ready"
	frost_button.text = "Blizzard %ds" % ceili(frost) if frost>0 else "Blizzard ready"
	meteor_button.disabled = meteor>0 or paused or (state!="ready" and state!="wave")
	frost_button.disabled = frost>0 or paused or (state!="ready" and state!="wave")
	hero_button.disabled = paused or (state!="ready" and state!="wave")
	if gold!=last_gold:
		for b in active_buttons:
			if is_instance_valid(b): b.disabled = gold<int(b.get_meta("cost"))
		last_gold = gold

func set_mute(value: bool) -> void:
	mute_button.text = "Muted" if value else "Sound"

func boss_status(name: String,fraction: float,enraged: bool) -> void:
	boss_panel.visible = not name.is_empty()
	if name.is_empty(): return
	boss_label.text = name.to_upper()+("  /  ENRAGED" if enraged else "")
	boss_bar.value = clampf(fraction,0.0,1.0)
