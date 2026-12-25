class_name PauseMenu
extends Control

signal resume_requested()
signal retry_checkpoint_requested()
signal title_requested()

const UI_DIR := "res://assets/ui/"

var _active: bool = false
var _selected_idx: int = 0
var _buttons: Array[Button] = []
var _highlight_bar: TextureRect


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	_build_ui()
	_update_selection_visual()


func _build_ui() -> void:
	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0.02, 0.025, 0.035, 0.72)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)

	var panel := Control.new()
	panel.position = Vector2(460.0, 220.0)
	panel.size = Vector2(1000.0, 620.0)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(panel)

	var panel_bg := ColorRect.new()
	panel_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel_bg.color = Color(0.04, 0.045, 0.06, 0.78)
	panel_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(panel_bg)

	_add_corner(panel, "menu_corner_tl.png", Vector2(0.0, 0.0))
	_add_corner(panel, "menu_corner_tr.png", Vector2(928.0, 0.0))
	_add_corner(panel, "menu_corner_bl.png", Vector2(0.0, 548.0))
	_add_corner(panel, "menu_corner_br.png", Vector2(928.0, 548.0))

	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Noto Serif SC", "STSong", "SimSun"])

	var title := Label.new()
	title.text = "暂  停"
	title.position = Vector2(0.0, 42.0)
	title.size = Vector2(1000.0, 64.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", serif)
	title.add_theme_font_size_override("font_size", 46)
	title.add_theme_color_override("font_color", Color(0.95, 0.93, 0.89, 0.96))
	panel.add_child(title)

	var div := TextureRect.new()
	div.texture = load(UI_DIR + "menu_divider_iron.png") as Texture2D
	div.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.position = Vector2(120.0, 122.0)
	div.size = Vector2(760.0, 18.0)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(div)

	# Left column: 3 actions
	_highlight_bar = TextureRect.new()
	_highlight_bar.texture = load(UI_DIR + "menu_highlight_ink.png") as Texture2D
	_highlight_bar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_highlight_bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_highlight_bar.position = Vector2(84.0, 210.0)
	_highlight_bar.size = Vector2(360.0, 50.0)
	_highlight_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(_highlight_bar)

	var opt_texts := ["继续前行", "重试当前区段", "返回标题"]
	for i in range(opt_texts.size()):
		var btn := Button.new()
		btn.text = opt_texts[i]
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.position = Vector2(104.0, 208.0 + i * 74.0)
		btn.size = Vector2(320.0, 52.0)
		btn.add_theme_font_override("font", serif)
		btn.add_theme_font_size_override("font_size", 26)
		var empty_sb := StyleBoxEmpty.new()
		btn.add_theme_stylebox_override("normal", empty_sb)
		btn.add_theme_stylebox_override("hover", empty_sb)
		btn.add_theme_stylebox_override("pressed", empty_sb)
		var idx := i
		btn.mouse_entered.connect(func() -> void:
			if _selected_idx != idx:
				_selected_idx = idx
				AudioManager.play_sfx(&"ui_select")
				_update_selection_visual()
		)
		btn.pressed.connect(func() -> void:
			_activate_index(idx)
		)
		panel.add_child(btn)
		_buttons.append(btn)

	# Vertical subtle divider
	var vdiv := TextureRect.new()
	vdiv.texture = load(UI_DIR + "banner_ink_divider.png") as Texture2D
	vdiv.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	vdiv.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vdiv.position = Vector2(490.0, 178.0)
	vdiv.size = Vector2(8.0, 340.0)
	vdiv.modulate = Color(0.75, 0.72, 0.70, 0.45)
	vdiv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(vdiv)

	# Right column: U04 keybind & telegraph counter legend
	var leg_title := Label.new()
	leg_title.text = "招式与键位"
	leg_title.position = Vector2(540.0, 180.0)
	leg_title.size = Vector2(360.0, 36.0)
	leg_title.add_theme_font_override("font", serif)
	leg_title.add_theme_font_size_override("font_size", 22)
	leg_title.add_theme_color_override("font_color", Color(0.92, 0.84, 0.72, 0.92))
	panel.add_child(leg_title)

	var rows := [
		["W/A/S/D", "", "移动 / W 或 Space 跳跃"],
		["鼠标左键", "icon_slash.png", "三段连斩 / 靠近斩印自动处决（或 J）"],
		["鼠标右键", "icon_parry.png", "弹反格挡 · 专克白金光（或 K）"],
		["Shift", "icon_dodge.png", "虚影闪避 · 专克猩红光（或 L）"],
		["燃锋", "icon_flame.png", "弹反 / 完美闪避附魔炽焰 3 秒"],
	]
	for r_idx in range(rows.size()):
		var y := 240.0 + r_idx * 52.0
		var rdata: Array = rows[r_idx]
		var key_str := str(rdata[0])
		var is_wide := key_str.length() > 2
		var kw := 96.0 if is_wide else 54.0
		var kcap := TextureRect.new()
		kcap.texture = load(UI_DIR + ("keycap_space.png" if is_wide else "keycap_square.png")) as Texture2D
		kcap.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		kcap.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		kcap.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		kcap.position = Vector2(524.0, y)
		kcap.size = Vector2(kw, 36.0)
		panel.add_child(kcap)

		var kl := Label.new()
		kl.text = key_str
		kl.set_anchors_preset(Control.PRESET_FULL_RECT)
		kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		kl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		kl.add_theme_font_override("font", serif)
		kl.add_theme_font_size_override("font_size", 14 if is_wide else 16)
		kl.add_theme_color_override("font_color", Color(0.95, 0.94, 0.90, 0.95))
		kcap.add_child(kl)

		var tx := 524.0 + kw + 12.0
		if str(rdata[1]) != "":
			var ic := TextureRect.new()
			ic.texture = load(UI_DIR + str(rdata[1])) as Texture2D
			ic.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.position = Vector2(tx, y + 4.0)
			ic.size = Vector2(28.0, 28.0)
			panel.add_child(ic)
			tx += 34.0

		var desc := Label.new()
		desc.text = str(rdata[2])
		desc.position = Vector2(tx, y)
		desc.size = Vector2(308.0, 36.0)
		desc.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		desc.add_theme_font_override("font", serif)
		desc.add_theme_font_size_override("font_size", 16)
		desc.add_theme_color_override("font_color", Color(0.86, 0.85, 0.82, 0.90))
		panel.add_child(desc)

	var foot := Label.new()
	foot.text = "按 Esc 继续游戏"
	foot.position = Vector2(0.0, 558.0)
	foot.size = Vector2(1000.0, 34.0)
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_theme_font_override("font", serif)
	foot.add_theme_font_size_override("font_size", 18)
	foot.add_theme_color_override("font_color", Color(0.76, 0.76, 0.78, 0.72))
	panel.add_child(foot)


func _add_corner(parent: Control, filename: String, pos: Vector2) -> void:
	var c := TextureRect.new()
	c.texture = load(UI_DIR + filename) as Texture2D
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c.position = pos
	c.size = Vector2(72.0, 72.0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)


func _update_selection_visual() -> void:
	if _highlight_bar != null:
		_highlight_bar.position.y = 210.0 + _selected_idx * 74.0
	for i in range(_buttons.size()):
		var col := Color(1.0, 0.92, 0.80, 1.0) if i == _selected_idx else Color(0.76, 0.76, 0.78, 0.74)
		_buttons[i].add_theme_color_override("font_color", col)


func _activate_index(idx: int) -> void:
	AudioManager.play_sfx(&"ui_confirm")
	match idx:
		0:
			close_menu()
			resume_requested.emit()
		1:
			close_menu()
			retry_checkpoint_requested.emit()
		2:
			close_menu()
			title_requested.emit()


func is_active() -> bool:
	return _active


func open_menu() -> void:
	_active = true
	_selected_idx = 0
	visible = true
	get_tree().paused = true
	_update_selection_visual()


func close_menu() -> void:
	_active = false
	visible = false
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.keycode
		var pkc: int = event.physical_keycode
		if kc == KEY_ESCAPE:
			close_menu()
			resume_requested.emit()
			get_viewport().set_input_as_handled()
		elif kc == KEY_UP or pkc == KEY_W:
			_selected_idx = (_selected_idx - 1 + _buttons.size()) % _buttons.size()
			AudioManager.play_sfx(&"ui_select")
			_update_selection_visual()
		elif kc == KEY_DOWN or pkc == KEY_S:
			_selected_idx = (_selected_idx + 1) % _buttons.size()
			AudioManager.play_sfx(&"ui_select")
			_update_selection_visual()
		elif kc == KEY_ENTER or kc == KEY_KP_ENTER or kc == KEY_SPACE:
			_activate_index(_selected_idx)
