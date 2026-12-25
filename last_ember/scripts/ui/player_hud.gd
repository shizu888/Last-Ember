class_name PlayerHud
extends Control

const UI_DIR := "res://assets/ui/"

# Player HP bar geometry inside hud_hp_frame.png (rendered at 332x39)
const HP_INNER_X := 18.0
const HP_INNER_Y := 12.0
const HP_INNER_W := 296.0
const HP_INNER_H := 15.0

# Boss/Elite HP bar geometry inside boss_hp_frame.png (rendered at 820x98)
const BOSS_FRAME_W := 820.0
const BOSS_FRAME_H := 98.0
const BOSS_HP_X := 68.0
const BOSS_HP_Y := 36.0
const BOSS_HP_W := 684.0
const BOSS_HP_H := 26.0

# Posture bar geometry inside boss_posture_frame.png (rendered at 520x34)
const POSTURE_FRAME_W := 520.0
const POSTURE_FRAME_H := 34.0
const POSTURE_INNER_X := 25.0
const POSTURE_INNER_Y := 10.0
const POSTURE_INNER_W := 470.0
const POSTURE_INNER_H := 14.0

var _tsuba_cold: TextureRect
var _tsuba_flame: TextureRect
var _tsuba_burst: AnimatedSprite2D
var _hp_trail: ColorRect
var _hp_clip: Control
var _flame_bar: ColorRect
var _flame_alpha: float = 0.0
var _prev_flame_active: bool = false

var _elite_root: Control
var _elite_name_label: Label
var _elite_hp_trail: ColorRect
var _elite_hp_clip: Control
var _elite_posture_clip: Control
var _elite_phase2_glow: ColorRect
var _posture_shatter: AnimatedSprite2D
var _elite_target_alpha: float = 0.0
var _elite_target_hp_r: float = 1.0
var _elite_trail_hp_r: float = 1.0
var _boss_phase2_active: bool = false

var _target_hp_ratio: float = 1.0
var _trail_hp_ratio: float = 1.0
var _flame_ratio: float = 0.0


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_build_player_hud()
	_build_elite_bar()


func _make_ui_tex(filename: String, pos: Vector2, sz: Vector2, parent: Node, stretch: int = TextureRect.STRETCH_SCALE) -> TextureRect:
	var tr := TextureRect.new()
	tr.texture = load(UI_DIR + filename) as Texture2D
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = stretch
	tr.position = pos
	tr.size = sz
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(tr)
	return tr


func _make_ui_anim_fx(filename: String, frames: int, fps: float, center_pos: Vector2, target_size: Vector2, parent: Node) -> AnimatedSprite2D:
	var tex := load(UI_DIR + filename) as Texture2D
	if tex == null:
		return null
	var cw := int(tex.get_width() / maxi(1, frames))
	var ch := tex.get_height()
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	sf.add_animation(&"burst")
	sf.set_animation_speed(&"burst", fps)
	sf.set_animation_loop(&"burst", false)
	for i in range(frames):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * cw, 0, cw, ch)
		sf.add_frame(&"burst", at)
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = sf
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	spr.position = center_pos
	spr.scale = Vector2(target_size.x / float(cw), target_size.y / float(ch))
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	spr.material = mat
	spr.visible = false
	spr.animation_finished.connect(func() -> void: spr.visible = false)
	parent.add_child(spr)
	return spr


func _build_player_hud() -> void:
	# Circular forged-iron sword guard (tsuba) emblem at top-left
	var tsuba_root := Control.new()
	tsuba_root.position = Vector2(40.0, 28.0)
	tsuba_root.size = Vector2(82.0, 82.0)
	tsuba_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(tsuba_root)

	_tsuba_cold = _make_ui_tex("hud_tsuba_cold.png", Vector2.ZERO, Vector2(82.0, 82.0), tsuba_root, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	_tsuba_flame = _make_ui_tex("hud_tsuba_flame.png", Vector2.ZERO, Vector2(82.0, 82.0), tsuba_root, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	_tsuba_flame.modulate.a = 0.0
	_tsuba_burst = _make_ui_anim_fx("ui_vfx_flame_ring.png", 4, 16.0, Vector2(41.0, 41.0), Vector2(148.0, 148.0), tsuba_root)

	# Player HP bar (U01 frame, charcoal backing, delayed trail, dried-crimson fill)
	var bar_root := Control.new()
	bar_root.position = Vector2(114.0, 48.0)
	bar_root.size = Vector2(332.0, 39.0)
	bar_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bar_root)

	_make_ui_tex("hud_hp_bg.png", Vector2(HP_INNER_X, HP_INNER_Y), Vector2(HP_INNER_W, HP_INNER_H), bar_root)

	_hp_trail = ColorRect.new()
	_hp_trail.color = Color(0.92, 0.78, 0.58, 0.75)
	_hp_trail.position = Vector2(HP_INNER_X, HP_INNER_Y)
	_hp_trail.size = Vector2(HP_INNER_W, HP_INNER_H)
	_hp_trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_root.add_child(_hp_trail)

	_hp_clip = Control.new()
	_hp_clip.position = Vector2(HP_INNER_X, HP_INNER_Y)
	_hp_clip.size = Vector2(HP_INNER_W, HP_INNER_H)
	_hp_clip.clip_contents = true
	_hp_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_root.add_child(_hp_clip)
	_make_ui_tex("hud_hp_fill.png", Vector2.ZERO, Vector2(HP_INNER_W, HP_INNER_H), _hp_clip)

	_make_ui_tex("hud_hp_frame.png", Vector2.ZERO, Vector2(332.0, 39.0), bar_root)

	# Slim ember charge duration line directly under the HP frame
	_flame_bar = ColorRect.new()
	_flame_bar.color = Color(1.0, 0.52, 0.14, 0.0)
	_flame_bar.position = Vector2(132.0, 88.0)
	_flame_bar.size = Vector2(0.0, 3.0)
	_flame_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flame_bar)


