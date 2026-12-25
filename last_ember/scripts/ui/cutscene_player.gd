class_name CutscenePlayer
extends Control

signal cutscene_finished(cutscene_id: StringName)
signal replay_requested()
signal title_requested()

const UI_DIR := "res://assets/ui/"
const CUTSCENE_DIR := "res://assets/cutscenes/"
const VIDEO_SHADER := preload("res://shaders/video_pixel.gdshader")
const LETTERBOX_H := 110.0
const SKIP_HOLD_SEC := 0.65

var _active: bool = false
var _current_id: StringName = &""
var _on_ending: bool = false
var _skip_allowed: bool = false
var _skip_hold: float = 0.0
var _ctx: Dictionary = {}
var _tween: Tween = null
var _ending_idx: int = 0
var _ending_buttons: Array[Button] = []

var _video_player: VideoStreamPlayer = null
var _fade_curtain: ColorRect = null
var _ember_wipe: TextureRect = null
var _slash_flash: _DiagonalSlashFlash = null
var _top_bar: ColorRect = null
var _bottom_bar: ColorRect = null
var _opening_title: Control = null
var _skip_hint: Label = null
var _ending_root: Control = null
var _ending_text_box: Control = null
var _ending_menu_box: Control = null
var _ending_highlight: TextureRect = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	visible = false
	_build_ui()


