class_name VfxSpawner
extends Node

const VFX_DIR := "res://assets/sprites/vfx/"

static var _tex_cache: Dictionary = {}
static var _frames_cache: Dictionary = {}
static var _add_mat: CanvasItemMaterial = null


static func _get_tex(path: String) -> Texture2D:
	if _tex_cache.has(path):
		return _tex_cache[path] as Texture2D
	var tex := load(path) as Texture2D
	if tex != null:
		_tex_cache[path] = tex
	return tex


static func _get_add_mat() -> CanvasItemMaterial:
	if _add_mat == null:
		_add_mat = CanvasItemMaterial.new()
		_add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return _add_mat


static func _get_strip_frames(filename: String, frame_count: int, fps: float, loop: bool) -> SpriteFrames:
	var key := "%s_%d_%.1f_%s" % [filename, frame_count, fps, str(loop)]
	if _frames_cache.has(key):
		return _frames_cache[key] as SpriteFrames
	var tex := _get_tex(VFX_DIR + filename)
	if tex == null:
		return null
	var cw := int(tex.get_width() / maxi(1, frame_count))
	var ch := tex.get_height()
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	sf.add_animation(&"play")
	sf.set_animation_speed(&"play", fps)
	sf.set_animation_loop(&"play", loop)
	for i in range(frame_count):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * cw, 0, cw, ch)
		sf.add_frame(&"play", atlas)
	_frames_cache[key] = sf
	return sf


static func _spawn_sheet_fx(parent: Node, pos: Vector2, filename: String, frame_count: int, fps: float,
		scale_vec: Vector2, additive: bool = true, tint: Color = Color.WHITE,
		flip_h: bool = false, flip_v: bool = false, centered: bool = true,
		offset: Vector2 = Vector2.ZERO, z_idx: int = 14) -> AnimatedSprite2D:
	if parent == null:
		return null
	var sf := _get_strip_frames(filename, frame_count, fps, false)
	if sf == null:
		return null
	var spr := _OneShotSpriteFx.new()
	spr.sprite_frames = sf
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.global_position = pos
	spr.scale = scale_vec
	spr.flip_h = flip_h
	spr.flip_v = flip_v
	spr.centered = centered
	spr.offset = offset
	spr.modulate = tint
	spr.z_index = z_idx
	if additive:
		spr.material = _get_add_mat()
	parent.add_child(spr)
	spr.play(&"play")
	return spr


static func spawn_slash_arc(parent: Node, pos: Vector2, facing: float, radius: float, color: Color, duration: float = 0.12, backhand: bool = false, force_flame: bool = false) -> void:
	var is_flame := force_flame or (color.r > 0.85 and color.g < 0.72 and color.b < 0.35)
	var is_crimson := color.r > 0.9 and color.g < 0.32 and color.b < 0.32
	var filename := "vfx_slash_flame.png" if is_flame and not is_crimson else "vfx_slash_white.png"
	var fps := clampf(4.0 / maxf(duration, 0.06), 18.0, 42.0)
	var sc := clampf(radius / 40.0, 0.55, 1.45) * 0.76
	var tint := Color(1.0, 0.28, 0.22, 0.96) if is_crimson else (Color(1.0, 0.96, 0.9, 1.0) if is_flame else color)
	_spawn_sheet_fx(parent, pos + Vector2(facing * 10.0, 0.0), filename, 4, fps, Vector2(sc, sc), true, tint, facing < 0.0, backhand, true, Vector2.ZERO, 14)


static func spawn_sparks(parent: Node, pos: Vector2, dir: Vector2, count: int, color: Color, speed: float = 170.0) -> void:
	if parent == null:
		return
	var fx := _SparkBurstFx.new()
	fx.global_position = pos
	fx.base_dir = dir.normalized() if dir.length_squared() > 0.001 else Vector2.RIGHT
	fx.count = count
	fx.spark_color = color
	fx.base_speed = speed
	fx.z_index = 15
	parent.add_child(fx)


static func spawn_hit_sparks(parent: Node, pos: Vector2, facing: float, is_flame: bool = false, is_heavy: bool = false) -> void:
	var sc := 0.82 if is_heavy else 0.58
	var tint := Color(1.0, 0.62, 0.28, 1.0) if is_flame else Color(1.0, 0.95, 0.82, 1.0)
	_spawn_sheet_fx(parent, pos, "vfx_hit_sparks.png", 8, 28.0, Vector2(sc, sc), true, tint, facing < 0.0, false, true, Vector2.ZERO, 16)
	spawn_sparks(parent, pos, Vector2(facing, -0.3), 10 if is_heavy else 6, Color(1.0, 0.5, 0.15, 1.0) if is_flame else Color(1.0, 0.85, 0.55, 1.0), 175.0 if is_heavy else 145.0)