func _build_elite_bar() -> void:
	_elite_root = Control.new()
	_elite_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_elite_root.modulate.a = 0.0
	_elite_root.position = Vector2((1920.0 - BOSS_FRAME_W) * 0.5, 44.0)
	_elite_root.size = Vector2(BOSS_FRAME_W, 138.0)
	add_child(_elite_root)

	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Noto Serif SC", "STSong", "SimSun"])

	_elite_name_label = Label.new()
	_elite_name_label.text = ""
	_elite_name_label.position = Vector2(0.0, 0.0)
	_elite_name_label.size = Vector2(BOSS_FRAME_W, 34.0)
	_elite_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_elite_name_label.add_theme_font_override("font", serif)
	_elite_name_label.add_theme_font_size_override("font_size", 24)
	_elite_name_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.88, 0.96))
	_elite_name_label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.9))
	_elite_name_label.add_theme_constant_override("shadow_offset_y", 2)
	_elite_root.add_child(_elite_name_label)

	var hp_holder := Control.new()
	hp_holder.position = Vector2(0.0, 12.0)
	hp_holder.size = Vector2(BOSS_FRAME_W, BOSS_FRAME_H)
	hp_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_elite_root.add_child(hp_holder)

	_elite_phase2_glow = ColorRect.new()
	_elite_phase2_glow.color = Color(1.0, 0.34, 0.10, 0.0)
	_elite_phase2_glow.position = Vector2(BOSS_HP_X - 6.0, BOSS_HP_Y - 4.0)
	_elite_phase2_glow.size = Vector2(BOSS_HP_W + 12.0, BOSS_HP_H + 8.0)
	_elite_phase2_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_holder.add_child(_elite_phase2_glow)

	var hp_bg := ColorRect.new()
	hp_bg.color = Color(0.06, 0.05, 0.06, 0.88)
	hp_bg.position = Vector2(BOSS_HP_X, BOSS_HP_Y)
	hp_bg.size = Vector2(BOSS_HP_W, BOSS_HP_H)
	hp_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_holder.add_child(hp_bg)

	_elite_hp_trail = ColorRect.new()
	_elite_hp_trail.color = Color(0.95, 0.78, 0.56, 0.72)
	_elite_hp_trail.position = Vector2(BOSS_HP_X, BOSS_HP_Y)
	_elite_hp_trail.size = Vector2(BOSS_HP_W, BOSS_HP_H)
	_elite_hp_trail.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_holder.add_child(_elite_hp_trail)

	_elite_hp_clip = Control.new()
	_elite_hp_clip.position = Vector2(BOSS_HP_X, BOSS_HP_Y)
	_elite_hp_clip.size = Vector2(BOSS_HP_W, BOSS_HP_H)
	_elite_hp_clip.clip_contents = true
	_elite_hp_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hp_holder.add_child(_elite_hp_clip)
	_make_ui_tex("boss_hp_fill.png", Vector2.ZERO, Vector2(BOSS_HP_W, BOSS_HP_H), _elite_hp_clip)

	_make_ui_tex("boss_hp_frame.png", Vector2.ZERO, Vector2(BOSS_FRAME_W, BOSS_FRAME_H), hp_holder)

	# Centered U02 platinum posture bar directly underneath
	var pos_holder := Control.new()
	pos_holder.position = Vector2((BOSS_FRAME_W - POSTURE_FRAME_W) * 0.5, 92.0)
	pos_holder.size = Vector2(POSTURE_FRAME_W, POSTURE_FRAME_H)
	pos_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_elite_root.add_child(pos_holder)

	var pos_bg := ColorRect.new()
	pos_bg.color = Color(0.05, 0.05, 0.06, 0.80)
	pos_bg.position = Vector2(POSTURE_INNER_X, POSTURE_INNER_Y)
	pos_bg.size = Vector2(POSTURE_INNER_W, POSTURE_INNER_H)
	pos_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pos_holder.add_child(pos_bg)

	_elite_posture_clip = Control.new()
	_elite_posture_clip.position = Vector2(POSTURE_INNER_X, POSTURE_INNER_Y)
	_elite_posture_clip.size = Vector2(POSTURE_INNER_W, POSTURE_INNER_H)
	_elite_posture_clip.clip_contents = true
	_elite_posture_clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pos_holder.add_child(_elite_posture_clip)
	_make_ui_tex("boss_posture_fill.png", Vector2.ZERO, Vector2(POSTURE_INNER_W, POSTURE_INNER_H), _elite_posture_clip)

	_make_ui_tex("boss_posture_frame.png", Vector2.ZERO, Vector2(POSTURE_FRAME_W, POSTURE_FRAME_H), pos_holder)

	_posture_shatter = _make_ui_anim_fx("ui_vfx_posture_shatter.png", 4, 15.0, Vector2(POSTURE_FRAME_W * 0.5, POSTURE_FRAME_H * 0.5), Vector2(560.0, 140.0), pos_holder)