func _build_ui() -> void:
	var serif := SystemFont.new()
	serif.font_names = PackedStringArray(["Noto Serif SC", "STSong", "SimSun"])

	_video_player = VideoStreamPlayer.new()
	_video_player.set_anchors_preset(Control.PRESET_FULL_RECT)
	_video_player.expand = true
	_video_player.visible = false
	var vmat := ShaderMaterial.new()
	vmat.shader = VIDEO_SHADER
	vmat.set_shader_parameter("pixel_grid", Vector2(640.0, 360.0))
	vmat.set_shader_parameter("vignette_strength", 0.22)
	_video_player.material = vmat
	_video_player.finished.connect(_on_video_finished)
	add_child(_video_player)

	_fade_curtain = ColorRect.new()
	_fade_curtain.set_anchors_preset(Control.PRESET_FULL_RECT)
	_fade_curtain.color = Color(0.015, 0.018, 0.024, 0.0)
	_fade_curtain.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_fade_curtain)

	_slash_flash = _DiagonalSlashFlash.new()
	_slash_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_slash_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_slash_flash.visible = false
	add_child(_slash_flash)

	# Fiery ember wave horizontal wipe for Boss Intro transition
	var wgrad := Gradient.new()
	wgrad.offsets = PackedFloat32Array([0.0, 0.35, 0.52, 0.72, 1.0])
	wgrad.colors = PackedColorArray([
		Color(0.95, 0.20, 0.06, 0.0),
		Color(1.0, 0.38, 0.10, 0.92),
		Color(1.0, 0.84, 0.48, 0.98),
		Color(0.92, 0.24, 0.08, 0.88),
		Color(0.0, 0.0, 0.0, 0.0),
	])
	var wtex := GradientTexture1D.new()
	wtex.gradient = wgrad
	wtex.width = 256
	_ember_wipe = TextureRect.new()
	_ember_wipe.texture = wtex
	_ember_wipe.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ember_wipe.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ember_wipe.position = Vector2(-1200.0, 0.0)
	_ember_wipe.size = Vector2(1100.0, 1080.0)
	_ember_wipe.visible = false
	_ember_wipe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ember_wipe)

	# Cinema letterbox bars
	_top_bar = ColorRect.new()
	_top_bar.color = Color(0.015, 0.018, 0.024, 1.0)
	_top_bar.size = Vector2(1920.0, LETTERBOX_H)
	_top_bar.position = Vector2(0.0, -LETTERBOX_H)
	_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_top_bar)

	_bottom_bar = ColorRect.new()
	_bottom_bar.color = Color(0.015, 0.018, 0.024, 1.0)
	_bottom_bar.size = Vector2(1920.0, LETTERBOX_H)
	_bottom_bar.position = Vector2(0.0, 1080.0)
	_bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_bottom_bar)

	# Opening title overlay
	_opening_title = Control.new()
	_opening_title.position = Vector2(660.0, 420.0)
	_opening_title.size = Vector2(600.0, 220.0)
	_opening_title.modulate.a = 0.0
	_opening_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_opening_title)

	var op_main := Label.new()
	op_main.text = "熄   烬"
	op_main.position = Vector2(0.0, 18.0)
	op_main.size = Vector2(600.0, 112.0)
	op_main.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	op_main.add_theme_font_override("font", serif)
	op_main.add_theme_font_size_override("font_size", 86)
	op_main.add_theme_color_override("font_color", Color(0.96, 0.94, 0.90, 0.98))
	op_main.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 0.92))
	op_main.add_theme_constant_override("shadow_offset_y", 4)
	_opening_title.add_child(op_main)

	var op_div := TextureRect.new()
	op_div.texture = load(UI_DIR + "menu_divider_iron.png") as Texture2D
	op_div.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	op_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	op_div.position = Vector2(140.0, 134.0)
	op_div.size = Vector2(320.0, 14.0)
	op_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_opening_title.add_child(op_div)

	var op_sub := Label.new()
	op_sub.text = "赤 烬 阁  ·  残 夜"
	op_sub.position = Vector2(0.0, 154.0)
	op_sub.size = Vector2(600.0, 44.0)
	op_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	op_sub.add_theme_font_override("font", serif)
	op_sub.add_theme_font_size_override("font_size", 24)
	op_sub.add_theme_color_override("font_color", Color(0.86, 0.82, 0.78, 0.90))
	_opening_title.add_child(op_sub)

	# Quiet bottom-right hold-to-skip hint
	_skip_hint = Label.new()
	_skip_hint.text = "长按 Space / Esc 跳过"
	_skip_hint.position = Vector2(1580.0, 1022.0)
	_skip_hint.size = Vector2(290.0, 34.0)
	_skip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_skip_hint.modulate.a = 0.0
	_skip_hint.add_theme_font_override("font", serif)
	_skip_hint.add_theme_font_size_override("font_size", 16)
	_skip_hint.add_theme_color_override("font_color", Color(0.80, 0.80, 0.82, 0.72))
	_skip_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_skip_hint)

	# Ending Card: 「赤烬阁，火绝。」 + Replay / Return to Title
	_ending_root = Control.new()
	_ending_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ending_root.visible = false
	_ending_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ending_root)

	_ending_text_box = Control.new()
	_ending_text_box.position = Vector2(560.0, 355.0)
	_ending_text_box.size = Vector2(800.0, 190.0)
	_ending_text_box.modulate.a = 0.0
	_ending_text_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ending_root.add_child(_ending_text_box)

	var end_lbl := Label.new()
	end_lbl.text = "赤烬阁，火绝。"
	end_lbl.position = Vector2(0.0, 10.0)
	end_lbl.size = Vector2(800.0, 96.0)
	end_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	end_lbl.add_theme_font_override("font", serif)
	end_lbl.add_theme_font_size_override("font_size", 68)
	end_lbl.add_theme_color_override("font_color", Color(0.95, 0.93, 0.89, 0.98))
	_ending_text_box.add_child(end_lbl)

	var end_div := TextureRect.new()
	end_div.texture = load(UI_DIR + "menu_divider_iron.png") as Texture2D
	end_div.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	end_div.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	end_div.position = Vector2(210.0, 118.0)
	end_div.size = Vector2(380.0, 16.0)
	end_div.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ending_text_box.add_child(end_div)

	var seal := TextureRect.new()
	seal.texture = load(UI_DIR + "ui_crimson_seal.png") as Texture2D
	seal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	seal.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	seal.position = Vector2(380.0, 144.0)
	seal.size = Vector2(40.0, 40.0)
	seal.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ending_text_box.add_child(seal)

	var seal_char := Label.new()
	seal_char.text = "绝"
	seal_char.set_anchors_preset(Control.PRESET_FULL_RECT)
	seal_char.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	seal_char.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	seal_char.add_theme_font_override("font", serif)
	seal_char.add_theme_font_size_override("font_size", 20)
	seal_char.add_theme_color_override("font_color", Color(0.84, 0.22, 0.16, 0.95))
	seal.add_child(seal_char)

	_ending_menu_box = Control.new()
	_ending_menu_box.position = Vector2(730.0, 620.0)
	_ending_menu_box.size = Vector2(460.0, 180.0)
	_ending_menu_box.modulate.a = 0.0
	_ending_menu_box.visible = false
	_ending_menu_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ending_root.add_child(_ending_menu_box)

	_ending_highlight = TextureRect.new()
	_ending_highlight.texture = load(UI_DIR + "menu_highlight_ink.png") as Texture2D
	_ending_highlight.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_ending_highlight.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_ending_highlight.position = Vector2(20.0, 10.0)
	_ending_highlight.size = Vector2(420.0, 54.0)
	_ending_highlight.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ending_menu_box.add_child(_ending_highlight)

	var end_opts := ["再 战 一 局", "返 回 标 题"]
	for i in range(end_opts.size()):
		var btn := Button.new()
		btn.text = end_opts[i]
		btn.flat = true
		btn.focus_mode = Control.FOCUS_NONE
		btn.position = Vector2(60.0, 8.0 + i * 74.0)
		btn.size = Vector2(340.0, 56.0)
		btn.add_theme_font_override("font", serif)
		btn.add_theme_font_size_override("font_size", 28)
		var empty_sb := StyleBoxEmpty.new()
		btn.add_theme_stylebox_override("normal", empty_sb)
		btn.add_theme_stylebox_override("hover", empty_sb)
		btn.add_theme_stylebox_override("pressed", empty_sb)
		var idx := i
		btn.mouse_entered.connect(func() -> void:
			if _ending_idx != idx:
				_ending_idx = idx
				AudioManager.play_sfx(&"ui_select")
				_update_ending_selection()
		)
		btn.pressed.connect(func() -> void:
			_activate_ending_index(idx)
		)
		_ending_menu_box.add_child(btn)
		_ending_buttons.append(btn)
	_update_ending_selection()


