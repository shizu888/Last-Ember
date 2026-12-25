extends Node

const NORMAL_ZOOM := Vector2(3.0, 3.0)
const EXECUTION_ZOOM := Vector2(5.4, 5.4)
const FRAME_SEC := 1.0 / 60.0

var camera: Camera2D = null
var base_zoom: Vector2 = NORMAL_ZOOM
var _base_camera_offset := Vector2.ZERO
var _shake_vec := Vector2.ZERO
var _shake_decay := 18.0
var _tilt_deg := 0.0
var _tilt_decay := 12.0

var _zoom_tween: Tween = null
var _overlay_layer: CanvasLayer = null
var _top_bar: ColorRect = null
var _bottom_bar: ColorRect = null
var _impact_rect: ColorRect = null
var _impact_mat: ShaderMaterial = null
var _impact_timer := 0.0
var _slowmo_timer := 0.0
var _in_execution := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_overlay()


func register_camera(cam: Camera2D) -> void:
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	camera = cam
	base_zoom = NORMAL_ZOOM
	camera.zoom = base_zoom
	camera.ignore_rotation = false
	_base_camera_offset = camera.offset
	_in_execution = false
	_shake_vec = Vector2.ZERO
	_tilt_deg = 0.0
	_top_bar.position.y = -120.0
	_bottom_bar.position.y = 1080.0


func set_base_zoom(target_zoom: Vector2, duration: float = 0.8) -> void:
	base_zoom = target_zoom
	if camera == null or _in_execution:
		return
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	_zoom_tween = create_tween()
	_zoom_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	_zoom_tween.tween_property(camera, "zoom", base_zoom, duration)


func reset_camera_effects() -> void:
	Engine.time_scale = 1.0
	_slowmo_timer = 0.0
	_impact_timer = 0.0
	_impact_mat.set_shader_parameter("active", 0.0)
	_impact_rect.visible = false
	_in_execution = false
	_shake_vec = Vector2.ZERO
	_tilt_deg = 0.0
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	_top_bar.position.y = -120.0
	_bottom_bar.position.y = 1080.0
	if camera != null:
		camera.offset = _base_camera_offset
		camera.rotation_degrees = 0.0
		camera.zoom = base_zoom


func _build_overlay() -> void:
	_overlay_layer = CanvasLayer.new()
	_overlay_layer.layer = 100
	add_child(_overlay_layer)

	_impact_rect = ColorRect.new()
	_impact_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_impact_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_impact_rect.visible = false
	var shader := load("res://shaders/impact_frame.gdshader") as Shader
	_impact_mat = ShaderMaterial.new()
	_impact_mat.shader = shader
	_impact_mat.set_shader_parameter("active", 0.0)
	_impact_mat.set_shader_parameter("invert", 1.0)
	_impact_rect.material = _impact_mat
	_overlay_layer.add_child(_impact_rect)

	_top_bar = ColorRect.new()
	_top_bar.color = Color(0.02, 0.02, 0.03, 1.0)
	_top_bar.size = Vector2(1920.0, 120.0)
	_top_bar.position = Vector2(0.0, -120.0)
	_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_layer.add_child(_top_bar)

	_bottom_bar = ColorRect.new()
	_bottom_bar.color = Color(0.02, 0.02, 0.03, 1.0)
	_bottom_bar.size = Vector2(1920.0, 120.0)
	_bottom_bar.position = Vector2(0.0, 1080.0)
	_bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay_layer.add_child(_bottom_bar)


func _process(delta: float) -> void:
	# Use real unscaled delta for camera shake, tilt, impact frame, and slow-mo recovery
	var real_delta := delta / maxf(Engine.time_scale, 0.001)

	if _slowmo_timer > 0.0:
		_slowmo_timer -= real_delta
		if _slowmo_timer <= 0.0:
			Engine.time_scale = 1.0

	if _impact_timer > 0.0:
		_impact_timer -= real_delta
		if _impact_timer <= 0.0:
			_impact_mat.set_shader_parameter("active", 0.0)
			_impact_rect.visible = false

	if camera != null:
		if _shake_vec.length_squared() > 0.01:
			var jitter := Vector2(randf_range(-0.35, 0.35), randf_range(-0.35, 0.35)) * _shake_vec.length()
			camera.offset = _base_camera_offset + _shake_vec + jitter
			_shake_vec = _shake_vec.lerp(Vector2.ZERO, 1.0 - exp(-_shake_decay * real_delta))
		else:
			_shake_vec = Vector2.ZERO
			camera.offset = _base_camera_offset

		if absf(_tilt_deg) > 0.01:
			camera.rotation_degrees = _tilt_deg
			_tilt_deg = lerpf(_tilt_deg, 0.0, 1.0 - exp(-_tilt_decay * real_delta))
		else:
			_tilt_deg = 0.0
			camera.rotation_degrees = 0.0


func add_directional_shake(direction: Vector2, strength_px: float, tilt_deg: float = 0.0) -> void:
	var dir := direction.normalized() if direction.length_squared() > 0.001 else Vector2.RIGHT
	# Convert screen px feel into 3x logical world units (~1/3) so shake feels sharp and readable
	_shake_vec = dir * (strength_px * 0.45)
	if absf(tilt_deg) > 0.001:
		_tilt_deg = tilt_deg


func trigger_impact_frame(frames: int = 2) -> void:
	_impact_rect.visible = true
	_impact_mat.set_shader_parameter("active", 1.0)
	_impact_mat.set_shader_parameter("invert", 1.0)
	_impact_timer = float(frames) * FRAME_SEC


func trigger_slowmo(scale: float, duration_real_sec: float) -> void:
	Engine.time_scale = scale
	_slowmo_timer = maxf(_slowmo_timer, duration_real_sec)


func start_execution_camera(focus_pos: Vector2) -> void:
	_in_execution = true
	if camera == null:
		return
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	_zoom_tween = create_tween().set_parallel(true)
	_zoom_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_property(camera, "zoom", EXECUTION_ZOOM, 0.16)
	_zoom_tween.tween_property(camera, "global_position", focus_pos, 0.16)
	_zoom_tween.tween_property(_top_bar, "position:y", 0.0, 0.14)
	_zoom_tween.tween_property(_bottom_bar, "position:y", 960.0, 0.14)


func end_execution_camera() -> void:
	_in_execution = false
	if camera == null:
		return
	if _zoom_tween and _zoom_tween.is_valid():
		_zoom_tween.kill()
	_zoom_tween = create_tween().set_parallel(true)
	_zoom_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_zoom_tween.tween_property(camera, "zoom", base_zoom, 0.28)
	_zoom_tween.tween_property(_top_bar, "position:y", -120.0, 0.24)
	_zoom_tween.tween_property(_bottom_bar, "position:y", 1080.0, 0.24)


func is_in_execution() -> bool:
	return _in_execution