func update_player_hp(current_hp: int, max_hp: int) -> void:
	_target_hp_ratio = clampf(float(current_hp) / float(maxi(1, max_hp)), 0.0, 1.0)
	_hp_clip.size.x = HP_INNER_W * _target_hp_ratio
	if _target_hp_ratio > _trail_hp_ratio:
		_trail_hp_ratio = _target_hp_ratio
		_hp_trail.size.x = HP_INNER_W * _trail_hp_ratio


func update_flame(remaining: float, max_duration: float) -> void:
	_flame_ratio = clampf(remaining / maxf(0.001, max_duration), 0.0, 1.0)
	var now_active := _flame_ratio > 0.0
	if now_active and not _prev_flame_active and _tsuba_burst != null:
		_tsuba_burst.visible = true
		_tsuba_burst.frame = 0
		_tsuba_burst.play(&"burst")
	_prev_flame_active = now_active


func show_elite_bar(enemy: EnemyBase) -> void:
	_elite_name_label.text = enemy.display_name
	_boss_phase2_active = false
	_elite_trail_hp_r = clampf(float(enemy.hp) / float(maxi(1, enemy.max_hp)), 0.0, 1.0)
	update_elite_stats(enemy)
	_elite_target_alpha = 1.0


func hide_elite_bar() -> void:
	_elite_target_alpha = 0.0
	_boss_phase2_active = false


func set_boss_phase2_glow(active: bool) -> void:
	_boss_phase2_active = active


func trigger_posture_shatter() -> void:
	if _posture_shatter != null:
		_posture_shatter.visible = true
		_posture_shatter.frame = 0
		_posture_shatter.play(&"burst")


func update_elite_stats(enemy: EnemyBase) -> void:
	_elite_target_hp_r = clampf(float(enemy.hp) / float(maxi(1, enemy.max_hp)), 0.0, 1.0)
	var pos_r := clampf(float(enemy.posture) / float(maxi(1, enemy.max_posture)), 0.0, 1.0)
	_elite_hp_clip.size.x = BOSS_HP_W * _elite_target_hp_r
	if _elite_target_hp_r > _elite_trail_hp_r:
		_elite_trail_hp_r = _elite_target_hp_r
	_elite_posture_clip.size.x = POSTURE_INNER_W * pos_r


func _process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	if _trail_hp_ratio > _target_hp_ratio:
		_trail_hp_ratio = move_toward(_trail_hp_ratio, _target_hp_ratio, 0.45 * real_delta)
		_hp_trail.size.x = HP_INNER_W * _trail_hp_ratio

	if _elite_trail_hp_r > _elite_target_hp_r:
		_elite_trail_hp_r = move_toward(_elite_trail_hp_r, _elite_target_hp_r, 0.42 * real_delta)
		_elite_hp_trail.size.x = BOSS_HP_W * _elite_trail_hp_r

	var target_flame_a := 1.0 if _flame_ratio > 0.0 else 0.0
	_flame_alpha = move_toward(_flame_alpha, target_flame_a, 5.5 * real_delta)
	_tsuba_flame.modulate.a = _flame_alpha
	_flame_bar.color.a = _flame_alpha * 0.92
	_flame_bar.size.x = 220.0 * _flame_ratio

	_elite_root.modulate.a = move_toward(_elite_root.modulate.a, _elite_target_alpha, 2.4 * real_delta)
	if _boss_phase2_active:
		_elite_phase2_glow.color.a = 0.24 + 0.14 * sin(Time.get_ticks_msec() * 0.012)
	else:
		_elite_phase2_glow.color.a = move_toward(_elite_phase2_glow.color.a, 0.0, 2.5 * real_delta)