static func spawn_parry_ring(parent: Node, pos: Vector2) -> void:
	_spawn_sheet_fx(parent, pos, "vfx_parry_burst.png", 8, 28.0, Vector2(0.85, 0.85), true, Color.WHITE, false, false, true, Vector2.ZERO, 16)
	spawn_sparks(parent, pos, Vector2.UP, 14, Color(1.0, 0.48, 0.14, 1.0), 210.0)
	spawn_sparks(parent, pos, Vector2.RIGHT, 8, Color(1.0, 0.95, 0.85, 1.0), 180.0)


static func spawn_telegraph_star(parent: Node, pos: Vector2, is_crimson: bool) -> void:
	var filename := "vfx_telegraph_crimson.png" if is_crimson else "vfx_telegraph_platinum.png"
	var sc := 0.72 if is_crimson else 0.66
	_spawn_sheet_fx(parent, pos, filename, 4, 14.0, Vector2(sc, sc), true, Color.WHITE, false, false, true, Vector2.ZERO, 18)


static func spawn_thrust_pierce(parent: Node, pos: Vector2, facing: float, is_flame: bool = false) -> void:
	var tint := Color(1.0, 0.62, 0.24, 1.0) if is_flame else Color(0.82, 0.96, 1.0, 1.0)
	_spawn_sheet_fx(parent, pos, "vfx_thrust_pierce.png", 8, 24.0, Vector2(0.75, 0.72), true, tint, facing < 0.0, false, true, Vector2.ZERO, 15)


static func spawn_flame_ring(parent: Node, ground_pos: Vector2, scale_factor: float = 1.0) -> void:
	_spawn_sheet_fx(parent, ground_pos, "vfx_flame_ring.png", 8, 18.0, Vector2(scale_factor, scale_factor), true, Color.WHITE, false, false, false, Vector2(-80.0, -124.0), 15)


static func spawn_mist_burst(parent: Node, pos: Vector2, scale_factor: float = 0.68, tint: Color = Color(0.75, 0.94, 1.0, 0.92)) -> void:
	_spawn_sheet_fx(parent, pos, "vfx_mist_burst.png", 8, 20.0, Vector2(scale_factor, scale_factor), false, tint, false, false, true, Vector2.ZERO, 14)


static func spawn_rain_splash(parent: Node, ground_pos: Vector2, scale_factor: float = 0.55) -> void:
	_spawn_sheet_fx(parent, ground_pos, "vfx_rain_splash.png", 8, 18.0, Vector2(scale_factor, scale_factor), true, Color(0.72, 0.88, 1.0, 0.72), false, false, false, Vector2(-32.0, -46.0), 6)


static func spawn_afterimage(parent: Node, pos: Vector2, size: Vector2, facing: float, color: Color, duration: float = 0.22, sprite_tex: Texture2D = null, cell_w: int = 160, foot_y: int = 106, sprite_scale: float = 0.65) -> void:
	if parent == null:
		return
	var fx := _AfterimageFx.new()
	fx.global_position = pos
	fx.box_size = size
	fx.facing = facing
	fx.ghost_color = color
	fx.duration = duration
	fx.sprite_tex = sprite_tex
	fx.cell_w = cell_w
	fx.foot_y = foot_y
	fx.sprite_scale = sprite_scale
	fx.z_index = 4
	parent.add_child(fx)


static func spawn_shadow_decoy(parent: Node, pos: Vector2, size: Vector2, facing: float) -> void:
	if parent == null:
		return
	var fx := _ShadowDecoyFx.new()
	fx.global_position = pos
	fx.box_size = size
	fx.facing = facing
	fx.z_index = 5
	parent.add_child(fx)


static func spawn_ground_dust(parent: Node, pos: Vector2, facing: float) -> void:
	spawn_sparks(parent, pos, Vector2(-facing, -0.4), 7, Color(0.55, 0.62, 0.68, 0.85), 90.0)


class _OneShotSpriteFx extends AnimatedSprite2D:
	func _ready() -> void:
		animation_finished.connect(queue_free)

	func _process(_delta: float) -> void:
		# Safety cleanup in case animation stops unexpectedly
		if not is_playing():
			queue_free()