func _update_ending_selection() -> void:
	if _ending_highlight != null:
		_ending_highlight.position.y = 10.0 + _ending_idx * 74.0
	for i in range(_ending_buttons.size()):
		var col := Color(1.0, 0.94, 0.86, 1.0) if i == _ending_idx else Color(0.76, 0.76, 0.78, 0.72)
		_ending_buttons[i].add_theme_color_override("font_color", col)


func _activate_ending_index(idx: int) -> void:
	if not _on_ending:
		return
	AudioManager.play_sfx(&"ui_confirm")
	stop_and_reset()
	if idx == 0:
		replay_requested.emit()
	else:
		title_requested.emit()


func is_active() -> bool:
	return _active


func is_on_ending_screen() -> bool:
	return _on_ending


func get_current_id() -> StringName:
	return _current_id


func _has_video_override(cutscene_id: StringName) -> String:
	var path := CUTSCENE_DIR + str(cutscene_id) + ".ogv"
	if ResourceLoader.exists(path):
		return path
	return ""


func _kill_tween() -> void:
	if _tween and _tween.is_valid():
		_tween.kill()
	_tween = null


func _reset_overlays() -> void:
	_video_player.stop()
	_video_player.visible = false
	_fade_curtain.color.a = 0.0
	_ember_wipe.visible = false
	_ember_wipe.position.x = -1200.0
	_slash_flash.visible = false
	_slash_flash.progress = 0.0
	_top_bar.position.y = -LETTERBOX_H
	_bottom_bar.position.y = 1080.0
	_opening_title.modulate.a = 0.0
	_skip_hint.modulate.a = 0.0
	_ending_root.visible = false
	_ending_text_box.modulate.a = 0.0
	_ending_menu_box.visible = false
	_ending_menu_box.modulate.a = 0.0


func stop_and_reset() -> void:
	_kill_tween()
	_active = false
	_on_ending = false
	_skip_allowed = false
	_skip_hold = 0.0
	_current_id = &""
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_reset_overlays()
	visible = false


