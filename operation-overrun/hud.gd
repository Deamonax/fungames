extends CanvasLayer

signal start_requested
signal pause_requested
signal difficulty_requested(value: int)
signal upgrade_requested(index: int)

const INK = Color("e6f4f1")
const MUTED = Color("9bb4b9")
const GOLD = Color("f3ca86")
const MINT = Color("91e7cd")
var root: Control
var overlay: PanelContainer
var stack: VBoxContainer
var stats: HBoxContainer
var squad_label: Label
var weapon_label: Label
var score_label: Label
var time_label: Label
var notice_label: Label
var boss: ProgressBar
var boss_box: VBoxContainer
var pause_button: Button

func _ready() -> void:
	root = Control.new()
	add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var top = MarginContainer.new()
	root.add_child(top)
	top.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 18
	top.offset_right = -18
	top.offset_top = 10
	top.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bar = VBoxContainer.new()
	top.add_child(bar)
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var header = HBoxContainer.new()
	bar.add_child(header)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var brand = _label("OVERRUN  /  SECTOR 07",13,MINT)
	header.add_child(brand)
	var space = Control.new()
	space.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	space.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(space)
	pause_button = _button("II  PAUSE")
	header.add_child(pause_button)
	pause_button.pressed.connect(func(): pause_requested.emit())
	stats = HBoxContainer.new()
	stats.add_theme_constant_override("separation",10)
	stats.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(stats)
	squad_label = _stat("SQUAD",stats)
	weapon_label = _stat("WEAPON / FIREPOWER",stats)
	score_label = _stat("SCORE / ELIMINATIONS",stats)
	time_label = _stat("SURVIVAL TIME",stats)
	boss_box = VBoxContainer.new()
	boss_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(boss_box)
	var boss_title = _label("COLOSSAL THREAT",12,GOLD)
	boss_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	boss_box.add_child(boss_title)
	boss = ProgressBar.new()
	boss.max_value = 1.0
	boss.show_percentage = false
	boss.custom_minimum_size.y = 4
	boss.mouse_filter = Control.MOUSE_FILTER_IGNORE
	boss.add_theme_stylebox_override("background",_style(Color("26373d"),Color("26373d"),4))
	boss.add_theme_stylebox_override("fill",_style(Color("e78065"),Color("e78065"),4))
	boss_box.add_child(boss)
	boss_box.hide()
	notice_label = _label("",23,GOLD)
	root.add_child(notice_label)
	notice_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	notice_label.offset_left = -500
	notice_label.offset_right = 500
	notice_label.offset_top = -74
	notice_label.offset_bottom = -44
	notice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice_label.add_theme_color_override("font_outline_color",Color("142629"))
	notice_label.add_theme_constant_override("outline_size",7)
	var help = _label("A / D   •   ARROWS   •   DRAG TO STEER     /     AUTO FIRE",14,MUTED)
	root.add_child(help)
	help.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	help.offset_left = -500
	help.offset_right = 500
	help.offset_top = -38
	help.offset_bottom = -14
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _style(bg: Color,border: Color,radius: int) -> StyleBoxFlat:
	var s = StyleBoxFlat.new()
	s.bg_color = bg
	s.border_color = border
	s.set_border_width_all(1)
	s.shadow_color = Color(0.0,0.0,0.0,0.24)
	s.shadow_size = 5
	s.shadow_offset = Vector2(0,3)
	s.set_corner_radius_all(radius)
	s.content_margin_left = 17
	s.content_margin_right = 17
	s.content_margin_top = 5
	s.content_margin_bottom = 5
	return s

func _label(value: String,size: int,color: Color) -> Label:
	var l = Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",size)
	l.add_theme_color_override("font_color",color)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func _button(value: String) -> Button:
	var b = Button.new()
	b.text = value
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_color_override("font_color",INK)
	b.add_theme_stylebox_override("normal",_style(Color("244b4d"),MINT,7))
	b.add_theme_stylebox_override("hover",_style(Color("386764"),MINT,7))
	b.add_theme_stylebox_override("pressed",_style(Color("182d32"),MINT,7))
	return b

