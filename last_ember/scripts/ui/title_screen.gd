class_name TitleScreen
extends Control

signal start_requested()
signal quit_requested()

const UI_DIR := "res://assets/ui/"

var _active: bool = true
var _selected_idx: int = 0
var _buttons: Array[Button] = []
var _highlight_bar: TextureRect
var _fade_tween: Tween = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_build_ui()
	_update_selection_visual()


func _build_ui() -> void:
	# Subtle dark gradient veil on right half so live rain & player on left stay vivid!
	var veil := ColorRect.new()
	veil.set_anchors_preset(Control.PRESET_FULL_RECT)
	veil.color = Color(0.02, 0.03, 0.045, 0.38)
	veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(veil)

	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Noto Serif SC", "STSong", "SimSun"])

	# Vertical ink backing & title block
	var title_box := Control.new()
	title_box.position = Vector2(1180.0, 150.0)
	title_box.size = Vector2(460.0, 480.0)
	title_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(title_box)

	var ink_bg := TextureRect.new()
	ink_bg.texture = load(UI_DIR + "banner_ink_vertical.png") as Texture2D
	ink_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ink_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ink_bg.position = Vector2(128.0, -30.0)
	ink_bg.size = Vector2(210.0, 440.0)
	ink_bg.modulate = Color(1.0, 1.0, 1.0, 0.56)
	ink_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_box.add_child(ink_bg)

	var title := Label.new()
	title.text = "熄\n烬"
	title.position = Vector2(150.0, 8.0)
	title.size = Vector2(160.0, 340.0)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", serif)
	title.add_theme_font_size_override("font_size", 118)
	title.add_theme_color_override("font_color", Color(0.96, 0.94, 0.90, 0.98))
	title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	title.add_theme_constant_override("shadow_offset_x", 4)
	title.add_theme_constant_override("shadow_offset_y", 6)
	title.add_theme_constant_override("line_spacing", 18)
	title_box.add_child(title)

	var ink_div := TextureRect.new()
	ink_div.texture = load(UI_DIR + "banner_ink_divider.png") as Texture2D
	ink_div.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	ink_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ink_div.position = Vector2(122.0, 26.0)
	ink_div.size = Vector2(14.0, 290.0)
	ink_div.modulate = Color(0.84, 0.22, 0.16, 0.92)
	ink_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_box.add_child(ink_div)

	var sub := Label.new()
	sub.text = "赤\n烬\n阁\n·\n残\n夜"
	sub.position = Vector2(80.0, 56.0)
	sub.size = Vector2(36.0, 260.0)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.add_theme_font_override("font", serif)
	sub.add_theme_font_size_override("font_size", 22)
	sub.add_theme_color_override("font_color", Color(0.84, 0.82, 0.78, 0.88))
	sub.add_theme_constant_override("line_spacing", 6)
	title_box.add_child(sub)

	var seal := TextureRect.new()
	seal.texture = load(UI_DIR + "ui_crimson_seal.png") as Texture2D
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.position = Vector2(318.0, 272.0)
	seal.size = Vector2(46.0, 46.0)
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title_box.add_child(seal)

	var seal_char := Label.new()
	seal_char.text = "烬"
	seal_char.set_anchors_preset(Control.PRESET_FULL_RECT)
	seal_char.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_char.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seal_char.add_theme_font_override("font", serif)
	seal_char.add_theme_font_size_override("font_size", 24)
	seal_char.add_theme_color_override("font_color", Color(0.84, 0.22, 0.16, 0.96))
	seal.add_child(seal_char)

	# Menu divider & minimalist two options
	var div := TextureRect.new()
	div.texture = load(UI_DIR + "menu_divider_iron.png") as Texture2D
	div.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.position = Vector2(1190.0, 616.0)
	div.size = Vector2(440.0, 18.0)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(div)

	_highlight_bar = TextureRect.new()
	_highlight_bar.texture = load(UI_DIR + "menu_highlight_ink.png") as Texture2D
	_highlight_bar.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_highlight_bar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_highlight_bar.position = Vector2(1185.0, 666.0)
	_highlight_bar.size = Vector2(450.0, 56.0)
	_highlight_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_highlight_bar)

	var labels := ["拔 刀 入 局", "退 出"]
	for i in range(labels.size()):
		var btn := Button.new()
		btn.text = labels[i]
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.position = Vector2(1240.0, 664.0 + i * 76.0)
		btn.size = Vector2(340.0, 56.0)
		btn.add_theme_font_override("font", serif)
		btn.add_theme_font_size_override("font_size", 30)
		btn.add_theme_color_override("font_color", Color(0.95, 0.93, 0.89, 0.95))
		btn.add_theme_color_override("font_hover_color", Color(1.0, 0.72, 0.42, 1.0))
		btn.add_theme_color_override("font_pressed_color", Color(1.0, 0.56, 0.24, 1.0))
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
		add_child(btn)
		_buttons.append(btn)

	# Quiet bottom hint
	var footer := Label.new()
	footer.text = "第一章  ·  焦门雨道"
	footer.position = Vector2(1190.0, 960.0)
	footer.size = Vector2(440.0, 32.0)
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_font_override("font", serif)
	footer.add_theme_font_size_override("font_size", 18)
	footer.add_theme_color_override("font_color", Color(0.76, 0.76, 0.78, 0.65))
	add_child(footer)


func _update_selection_visual() -> void:
	if _highlight_bar != null:
		_highlight_bar.position.y = 664.0 + _selected_idx * 76.0
	for i in range(_buttons.size()):
		var col := Color(1.0, 0.94, 0.86, 1.0) if i == _selected_idx else Color(0.76, 0.76, 0.78, 0.72)
		_buttons[i].add_theme_color_override("font_color", col)


func _activate_index(idx: int) -> void:
	if not _active:
		return
	AudioManager.play_sfx(&"ui_confirm")
	if idx == 0:
		hide_title_animated()
		start_requested.emit()
	else:
		quit_requested.emit()


func is_active() -> bool:
	return _active


func show_title() -> void:
	_active = true
	_selected_idx = 0
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	visible = true
	modulate.a = 1.0
	mouse_filter = Control.MOUSE_FILTER_STOP
	_update_selection_visual()


func hide_title_animated() -> void:
	_active = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	_fade_tween = create_tween()
	_fade_tween.tween_property(self, "modulate:a", 0.0, 0.52).set_trans(Tween.TRANS_SINE)
	_fade_tween.tween_callback(func() -> void: visible = false)


func hide_title_instant() -> void:
	_active = false
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _fade_tween and _fade_tween.is_valid():
		_fade_tween.kill()
	modulate.a = 0.0
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.keycode
		var pkc: int = event.physical_keycode
		if kc == KEY_UP or pkc == KEY_W:
			_selected_idx = (_selected_idx - 1 + _buttons.size()) % _buttons.size()
			AudioManager.play_sfx(&"ui_select")
			_update_selection_visual()
		elif kc == KEY_DOWN or pkc == KEY_S:
			_selected_idx = (_selected_idx + 1) % _buttons.size()
			AudioManager.play_sfx(&"ui_select")
			_update_selection_visual()
		elif kc == KEY_ENTER or kc == KEY_KP_ENTER or kc == KEY_SPACE or pkc == KEY_J:
			_activate_index(_selected_idx)
