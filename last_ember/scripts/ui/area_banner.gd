class_name AreaBanner
extends Control

const UI_DIR := "res://assets/ui/"

var _container: Control
var _ink_bg: TextureRect
var _accent_divider: TextureRect
var _seal: TextureRect
var _main_label: Label
var _sub_label: Label
var _tween: Tween = null


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_container = Control.new()
	_container.position = Vector2(1675.0, 108.0)
	_container.size = Vector2(160.0, 390.0)
	_container.modulate.a = 0.0
	_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_container)

	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Noto Serif SC", "STSong", "SimSun"])

	_ink_bg = TextureRect.new()
	_ink_bg.texture = load(UI_DIR + "banner_ink_vertical.png") as Texture2D
	_ink_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ink_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ink_bg.position = Vector2(44.0, -18.0)
	_ink_bg.size = Vector2(96.0, 340.0)
	_ink_bg.modulate = Color(1.0, 1.0, 1.0, 0.62)
	_ink_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.add_child(_ink_bg)

	_sub_label = Label.new()
	_sub_label.position = Vector2(8.0, 22.0)
	_sub_label.size = Vector2(30.0, 290.0)
	_sub_label.add_theme_font_override("font", serif)
	_sub_label.add_theme_font_size_override("font_size", 18)
	_sub_label.add_theme_color_override("font_color", Color(0.78, 0.80, 0.82, 0.90))
	_sub_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.85))
	_sub_label.add_theme_constant_override("shadow_offset_y", 2)
	_sub_label.add_theme_constant_override("line_spacing", 4)
	_container.add_child(_sub_label)

	_accent_divider = TextureRect.new()
	_accent_divider.texture = load(UI_DIR + "banner_ink_divider.png") as Texture2D
	_accent_divider.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_accent_divider.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_accent_divider.position = Vector2(40.0, 8.0)
	_accent_divider.size = Vector2(12.0, 286.0)
	_accent_divider.modulate = Color(0.84, 0.24, 0.18, 0.92)
	_accent_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.add_child(_accent_divider)

	_main_label = Label.new()
	_main_label.position = Vector2(62.0, 4.0)
	_main_label.size = Vector2(64.0, 320.0)
	_main_label.add_theme_font_override("font", serif)
	_main_label.add_theme_font_size_override("font_size", 46)
	_main_label.add_theme_color_override("font_color", Color(0.96, 0.96, 0.94, 0.97))
	_main_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	_main_label.add_theme_constant_override("shadow_offset_x", 2)
	_main_label.add_theme_constant_override("shadow_offset_y", 3)
	_main_label.add_theme_constant_override("line_spacing", 6)
	_container.add_child(_main_label)

	_seal = TextureRect.new()
	_seal.texture = load(UI_DIR + "ui_crimson_seal.png") as Texture2D
	_seal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_seal.position = Vector2(10.0, 294.0)
	_seal.size = Vector2(34.0, 34.0)
	_seal.modulate = Color(1.0, 1.0, 1.0, 0.90)
	_seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_container.add_child(_seal)

	var seal_char := Label.new()
	seal_char.text = "烬"
	seal_char.set_anchors_preset(Control.PRESET_FULL_RECT)
	seal_char.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_char.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seal_char.add_theme_font_override("font", serif)
	seal_char.add_theme_font_size_override("font_size", 18)
	seal_char.add_theme_color_override("font_color", Color(0.84, 0.22, 0.18, 0.95))
	_seal.add_child(seal_char)


func show_banner(main_title: String, sub_title: String) -> void:
	_main_label.text = _to_vertical(main_title)
	_sub_label.text = _to_vertical(sub_title)
	AudioManager.play_sfx(&"banner_chime")
	if _tween and _tween.is_valid():
		_tween.kill()
	_container.modulate.a = 0.0
	_container.position.y = 122.0
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_container, "modulate:a", 1.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	_tween.tween_property(_container, "position:y", 108.0, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_tween.chain().tween_interval(2.2)
	_tween.chain().tween_property(_container, "modulate:a", 0.0, 0.8).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)


func _to_vertical(text: String) -> String:
	var out := PackedStringArray()
	for i in range(text.length()):
		var ch := text.substr(i, 1)
		if ch == " ":
			continue
		out.append(ch)
	return "\n".join(out)