class _SparkBurstFx extends Node2D:
	var base_dir := Vector2.RIGHT
	var count := 8
	var spark_color := Color(1.0, 0.6, 0.2, 1.0)
	var base_speed := 170.0
	var _particles: Array[Dictionary] = []

	func _ready() -> void:
		for i in range(count):
			var ang := base_dir.angle() + randf_range(-1.35, 1.35)
			var spd := base_speed * randf_range(0.45, 1.25)
			_particles.append({
				"pos": Vector2.ZERO,
				"vel": Vector2.from_angle(ang) * spd,
				"life": randf_range(0.14, 0.28),
				"max_life": 0.28,
				"size": randf_range(1.5, 3.0),
			})

	func _process(delta: float) -> void:
		var alive := false
		for pt in _particles:
			if pt["life"] > 0.0:
				alive = true
				pt["life"] -= delta
				pt["pos"] += pt["vel"] * delta
				pt["vel"] *= (1.0 - 5.0 * delta)
				pt["vel"].y += 220.0 * delta
		if not alive:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		for pt in _particles:
			if pt["life"] <= 0.0:
				continue
			var a := clampf(pt["life"] / pt["max_life"], 0.0, 1.0)
			var col := Color(spark_color.r, spark_color.g, spark_color.b, a)
			var sz: float = pt["size"]
			var p: Vector2 = pt["pos"]
			draw_rect(Rect2(p - Vector2(sz * 0.5, sz * 0.5), Vector2(sz, sz)), col)


class _AfterimageFx extends Node2D:
	var box_size := Vector2(22.0, 44.0)
	var facing := 1.0
	var ghost_color := Color(0.45, 0.78, 0.95, 0.55)
	var duration := 0.22
	var sprite_tex: Texture2D = null
	var cell_w := 160
	var foot_y := 106
	var sprite_scale := 0.65
	var _t := 0.0

	func _process(delta: float) -> void:
		_t += delta
		if _t >= duration:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var p := clampf(_t / duration, 0.0, 1.0)
		var col := Color(ghost_color.r, ghost_color.g, ghost_color.b, ghost_color.a * (1.0 - p))
		if sprite_tex != null:
			var rw := mini(cell_w, sprite_tex.get_width())
			var rh := sprite_tex.get_height()
			var src_x := mini(rw, sprite_tex.get_width() - rw) if sprite_tex.get_width() >= rw * 2 else 0
			draw_set_transform(Vector2.ZERO, 0.0, Vector2(sprite_scale * facing, sprite_scale))
			draw_texture_rect_region(sprite_tex, Rect2(-float(rw) * 0.5, -float(foot_y), float(rw), float(rh)), Rect2(float(src_x), 0.0, float(rw), float(rh)), col)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		draw_rect(Rect2(Vector2(-box_size.x * 0.5, -box_size.y), box_size), col)


class _ShadowDecoyFx extends Node2D:
	var box_size := Vector2(22.0, 44.0)
	var facing := 1.0
	var duration := 2.0
	var _t := 0.0
	var _exploded := false
	var _fade_mist := false
	var _sprite_tex: Texture2D = null

	func _ready() -> void:
		_sprite_tex = VfxSpawner._get_tex("res://assets/sprites/player/player_shadow_decoy.png")

	func _process(delta: float) -> void:
		var real_delta := delta / maxf(Engine.time_scale, 0.001)
		_t += real_delta
		if _t >= 0.14 and not _exploded:
			_exploded = true
			VfxSpawner.spawn_mist_burst(get_parent(), global_position + Vector2(0.0, -22.0), 0.62, Color(0.70, 0.92, 1.0, 0.90))
			VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(0.0, -22.0), Vector2.UP, 10, Color(0.68, 0.88, 1.0, 0.95), 115.0)
		if _t >= duration - 0.18 and not _fade_mist:
			_fade_mist = true
			VfxSpawner.spawn_mist_burst(get_parent(), global_position + Vector2(0.0, -22.0), 0.52, Color(0.62, 0.86, 1.0, 0.68))
		if _t >= duration:
			queue_free()
			return
		queue_redraw()

	func _draw() -> void:
		var p := clampf(_t / duration, 0.0, 1.0)
		var fade := 1.0 if p < 0.62 else 1.0 - ((p - 0.62) / 0.38)
		var pulse := 0.86 + 0.14 * sin(_t * 10.0)
		var a := 0.88 * fade * pulse
		var drift := p * 4.0
		if _sprite_tex != null:
			draw_set_transform(Vector2(0.0, -drift * 0.6), 0.0, Vector2(0.65 * facing, 0.65))
			draw_texture(_sprite_tex, Vector2(-80.0, -106.0), Color(0.55, 0.86, 1.0, a))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
			return
		draw_rect(Rect2(Vector2(-box_size.x * 0.5, -box_size.y), box_size), Color(0.55, 0.84, 0.98, a))