func _prepare_cutscene(cutscene_id: StringName, ctx: Dictionary, allow_skip: bool) -> void:
	_kill_tween()
	_reset_overlays()
	_ctx = ctx
	_current_id = cutscene_id
	_active = true
	_on_ending = false
	_skip_allowed = allow_skip
	_skip_hold = 0.0
	visible = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var p := _ctx.get("player", null) as Player
	if p != null:
		p.set_input_locked(true)


func _on_video_finished() -> void:
	if not _active:
		return
	var id := _current_id
	if id == &"boss_finale":
		_run_finale_after_cut()
	else:
		_finish_cutscene(id)


func _finish_cutscene(id: StringName) -> void:
	_kill_tween()
	_active = false
	_skip_allowed = false
	_skip_hold = 0.0
	_current_id = &""
	_reset_overlays()
	visible = false
	cutscene_finished.emit(id)


func play_opening(ctx: Dictionary) -> void:
	_prepare_cutscene(&"opening", ctx, true)
	var cam := ctx.get("camera", null) as Camera2D
	var ogv := _has_video_override(&"opening")
	if ogv != "":
		var stream := load(ogv) as VideoStream
		if stream != null:
			_video_player.stream = stream
			_video_player.visible = true
			_top_bar.position.y = 0.0
			_bottom_bar.position.y = 970.0
			_skip_hint.modulate.a = 0.72
			_video_player.play()
			return

	_fade_curtain.color.a = 1.0
	_top_bar.position.y = 0.0
	_bottom_bar.position.y = 970.0
	_skip_hint.modulate.a = 0.65
	if cam != null:
		cam.zoom = Vector2(3.3, 3.3)
		cam.global_position = Vector2(236.0, -40.0)

	AudioManager.play_sfx(&"blade_draw", -6.0, 0.90)
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_fade_curtain, "color:a", 0.0, 0.85).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(_opening_title, "modulate:a", 1.0, 0.9).set_delay(0.45).set_trans(Tween.TRANS_SINE)
	if cam != null:
		_tween.tween_property(cam, "global_position", Vector2(200.0, -48.0), 3.2).set_delay(0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_tween.tween_property(cam, "zoom", Vector2(3.0, 3.0), 2.8).set_delay(0.9).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_tween.tween_property(_opening_title, "modulate:a", 0.0, 0.85).set_delay(2.85).set_trans(Tween.TRANS_SINE)
	_tween.tween_property(_top_bar, "position:y", -LETTERBOX_H, 0.65).set_delay(3.75).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_property(_bottom_bar, "position:y", 1080.0, 0.65).set_delay(3.75).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_property(_skip_hint, "modulate:a", 0.0, 0.4).set_delay(3.6)
	_tween.chain().tween_callback(func() -> void: _finish_cutscene(&"opening"))


func play_boss_intro(ctx: Dictionary) -> void:
	_prepare_cutscene(&"boss_intro", ctx, true)
	var cam := ctx.get("camera", null) as Camera2D
	var boss := ctx.get("boss", null) as Node2D
	var whisper := ctx.get("whisper", null) as WhisperSubtitle
	var target_pos := Vector2(4560.0, -68.0) if boss == null else boss.global_position + Vector2(-24.0, -52.0)

	var ogv := _has_video_override(&"boss_intro")
	if ogv != "":
		var stream := load(ogv) as VideoStream
		if stream != null:
			_video_player.stream = stream
			_video_player.visible = true
			_top_bar.position.y = 0.0
			_bottom_bar.position.y = 970.0
			_skip_hint.modulate.a = 0.72
			if whisper != null:
				whisper.show_once(&"boss_intro", "火还没灭。拔刀。", 2.8)
			_video_player.play()
			return

	_skip_hint.modulate.a = 0.65
	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_top_bar, "position:y", 0.0, 0.45).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_property(_bottom_bar, "position:y", 970.0, 0.45).set_trans(Tween.TRANS_CUBIC)
	if cam != null:
		_tween.tween_property(cam, "global_position", target_pos, 1.2).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(cam, "zoom", Vector2(3.45, 3.45), 1.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	_tween.tween_callback(func() -> void:
		AudioManager.play_sfx(&"banner_chime", 1.5, 0.56)
		if whisper != null:
			whisper.show_once(&"boss_intro", "火还没灭。拔刀。", 2.2)
	).set_delay(0.65)

	_tween.tween_callback(func() -> void:
		AudioManager.play_sfx(&"blade_draw", 0.0, 0.85)
		_ember_wipe.visible = true
		_ember_wipe.position.x = -1200.0
	).set_delay(2.85)

	_tween.tween_property(_ember_wipe, "position:x", 2200.0, 0.95).set_delay(2.85).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	if cam != null:
		_tween.tween_property(cam, "zoom", Vector2(3.0, 3.0), 0.5).set_delay(3.35)
	_tween.tween_property(_top_bar, "position:y", -LETTERBOX_H, 0.45).set_delay(3.45)
	_tween.tween_property(_bottom_bar, "position:y", 1080.0, 0.45).set_delay(3.45)
	_tween.chain().tween_callback(func() -> void: _finish_cutscene(&"boss_intro"))


func play_boss_finale(ctx: Dictionary) -> void:
	_prepare_cutscene(&"boss_finale", ctx, false)
	var cam := ctx.get("camera", null) as Camera2D
	var boss := ctx.get("boss", null) as FurnaceMaster
	var player := ctx.get("player", null) as Player

	if player != null and boss != null:
		player.facing = signf(boss.global_position.x - player.global_position.x)
		if player.facing == 0.0:
			player.facing = 1.0
		player.velocity = Vector2.ZERO
		player.set_input_locked(true)

	var mid := Vector2(4560.0, -48.0)
	if player != null and boss != null:
		mid = (player.global_position + boss.global_position) * 0.5 + Vector2(0.0, -30.0)

	_tween = create_tween()
	_tween.set_parallel(true)
	_tween.tween_property(_top_bar, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_CUBIC)
	_tween.tween_property(_bottom_bar, "position:y", 970.0, 0.22).set_trans(Tween.TRANS_CUBIC)
	if cam != null:
		_tween.tween_property(cam, "global_position", mid, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(cam, "zoom", Vector2(5.4, 5.4), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	# 0.1s vacuum silence -> 2f B&W impact flash -> blade-break cut!
	_tween.tween_callback(func() -> void:
		AudioManager.trigger_vacuum_silence(0.10)
	).set_delay(0.24)

	_tween.tween_callback(func() -> void:
		CombatFeel.trigger_impact_frame(2)
		CombatFeel.add_directional_shake(Vector2(1.0, -0.35), 14.0, 1.2)
		var ogv := _has_video_override(&"boss_finale")
		if ogv != "":
			var stream := load(ogv) as VideoStream
			if stream != null:
				_video_player.stream = stream
				_video_player.visible = true
				_video_player.play()
				return
		_slash_flash.visible = true
		_slash_flash.progress = 1.0
		if boss != null:
			VfxSpawner.spawn_parry_ring(boss.get_parent(), boss.global_position + Vector2(0.0, -28.0))
			VfxSpawner.spawn_sparks(boss.get_parent(), boss.global_position + Vector2(0.0, -28.0), Vector2.UP, 26, Color(1.0, 0.42, 0.14, 1.0), 220.0)
			VfxSpawner.spawn_mist_burst(boss.get_parent(), boss.global_position + Vector2(0.0, -24.0), 1.15, Color(0.86, 0.88, 0.92, 0.78))
		AudioManager.play_sfx(&"blade_break", 2.0, 0.95)
		AudioManager.play_sfx(&"execute_cut", 1.5, 0.92)
		_run_finale_after_cut()
	).set_delay(0.36)


func _run_finale_after_cut() -> void:
	var cam := _ctx.get("camera", null) as Camera2D
	var boss := _ctx.get("boss", null) as FurnaceMaster
	var player := _ctx.get("player", null) as Player
	var level: Node = _ctx.get("level", null) as Node

	_video_player.stop()
	_video_player.visible = false
	if boss != null:
		boss.enter_broken_kneel_freeze()
	if level != null and level.has_method("extinguish_furnace"):
		level.extinguish_furnace()
	if boss != null:
		VfxSpawner.spawn_mist_burst(boss.get_parent(), Vector2(4560.0, -56.0), 1.85, Color(0.76, 0.80, 0.86, 0.62))
	if player != null:
		if boss != null:
			player.global_position.x = clampf(boss.global_position.x + player.facing * 42.0, 3948.0, 5052.0)
		player.play_ending_sheathe()

	_kill_tween()
	_tween = create_tween()
	_tween.set_parallel(true)
	if _slash_flash.visible:
		_tween.tween_property(_slash_flash, "progress", 0.0, 0.42).set_trans(Tween.TRANS_CUBIC)
		_tween.tween_callback(func() -> void: _slash_flash.visible = false).set_delay(0.44)
	if cam != null and player != null:
		_tween.tween_property(cam, "zoom", Vector2(3.6, 3.6), 0.75).set_delay(0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(cam, "global_position", player.global_position + Vector2(-12.0, -32.0), 0.85).set_delay(0.25).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		# Zoom in smoothly on frames 6-9 of sheathe_walk as blade clicks home
		_tween.tween_property(cam, "zoom", Vector2(4.6, 4.6), 0.95).set_delay(1.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		_tween.tween_property(cam, "global_position", player.global_position + Vector2(0.0, -28.0), 0.95).set_delay(1.15).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)

	_tween.tween_callback(func() -> void:
		AudioManager.play_sfx(&"blade_sheathe", 1.0, 0.96)
	).set_delay(1.55)

	_tween.tween_callback(func() -> void:
		AudioManager.set_bgm_state(&"silent", 1.6)
	).set_delay(1.85)

	_tween.tween_property(_fade_curtain, "color:a", 1.0, 1.35).set_delay(2.35).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void:
		_ending_root.visible = true
		_ending_text_box.modulate.a = 0.0
		_ending_menu_box.visible = false
		_ending_menu_box.modulate.a = 0.0
	).set_delay(3.75)

	_tween.tween_property(_ending_text_box, "modulate:a", 1.0, 1.1).set_delay(3.85).set_trans(Tween.TRANS_SINE)
	_tween.tween_callback(func() -> void:
		_on_ending = true
		_ending_idx = 0
		_ending_menu_box.visible = true
		mouse_filter = Control.MOUSE_FILTER_STOP
		_update_ending_selection()
	).set_delay(6.05)
	_tween.tween_property(_ending_menu_box, "modulate:a", 1.0, 0.85).set_delay(6.05).set_trans(Tween.TRANS_SINE)


func _process(delta: float) -> void:
	if not _active or not _skip_allowed or _on_ending:
		return
	var holding := Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_ESCAPE)
	if holding:
		_skip_hold += delta
		if _skip_hold >= SKIP_HOLD_SEC:
			_finish_cutscene(_current_id)
	else:
		_skip_hold = maxf(0.0, _skip_hold - delta * 2.0)


func _unhandled_input(event: InputEvent) -> void:
	if not _on_ending:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var kc: int = event.keycode
		var pkc: int = event.physical_keycode
		if kc == KEY_UP or pkc == KEY_W:
			_ending_idx = (_ending_idx - 1 + _ending_buttons.size()) % _ending_buttons.size()
			AudioManager.play_sfx(&"ui_select")
			_update_ending_selection()
		elif kc == KEY_DOWN or pkc == KEY_S:
			_ending_idx = (_ending_idx + 1) % _ending_buttons.size()
			AudioManager.play_sfx(&"ui_select")
			_update_ending_selection()
		elif kc == KEY_ENTER or kc == KEY_KP_ENTER or kc == KEY_SPACE:
			_activate_ending_index(_ending_idx)


class _DiagonalSlashFlash extends Control:
	var progress: float = 0.0:
		set(v):
			progress = v
			queue_redraw()

	func _draw() -> void:
		if progress <= 0.01:
			return
		var a := clampf(progress, 0.0, 1.0)
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.95, 0.96, 1.0, a * 0.28))
		draw_line(Vector2(180.0, 960.0), Vector2(1740.0, 120.0), Color(1.0, 0.56, 0.24, a * 0.65), 42.0 * a)
		draw_line(Vector2(120.0, 990.0), Vector2(1800.0, 90.0), Color(1.0, 1.0, 1.0, a), 14.0 * a)
