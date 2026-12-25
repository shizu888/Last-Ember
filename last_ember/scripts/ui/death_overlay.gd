class_name DeathOverlay
extends Control

signal retry_requested()
signal title_requested()

const UI_DIR := "res://assets/ui/"

var _shade: ColorRect
var _panel: Control
var _title: Label
var _hint: Label
var _active: bool = false
var _tween: Tween = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false

	_shade = ColorRect.new()
	_shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	_shade.color = Color(0.02, 0.02, 0.03, 0.0)
	_shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_shade)

	_panel = Control.new()
	_panel.position = Vector2(610.0, 360.0)
	_panel.size = Vector2(700.0, 340.0)
	_panel.modulate.a = 0.0
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_panel)

	_add_corner("menu_corner_tl.png", Vector2(0.0, 0.0))
	_add_corner("menu_corner_tr.png", Vector2(636.0, 0.0))
	_add_corner("menu_corner_bl.png", Vector2(0.0, 276.0))
	_add_corner("menu_corner_br.png", Vector2(636.0, 276.0))

	var div := TextureRect.new()
	div.texture = load(UI_DIR + "menu_divider_iron.png") as Texture2D
	div.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	div.position = Vector2(90.0, 186.0)
	div.size = Vector2(520.0, 20.0)
	div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(div)

	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Noto Serif SC", "STSong", "SimSun"])

	_title = Label.new()
	_title.text = "已  熄"
	_title.position = Vector2(0.0, 68.0)
	_title.size = Vector2(700.0, 108.0)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_title.add_theme_font_override("font", serif)
	_title.add_theme_font_size_override("font_size", 74)
	_title.add_theme_color_override("font_color", Color(0.86, 0.24, 0.18, 0.98))
	_title.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.95))
	_title.add_theme_constant_override("shadow_offset_y", 4)
	_panel.add_child(_title)

	_hint = Label.new()
	_hint.text = "按 R / Enter 重试当前区段     ·     按 Esc 返回标题"
	_hint.position = Vector2(0.0, 224.0)
	_hint.size = Vector2(700.0, 44.0)
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_hint.add_theme_font_override("font", serif)
	_hint.add_theme_font_size_override("font_size", 21)
	_hint.add_theme_color_override("font_color", Color(0.88, 0.86, 0.82, 0.90))
	_panel.add_child(_hint)


func _add_corner(filename: String, pos: Vector2) -> void:
	var c := TextureRect.new()
	c.texture = load(UI_DIR + filename) as Texture2D
	c.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	c.position = pos
	c.size = Vector2(64.0, 64.0)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(c)


func is_active() -> bool:
	return _active


func show_death() -> void:
	_active = true
	visible = true
	if _tween and _tween.is_valid():
		_tween.kill()
	_shade.color.a = 0.0
	_panel.modulate.a = 0.0
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_shade, "color:a", 0.74, 0.65).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(_panel, "modulate:a", 1.0, 0.72).set_delay(0.18).set_trans(Tween.TRANS_SINE)


func hide_death() -> void:
	_active = false
	if _tween and _tween.is_valid():
		_tween.kill()
	visible = false
	_shade.color.a = 0.0
	_panel.modulate.a = 0.0


func _unhandled_input(event: InputEvent) -> void:
	if not _active:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_R or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			retry_requested.emit()
		elif event.keycode == KEY_ESCAPE:
			title_requested.emit()