func _stat(title: String,parent: HBoxContainer) -> Label:
	var panel = PanelContainer.new()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel",_style(Color(0.05,0.12,0.15,0.91),Color("426267"),8))
	parent.add_child(panel)
	var v = VBoxContainer.new()
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(v)
	var tag = _label(title,11,MUTED)
	v.add_child(tag)
	var accent = ColorRect.new()
	accent.color = Color("527f7b")
	accent.custom_minimum_size.y = 2
	accent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(accent)
	var l = _label("00",19,INK)
	v.add_child(l)
	return l

func _clear_overlay() -> void:
	if is_instance_valid(overlay):
		root.remove_child(overlay)
		overlay.queue_free()
	overlay = null

func _panel(kicker: String,title: String,description: String) -> void:
	_clear_overlay()
	overlay = PanelContainer.new()
	root.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	overlay.offset_left = -310
	overlay.offset_right = 310
	overlay.offset_top = -205
	overlay.offset_bottom = 205
	overlay.add_theme_stylebox_override("panel",_style(Color(0.045,0.095,0.12,0.97),Color("537e7d"),15))
	stack = VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation",18)
	overlay.add_child(stack)
	var k = _label(kicker,16,MINT)
	k.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(k)
	var h = _label(title,46,INK)
	h.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(h)
	var desc = _label(description,18,MUTED)
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(desc)

func show_menu(best: int) -> void:
	stats.hide()
	pause_button.hide()
	_panel("F U N G A M E S   /   0 1","OPERATION OVERRUN","ALIEN INVASION / SELECT DIFFICULTY\nBuild your squad. Adapt your arsenal. Dodge monster attacks.\n\nBEST SCORE   %06d" % best)
	var modes = HBoxContainer.new()
	modes.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_child(modes)
	for i in range(4):
		var b = _button(["RECRUIT","VETERAN","NIGHTMARE","APOCALYPSE"][i])
		modes.add_child(b)
		b.pressed.connect(func(): difficulty_requested.emit(i))

func show_game() -> void:
	_clear_overlay()
	stats.show()
	pause_button.show()

func show_pause(paused: bool) -> void:
	if paused:
		_panel("MISSION ON HOLD","PAUSED","Your squad is awaiting orders.")
		var b = _button("RESUME MISSION")
		stack.add_child(b)
		b.pressed.connect(func(): pause_requested.emit())
		var restart = _button("REDEPLOY")
		stack.add_child(restart)
		restart.pressed.connect(func(): start_requested.emit())
	else:
		_clear_overlay()

func show_results(score: int,kills: int,time: float,best: int) -> void:
	boss_box.hide()
	pause_button.hide()
	_panel("SIGNAL LOST","SQUAD OVERRUN","SCORE   %06d\nELIMINATIONS   %d     SURVIVED   %ds\nBEST   %06d" % [score,kills,int(time),best])
	var b = _button("REDEPLOY")
	stack.add_child(b)
	b.pressed.connect(func(): start_requested.emit())

func notice(value: String) -> void:
	notice_label.text = value

func update_stats(count: int,weapon: String,damage: float,kills: int,score: int,time: float,boss_hp: float) -> void:
	squad_label.text = "%02d  TROOPS" % count
	weapon_label.text = "%s  /  x%.2f" % [weapon,damage]
	score_label.text = "%06d  /  %d" % [score,kills]
	time_label.text = "%02d:%02d" % [int(time)/60,int(time)%60]
	boss_box.visible = boss_hp >= 0.0
	boss.value = maxf(0.0,boss_hp)

func show_choices(choices: Array[Dictionary]) -> void:
	pause_button.hide()
	_panel("FIELD REQUISITION","CHOOSE YOUR UPGRADE","Combat paused. Choose one upgrade to continue.")
	for i in range(choices.size()):
		var c = choices[i]
		var b = _button(str(c.name)+"  /  "+str(c.desc))
		b.custom_minimum_size.y = 42
		stack.add_child(b)
		b.pressed.connect(_emit_upgrade.bind(i))

func _emit_upgrade(index: int) -> void:
	upgrade_requested.emit(index)
