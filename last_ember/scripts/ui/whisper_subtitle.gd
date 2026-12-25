class_name WhisperSubtitle
extends Control

const MAX_LINES := 5
const UI_DIR := "res://assets/ui/"

var _root: Control
var _ink_bg: TextureRect
var _label: Label
var _tween: Tween = null
var _played_ids: Dictionary = {}


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_root = Control.new()
	_root.position = Vector2(0.0, 944.0)
	_root.size = Vector2(1920.0, 74.0)
	_root.modulate.a = 0.0
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_root)

	_ink_bg = TextureRect.new()
	_ink_bg.texture = load(UI_DIR + "subtitle_ink_strip.png") as Texture2D
	_ink_bg.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ink_bg.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ink_bg.position = Vector2(490.0, 4.0)
	_ink_bg.size = Vector2(940.0, 66.0)
	_ink_bg.modulate = Color(1.0, 1.0, 1.0, 0.78)
	_ink_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_ink_bg)

	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Noto Serif SC", "STSong", "SimSun"])

	_label = Label.new()
	_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_label.add_theme_font_override("font", serif)
	_label.add_theme_font_size_override("font_size", 25)
	_label.add_theme_color_override("font_color", Color(0.96, 0.94, 0.91, 0.96))
	_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	_label.add_theme_constant_override("shadow_offset_y", 2)
	_root.add_child(_label)


func reset_lines() -> void:
	_played_ids.clear()
	if _tween and _tween.is_valid():
		_tween.kill()
	_root.modulate.a = 0.0


func show_once(line_id: StringName, text: String, duration: float = 2.8) -> bool:
	if _played_ids.has(line_id):
		return false
	if _played_ids.size() >= MAX_LINES:
		return false
	_played_ids[line_id] = true
	_label.text = text
	if _tween and _tween.is_valid():
		_tween.kill()
	_root.modulate.a = 0.0
	_tween = create_tween()
	_tween.tween_property(_root, "modulate:a", 1.0, 0.45).set_trans(Tween.TRANS_SINE)
	_tween.tween_interval(duration)
	_tween.tween_property(_root, "modulate:a", 0.0, 0.65).set_trans(Tween.TRANS_SINE)
	return true
