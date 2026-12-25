class_name Level01Visuals
extends Node

const ENV_DIR := "res://assets/environment/"
const VFX_DIR := "res://assets/sprites/vfx/"
const EMBER_GATE_SHADER := preload("res://shaders/ember_gate.gdshader")
const EDGE_FADE_SHADER := preload("res://shaders/edge_fade.gdshader")

const SKY_SX := 0.08
const SKY_SY := 0.04
const SKY_TILE_W := 3200.0

const CLOUD_SX := 0.14
const CLOUD_SY := 0.06
const CLOUD_TILE_W := 1920.0
const CLOUD_DRIFT_SPEED := 7.5

const FAR_VALLEY_SX := 0.24
const FAR_VALLEY_SY := 0.10

const MID_SX := 0.46
const MID_SY := 0.18

const NEAR_BACK_SX := 0.72
const NEAR_BACK_SY := 0.30

const FG_SX := 1.32
const FG_SY := 0.38


static func _load_tex(path: String) -> Texture2D:
	return load(path) as Texture2D


static func _make_add_mat() -> CanvasItemMaterial:
	var m := CanvasItemMaterial.new()
	m.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return m


static func _make_radial_light_tex(inner_col: Color, outer_col: Color, size: int = 128) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.colors = PackedColorArray([inner_col, outer_col])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = size
	tex.height = size
	return tex


static func _make_vertical_gradient_tex(offsets: PackedFloat32Array, colors: PackedColorArray, width: int, height: int) -> GradientTexture2D:
	var grad := Gradient.new()
	grad.offsets = offsets
	grad.colors = colors
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_LINEAR
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.width = width
	tex.height = height
	return tex


static func _make_soft_fog_tex(width: int = 48, height: int = 24) -> ImageTexture:
	var img := Image.create(width, height, false, Image.FORMAT_RGBA8)
	var cx := (width - 1) * 0.5
	var cy := (height - 1) * 0.5
	for y in range(height):
		for x in range(width):
			var nx := (float(x) - cx) / maxf(cx, 1.0)
			var ny := (float(y) - cy) / maxf(cy, 1.0)
			var d := sqrt(nx * nx + ny * ny)
			var a := pow(clampf(1.0 - d, 0.0, 1.0), 1.8)
			img.set_pixel(x, y, Color(0.76, 0.86, 0.96, a))
	return ImageTexture.create_from_image(img)


static func _add_sprite(parent: Node, path: String, pos: Vector2, z_idx: int = 0,
		anchor_bottom: bool = true, flip_h: bool = false, scale_vec: Vector2 = Vector2.ONE,
		modulate_col: Color = Color.WHITE, additive: bool = false) -> Sprite2D:
	var tex := _load_tex(path)
	if tex == null:
		return null
	var spr := Sprite2D.new()
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.position = pos
	spr.z_index = z_idx
	spr.flip_h = flip_h
	spr.scale = scale_vec
	spr.modulate = modulate_col
	if anchor_bottom:
		spr.centered = false
		spr.offset = Vector2(-tex.get_width() * 0.5, -tex.get_height())
	else:
		spr.centered = true
	if additive:
		spr.material = _make_add_mat()
	parent.add_child(spr)
	return spr


static func _add_anim_strip(parent: Node, path: String, frames: int, fps: float, pos: Vector2,
		z_idx: int = 0, anchor_bottom: bool = true, scale_vec: Vector2 = Vector2.ONE,
		additive: bool = true, modulate_col: Color = Color.WHITE) -> AnimatedSprite2D:
	var tex := _load_tex(path)
	if tex == null:
		return null
	var cw := int(tex.get_width() / maxi(1, frames))
	var ch := tex.get_height()
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	sf.add_animation(&"loop")
	sf.set_animation_speed(&"loop", fps)
	sf.set_animation_loop(&"loop", true)
	for i in range(frames):
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(i * cw, 0, cw, ch)
		sf.add_frame(&"loop", at)
	var spr := AnimatedSprite2D.new()
	spr.sprite_frames = sf
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.position = pos
	spr.z_index = z_idx
	spr.scale = scale_vec
	spr.modulate = modulate_col
	if anchor_bottom:
		spr.centered = false
		spr.offset = Vector2(-cw * 0.5, -ch)
	if additive:
		spr.material = _make_add_mat()
	parent.add_child(spr)
	spr.play(&"loop")
	return spr


static func _tile_ground_strip(parent: Node, tex_path: String, x_start: float, x_end: float, top_y: float, z_idx: int) -> void:
	var tex := _load_tex(tex_path)
	if tex == null:
		return
	var th := float(tex.get_height())
	var span_w := x_end - x_start
	var rect := TextureRect.new()
	rect.texture = tex
	rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	rect.stretch_mode = TextureRect.STRETCH_TILE
	rect.position = Vector2(x_start, top_y)
	rect.size = Vector2(span_w, th)
	rect.z_index = z_idx
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(rect)

	# Deep dark stone foundation below tile so zoomed-out views never reveal sky underneath
	var fill := ColorRect.new()
	fill.color = Color(0.055, 0.068, 0.082, 1.0)
	fill.position = Vector2(x_start, top_y + th - 4.0)
	fill.size = Vector2(span_w, 260.0)
	fill.z_index = z_idx - 1
	fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(fill)


static func build_all(level_root: Node2D) -> Dictionary:
	var refs := {
		"furnace_fire": null,
		"furnace_light": null,
		"brazier_lights": [],
		"rain_far": null,
		"rain_mid": null,
		"rain_front": null,
		"ambient_embers": null,
		"ambient_mist": null,
		"parallax_sky": null,
		"parallax_clouds": null,
		"parallax_far_valley": null,
		"mist_veil_far": null,
		"parallax_midground": null,
		"parallax_near_back": null,
		"mist_veil_near": null,
		"parallax_foreground": null,
		"cloud_sprites": [],
	}

	# Balanced rainy-night ambient tint (keeps silhouettes crisp and readable!)
	var mod := CanvasModulate.new()
	mod.name = "NightAmbientModulate"
	mod.color = Color(0.84, 0.89, 0.95, 1.0)
	level_root.add_child(mod)

	# --- LAYER 1: Far Sky (0.08x / 0.04y, zoom-safe manual mirror-wrap) ---
	var sky_layer := Node2D.new()
	sky_layer.name = "ParallaxSky"
	sky_layer.z_index = -50
	level_root.add_child(sky_layer)
	for tile_info in [
		[-1600.0, true],
		[0.0, false],
		[1600.0, true],
		[3200.0, false],
	]:
		var sky_spr := _add_sprite(
			sky_layer,
			ENV_DIR + "sky_burning_temple.png",
			Vector2(float(tile_info[0]), -255.0),
			0,
			false,
			bool(tile_info[1]),
			Vector2(1.0, 1.20),
			Color(0.95, 0.96, 1.0, 1.0)
		)
		if sky_spr != null:
			sky_spr.centered = false
	refs["parallax_sky"] = sky_layer

	# --- LAYER 2: Drifting Blood Clouds (0.14x / 0.06y, mirror-wrap) ---
	var cloud_layer := Node2D.new()
	cloud_layer.name = "ParallaxClouds"
	cloud_layer.z_index = -44
	level_root.add_child(cloud_layer)
	for c_info in [
		[-960.0, true],
		[0.0, false],
		[960.0, true],
		[1920.0, false],
	]:
		var cloud_spr := _add_sprite(
			cloud_layer,
			ENV_DIR + "sky_blood_clouds.png",
			Vector2(float(c_info[0]), -252.0),
			0,
			false,
			bool(c_info[1]),
			Vector2(1.0, 1.16),
			Color(1.0, 0.84, 0.80, 0.36)
		)
		if cloud_spr != null:
			cloud_spr.centered = false
			(refs["cloud_sprites"] as Array).append(cloud_spr)
	refs["parallax_clouds"] = cloud_layer

	# --- LAYER 3: Far Misty Valley & Distant Temple (0.24x / 0.10y, mirror-seamless join!) ---
	var far_valley := Node2D.new()
	far_valley.name = "ParallaxFarValley"
	far_valley.z_index = -36
	level_root.add_child(far_valley)
	var valley_tint := Color(0.76, 0.82, 0.90, 0.95)
	# Copy #1 (flipped left-adjacent to Copy #2 so x=0 cliffs meet identically at lx=334.6!)
	_add_sprite(
		far_valley,
		ENV_DIR + "bg_valley_temple.png",
		Vector2(-135.8, 152.0),
		0,
		true,
		true,
		Vector2(0.98, 0.98),
		valley_tint
	)
	# Copy #2 (hero misty abyss + distant Red-Ember Hall for Zone 3 Bridge)
	_add_sprite(
		far_valley,
		ENV_DIR + "bg_valley_temple.png",
		Vector2(805.0, 152.0),
		0,
		true,
		false,
		Vector2(0.98, 0.98),
		valley_tint
	)
	refs["parallax_far_valley"] = far_valley

	# --- LAYER 4: Far Atmospheric Mist Veil (camera-locked, shifts cool slate -> warm ember in Zone 4) ---
	var mist_far_tex := _make_vertical_gradient_tex(
		PackedFloat32Array([0.0, 0.45, 0.76, 1.0]),
		PackedColorArray([
			Color(0.08, 0.14, 0.20, 0.0),
			Color(0.22, 0.34, 0.44, 0.24),
			Color(0.26, 0.38, 0.48, 0.36),
			Color(0.10, 0.16, 0.22, 0.42),
		]),
		128,
		128
	)
	var mist_far := Sprite2D.new()
	mist_far.name = "MistVeilFar"
	mist_far.texture = mist_far_tex
	mist_far.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mist_far.centered = true
	mist_far.scale = Vector2(9.0, 4.6)
	mist_far.z_index = -28
	mist_far.light_mask = 0
	level_root.add_child(mist_far)
	refs["mist_veil_far"] = mist_far

	# --- LAYER 5: Midground Zone Silhouettes (0.46x / 0.18y) ---
	# Exact zoom-safe math: layer.pos = cam * (1 - s); child lx = s * target_cam_x centers on screen
	var mid_layer := Node2D.new()
	mid_layer.name = "ParallaxMidground"
	mid_layer.z_index = -20
	level_root.add_child(mid_layer)
	# Zone 1 Ruined Courtyard (covers cam_x = 0..1600+ cleanly, soft right edge)
	var mid_z1 := _add_sprite(
		mid_layer,
		ENV_DIR + "mid_ruined_courtyard.png",
		Vector2(340.0, 56.0),
		0,
		true,
		false,
		Vector2(0.95, 0.84),
		Color(0.72, 0.78, 0.86, 0.96)
	)
	if mid_z1 != null:
		var sm1 := ShaderMaterial.new()
		sm1.shader = EDGE_FADE_SHADER
		sm1.set_shader_parameter("fade_left", 0.0)
		sm1.set_shader_parameter("fade_right", 0.10)
		mid_z1.material = sm1
	# Zone 2 Ruined Corridor Wall (soft edges dissolve cleanly into misty valley!)
	var mid_z2 := _add_sprite(
		mid_layer,
		ENV_DIR + "mid_corridor_wall.png",
		Vector2(980.0, 48.0),
		1,
		true,
		false,
		Vector2(1.02, 0.88),
		Color(0.68, 0.74, 0.82, 0.96)
	)
	if mid_z2 != null:
		var sm2 := ShaderMaterial.new()
		sm2.shader = EDGE_FADE_SHADER
		sm2.set_shader_parameter("fade_left", 0.06)
		sm2.set_shader_parameter("fade_right", 0.16)
		mid_z2.material = sm2
	# Zone 4 Grand Burning Hall Interior
	_add_sprite(
		mid_layer,
		ENV_DIR + "mid_hall_interior.png",
		Vector2(2070.0, 68.0),
		2,
		true,
		false,
		Vector2(0.94, 0.86),
		Color(0.88, 0.76, 0.72, 0.98)
	)
	refs["parallax_midground"] = mid_layer

	# --- LAYER 6: Near-Back Shadowed Intermediate Props (0.72x / 0.30y) ---
	var near_back := Node2D.new()
	near_back.name = "ParallaxNearBack"
	near_back.z_index = -12
	level_root.add_child(near_back)
	var nb_cool := Color(0.48, 0.56, 0.66, 0.88)
	var nb_warm := Color(0.56, 0.46, 0.46, 0.88)
	# Zone 1
	_add_sprite(near_back, ENV_DIR + "prop_z1_pillar_base.png", Vector2(160.0, 42.0), 0, true, false, Vector2(0.92, 0.92), nb_cool)
	_add_sprite(near_back, ENV_DIR + "prop_z1_fence.png", Vector2(430.0, 42.0), 0, true, false, Vector2(0.85, 0.85), nb_cool)
	_add_sprite(near_back, ENV_DIR + "prop_collapsed_corridor.png", Vector2(760.0, 42.0), 0, true, true, Vector2(0.70, 0.70), nb_cool)
	_add_sprite(near_back, ENV_DIR + "prop_stone_column.png", Vector2(1040.0, 42.0), 0, true, false, Vector2(1.25, 1.25), nb_cool)
	# Zone 2
	_add_sprite(near_back, ENV_DIR + "prop_z2_pavilion.png", Vector2(1360.0, 42.0), 0, true, false, Vector2(0.82, 0.82), nb_cool)
	_add_sprite(near_back, ENV_DIR + "prop_stone_column.png", Vector2(1620.0, 42.0), 0, true, false, Vector2(1.30, 1.30), nb_cool)
	_add_sprite(near_back, ENV_DIR + "prop_z2_pavilion.png", Vector2(1880.0, 42.0), 0, true, true, Vector2(0.78, 0.78), nb_cool)
	# Zone 3 Bridge chasm piers peeking behind bridge
	_add_sprite(near_back, ENV_DIR + "prop_stone_column.png", Vector2(2220.0, 95.0), 0, true, false, Vector2(1.35, 1.35), nb_cool)
	_add_sprite(near_back, ENV_DIR + "prop_stone_column.png", Vector2(2560.0, 95.0), 0, true, false, Vector2(1.35, 1.35), nb_cool)
	# Zone 4 Hall inner columns
	_add_sprite(near_back, ENV_DIR + "prop_stone_column.png", Vector2(2960.0, 56.0), 0, true, false, Vector2(1.40, 1.40), nb_warm)
	_add_sprite(near_back, ENV_DIR + "prop_stone_column.png", Vector2(3480.0, 56.0), 0, true, false, Vector2(1.40, 1.40), nb_warm)
	refs["parallax_near_back"] = near_back

	# --- Low Silhouette-Separator Mist Veil (camera-locked, pops protagonist against ruins) ---
	var mist_near_tex := _make_vertical_gradient_tex(
		PackedFloat32Array([0.0, 0.5, 1.0]),
		PackedColorArray([
			Color(0.38, 0.50, 0.62, 0.0),
			Color(0.38, 0.50, 0.62, 0.22),
			Color(0.38, 0.50, 0.62, 0.0),
		]),
		128,
		64
	)
	var mist_near := Sprite2D.new()
	mist_near.name = "MistVeilNear"
	mist_near.texture = mist_near_tex
	mist_near.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	mist_near.centered = true
	mist_near.scale = Vector2(9.0, 2.2)
	mist_near.z_index = -10
	mist_near.light_mask = 0
	level_root.add_child(mist_near)
	refs["mist_veil_near"] = mist_near

	# --- Playable Ground, Steps, Bridge & Narrative Landmarks (1.0x) ---
	var env_root := Node2D.new()
	env_root.name = "EnvironmentArt"
	level_root.add_child(env_root)

	# Ground paving extended beneath steps so no dark vertical masonry notch appears
	_tile_ground_strip(env_root, ENV_DIR + "ground_bluestone.png", -260.0, 1620.0, 0.0, -4)
	_tile_ground_strip(env_root, ENV_DIR + "ground_bluestone.png", 1596.0, 2920.0, -8.0, -4)
	_tile_ground_strip(env_root, ENV_DIR + "ground_bluestone.png", 3800.0, 5480.0, -16.0, -4)

	# Zone 3 Ancient Stone Bridge (roadway deck sits at image y=72 -> flush with physics surface y=-16!)
	var b_tex := _load_tex(ENV_DIR + "bridge_ancient_stone.png")
	if b_tex != null:
		var b_spr := _add_sprite(env_root, ENV_DIR + "bridge_ancient_stone.png", Vector2(3350.0, -16.0), -3, false, false, Vector2(1.02, 1.12))
		if b_spr != null:
			b_spr.name = "BridgeAncientStone"
			b_spr.centered = false
			b_spr.offset = Vector2(-b_tex.get_width() * 0.5, -72.0)

	# Bluestone steps over Slope1 (1560..1600, y=0->-8) & Slope2 (2860..2900, y=-8->-16)
	_add_sprite(env_root, ENV_DIR + "step_up_right.png", Vector2(1580.0, 24.0), -2, true)
	_add_sprite(env_root, ENV_DIR + "step_up_right.png", Vector2(2880.0, 16.0), -2, true)

	# Zone 1 Landmarks (Outer Gate Courtyard, y=0)
	_add_sprite(env_root, ENV_DIR + "prop_z1_pillar_base.png", Vector2(170.0, 0.0), -6)
	_add_sprite(env_root, ENV_DIR + "prop_z1_plaque.png", Vector2(236.0, 2.0), -5)
	_add_sprite(env_root, ENV_DIR + "prop_z1_pillar_base.png", Vector2(316.0, 0.0), -6, true, true)
	_add_sprite(env_root, ENV_DIR + "prop_z1_fence.png", Vector2(468.0, 0.0), -7)
	_add_sprite(env_root, ENV_DIR + "prop_z1_lantern.png", Vector2(675.0, 0.0), -6)
	_add_sprite(env_root, ENV_DIR + "prop_z1_fence.png", Vector2(1070.0, 0.0), -7, true, true)
	_add_sprite(env_root, ENV_DIR + "prop_z1_lantern.png", Vector2(1380.0, 0.0), -6, true, true)

	# Zone 2 Landmarks (Collapsed Training Corridor, y=-8)
	_add_sprite(env_root, ENV_DIR + "prop_collapsed_corridor.png", Vector2(1775.0, -8.0), -7)
	_add_sprite(env_root, ENV_DIR + "prop_z2_stele.png", Vector2(1870.0, -8.0), -6)
	_add_sprite(env_root, ENV_DIR + "prop_z2_blades_1.png", Vector2(1920.0, -8.0), -5)
	_add_sprite(env_root, ENV_DIR + "prop_z2_blades_2.png", Vector2(1962.0, -8.0), -5)
	_add_sprite(env_root, ENV_DIR + "prop_z2_blades_3.png", Vector2(2002.0, -8.0), -5)
	_add_sprite(env_root, ENV_DIR + "prop_z2_pavilion.png", Vector2(2235.0, -8.0), -7)
	_add_sprite(env_root, ENV_DIR + "prop_z2_dais.png", Vector2(2430.0, -8.0), -6)
	_add_sprite(env_root, ENV_DIR + "prop_collapsed_corridor.png", Vector2(2675.0, -8.0), -7, true, true)

	# Zone 3 Bridge Columns & flanking Stone Lions (bridge_ancient_stone.png provides built-in balustrades)
	_add_sprite(env_root, ENV_DIR + "prop_stone_lion.png", Vector2(2925.0, -16.0), -6)
	_add_sprite(env_root, ENV_DIR + "prop_stone_column.png", Vector2(3250.0, -16.0), -6)
	_add_sprite(env_root, ENV_DIR + "prop_stone_column.png", Vector2(3580.0, -16.0), -6)
	_add_sprite(env_root, ENV_DIR + "prop_stone_lion.png", Vector2(3775.0, -16.0), -6, true, true)

	# Zone 4 Furnace Hall (Boss Arena, y=-16)
	_add_sprite(env_root, ENV_DIR + "prop_stone_column.png", Vector2(4040.0, -16.0), -7)
	_add_sprite(env_root, ENV_DIR + "prop_stone_lion.png", Vector2(4210.0, -16.0), -6)
	_add_sprite(env_root, ENV_DIR + "prop_sword_furnace.png", Vector2(4560.0, -16.0), -7, true, false, Vector2(1.08, 1.08))
	var furnace_fire := _add_anim_strip(env_root, ENV_DIR + "prop_furnace_fire.png", 8, 12.0, Vector2(4560.0, -34.0), -6, true, Vector2(1.55, 1.55), true, Color(1.0, 0.90, 0.72, 0.96))
	refs["furnace_fire"] = furnace_fire
	_add_sprite(env_root, ENV_DIR + "prop_stone_lion.png", Vector2(4900.0, -16.0), -6, true, true)
	_add_sprite(env_root, ENV_DIR + "prop_stone_column.png", Vector2(5030.0, -16.0), -7)

	# --- Warm Furnace PointLight2D ---
	var warm_tex := _make_radial_light_tex(Color(1.0, 0.56, 0.20, 1.0), Color(0.85, 0.18, 0.04, 0.0), 192)
	var f_light := PointLight2D.new()
	f_light.name = "FurnacePointLight"
	f_light.texture = warm_tex
	f_light.position = Vector2(4560.0, -98.0)
	f_light.energy = 1.65
	f_light.texture_scale = 3.8
	env_root.add_child(f_light)
	refs["furnace_light"] = f_light

	# --- Ground Details, Charcoal Braziers & Puddle Rain Splashes ---
	var detail_placements := [
		["detail_puddle_2.png", 260.0, 0.0, -2, true],
		["detail_tiles_1.png", 390.0, 0.0, -2, false],
		["detail_puddle_3.png", 610.0, 0.0, -2, true],
		["detail_ash_2.png", 760.0, 0.0, -2, false],
		["detail_fallen_blade_1.png", 860.0, 0.0, -2, false],
		["detail_puddle_1.png", 1160.0, 0.0, -2, true],
		["detail_tiles_2.png", 1320.0, 0.0, -2, false],
		["detail_puddle_2.png", 1480.0, 0.0, -2, true],
		["detail_fallen_blade_2.png", 1740.0, -8.0, -2, false],
		["detail_tiles_3.png", 1910.0, -8.0, -2, false],
		["detail_ash_3.png", 2090.0, -8.0, -2, false],
		["detail_puddle_3.png", 2260.0, -8.0, -2, true],
		["detail_fallen_blade_1.png", 2520.0, -8.0, -2, false],
		["detail_puddle_1.png", 2720.0, -8.0, -2, true],
		["detail_puddle_2.png", 3090.0, -16.0, -2, true],
		["detail_tiles_1.png", 3320.0, -16.0, -2, false],
		["detail_puddle_3.png", 3610.0, -16.0, -2, true],
		["detail_ash_3.png", 4180.0, -16.0, -2, false],
		["detail_fallen_blade_2.png", 4350.0, -16.0, -2, false],
		["detail_ash_2.png", 4760.0, -16.0, -2, false],
		["detail_puddle_2.png", 4950.0, -16.0, -2, true],
	]
	for item in detail_placements:
		var dx: float = item[1]
		var dy: float = item[2]
		_add_sprite(env_root, ENV_DIR + str(item[0]), Vector2(dx, dy + 6.0), int(item[3]), true)
		if bool(item[4]):
			var splash := _add_anim_strip(env_root, VFX_DIR + "vfx_rain_splash.png", 8, randf_range(10.0, 14.0), Vector2(dx + randf_range(-12.0, 12.0), dy + 1.0), 3, true, Vector2(0.55, 0.50), true, Color(0.75, 0.90, 1.0, 0.45))
			if splash != null:
				splash.frame = randi() % 8

	# Glowing smoldering charcoal embers along the path + subtle flickering warm lights
	var ember_positions := [
		Vector2(340.0, 2.0),
		Vector2(1290.0, 2.0),
		Vector2(1980.0, -6.0),
		Vector2(2690.0, -6.0),
		Vector2(4110.0, -14.0),
		Vector2(4920.0, -14.0),
	]
	var brazier_tex := _make_radial_light_tex(Color(1.0, 0.48, 0.14, 1.0), Color(0.85, 0.16, 0.04, 0.0), 96)
	for ep in ember_positions:
		_add_anim_strip(env_root, ENV_DIR + "prop_charcoal_embers.png", 8, randf_range(7.0, 10.0), ep, -1, true, Vector2(0.72, 0.72), true)
		var bl := PointLight2D.new()
		bl.texture = brazier_tex
		bl.position = ep + Vector2(0.0, -14.0)
		bl.energy = 0.78
		bl.texture_scale = 1.65
		env_root.add_child(bl)
		(refs["brazier_lights"] as Array).append(bl)

	# --- LAYER 7: Foreground Silhouettes (1.32x / 0.38y, no floating clipped eaves!) ---
	var fg_layer := Node2D.new()
	fg_layer.name = "ParallaxForeground"
	fg_layer.z_index = 25
	level_root.add_child(fg_layer)

	var fg_tint := Color(0.72, 0.78, 0.86, 0.96)
	var chain_tint := Color(0.76, 0.72, 0.74, 0.92)

	# Zone 1 far-left framing eave (flat left edge stays permanently offscreen past camera.limit_left = 0)
	_add_sprite(fg_layer, ENV_DIR + "fg_eaves_left.png", Vector2(180.0, -78.0), 0, true, false, Vector2(0.86, 0.86), fg_tint)

	# Freestanding foreground broken pillars (anchored well below viewport bottom!)
	_add_sprite(fg_layer, ENV_DIR + "fg_pillar_1.png", Vector2(132.0, 245.0), 1, true, false, Vector2(0.76, 0.72), fg_tint)
	_add_sprite(fg_layer, ENV_DIR + "fg_pillar_2.png", Vector2(FG_SX * 1520.0, 275.0), 1, true, false, Vector2(0.86, 0.72), fg_tint)

	# Zone 3 Bridge sweeping foreground columns (bottoms strictly past bottom of 2.65x view)
	_add_sprite(fg_layer, ENV_DIR + "fg_pillar_1.png", Vector2(FG_SX * 3020.0, 228.0), 1, true, false, Vector2(0.95, 1.05), fg_tint)
	_add_sprite(fg_layer, ENV_DIR + "fg_pillar_2.png", Vector2(FG_SX * 3270.0, 228.0), 1, true, false, Vector2(0.92, 1.15), fg_tint)
	_add_sprite(fg_layer, ENV_DIR + "fg_pillar_1.png", Vector2(FG_SX * 3530.0, 228.0), 1, true, true, Vector2(0.88, 1.05), fg_tint)
	_add_sprite(fg_layer, ENV_DIR + "fg_pillar_2.png", Vector2(FG_SX * 3760.0, 228.0), 1, true, true, Vector2(0.95, 1.10), fg_tint)

	# Zone 4 hanging iron chains anchored strictly above the top of the viewport
	for ch_info in [
		["fg_chain_1.png", FG_SX * 3970.0, false, Vector2(0.85, 0.85)],
		["fg_chain_2.png", FG_SX * 4080.0, false, Vector2(0.82, 0.82)],
		["fg_chain_3.png", FG_SX * 4960.0, false, Vector2(0.90, 0.90)],
		["fg_chain_1.png", FG_SX * 5060.0, true, Vector2(0.85, 0.85)],
	]:
		var ch_spr := _add_sprite(fg_layer, ENV_DIR + str(ch_info[0]), Vector2(float(ch_info[1]), -215.0), 1, false, bool(ch_info[2]), ch_info[3] as Vector2, chain_tint)
		if ch_spr != null:
			ch_spr.centered = false
	refs["parallax_foreground"] = fg_layer

	# --- Particles attached directly to MainCamera so rain/mist always fill the screen ---
	var cam := level_root.get_node_or_null("MainCamera") as Camera2D
	if cam != null:
		refs["rain_far"] = _create_rain_emitter(cam, "RainFar", 95, -15, 0.20, 340.0, 8.0)
		refs["ambient_mist"] = _create_mist_emitter(cam, "AmbientMist", 18, -9)
		refs["rain_mid"] = _create_rain_emitter(cam, "RainMid", 120, -1, 0.34, 440.0, 10.0)
		refs["rain_front"] = _create_rain_emitter(cam, "RainFront", 140, 22, 0.56, 560.0, 15.0)
		refs["ambient_embers"] = _create_ember_emitter(cam, "AmbientEmbers", 38, 12)

	# --- Upgrade arena lock gate visuals with animated ember mist shader ---
	var gates_node := level_root.get_node_or_null("World/Gates")
	if gates_node != null:
		for g_idx in range(gates_node.get_child_count()):
			var gate := gates_node.get_child(g_idx)
			var vis := gate.get_node_or_null("MistVisual") as ColorRect
			if vis != null:
				vis.offset_left = -22.0
				vis.offset_right = 22.0
				var sm := ShaderMaterial.new()
				sm.shader = EMBER_GATE_SHADER
				sm.set_shader_parameter("time_offset", float(g_idx) * 1.7)
				sm.set_shader_parameter("tint_color", Color(0.88, 0.20, 0.12, 0.72))
				vis.material = sm

	return refs


static func update_parallax(refs: Dictionary, cam_pos: Vector2, elapsed: float) -> void:
	var sky_layer := refs.get("parallax_sky", null) as Node2D
	if sky_layer != null:
		var sky_phase := fposmod(cam_pos.x * SKY_SX, SKY_TILE_W)
		sky_layer.position = Vector2(cam_pos.x - sky_phase, cam_pos.y * (1.0 - SKY_SY))

	var cloud_layer := refs.get("parallax_clouds", null) as Node2D
	if cloud_layer != null:
		var cloud_phase := fposmod(cam_pos.x * CLOUD_SX + CLOUD_DRIFT_SPEED * elapsed, CLOUD_TILE_W)
		cloud_layer.position = Vector2(cam_pos.x - cloud_phase, cam_pos.y * (1.0 - CLOUD_SY))

	var cloud_t := clampf((cam_pos.x - 3200.0) / 1200.0, 0.0, 1.0)
	var cloud_alpha := lerpf(0.34, 0.52, cloud_t)
	var cloud_sprites := refs.get("cloud_sprites", []) as Array
	for cs in cloud_sprites:
		var spr := cs as Sprite2D
		if spr != null:
			spr.modulate.a = cloud_alpha

	var far_valley := refs.get("parallax_far_valley", null) as Node2D
	if far_valley != null:
		far_valley.position = Vector2(cam_pos.x * (1.0 - FAR_VALLEY_SX), cam_pos.y * (1.0 - FAR_VALLEY_SY))

	var haze_t := clampf((cam_pos.x - 3600.0) / 700.0, 0.0, 1.0)
	var mist_far := refs.get("mist_veil_far", null) as Sprite2D
	if mist_far != null:
		mist_far.position = cam_pos
		mist_far.modulate = Color(1.0, 1.0, 1.0, 1.0).lerp(Color(1.55, 0.72, 0.48, 0.95), haze_t)

	var mid_layer := refs.get("parallax_midground", null) as Node2D
	if mid_layer != null:
		mid_layer.position = Vector2(cam_pos.x * (1.0 - MID_SX), cam_pos.y * (1.0 - MID_SY))

	var near_back := refs.get("parallax_near_back", null) as Node2D
	if near_back != null:
		near_back.position = Vector2(cam_pos.x * (1.0 - NEAR_BACK_SX), cam_pos.y * (1.0 - NEAR_BACK_SY))

	var mist_near := refs.get("mist_veil_near", null) as Sprite2D
	if mist_near != null:
		mist_near.position = cam_pos + Vector2(0.0, 26.0)
		mist_near.modulate = Color(1.0, 1.0, 1.0, 1.0).lerp(Color(1.45, 0.78, 0.52, 0.85), haze_t)

	var fg_layer := refs.get("parallax_foreground", null) as Node2D
	if fg_layer != null:
		fg_layer.position = Vector2(cam_pos.x * (1.0 - FG_SX), cam_pos.y * (1.0 - FG_SY))


static func _create_rain_emitter(cam: Camera2D, node_name: String, amount: int, z_idx: int, alpha: float, speed: float, streak_len: float) -> GPUParticles2D:
	var p := GPUParticles2D.new()
	p.name = node_name
	p.amount = amount
	p.lifetime = 0.95
	p.preprocess = 1.0
	p.z_index = z_idx
	p.position = Vector2(80.0, -220.0)
	p.visibility_rect = Rect2(Vector2(-520.0, -120.0), Vector2(1040.0, 640.0))

	var img := Image.create(1, int(streak_len), false, Image.FORMAT_RGBA8)
	for y in range(int(streak_len)):
		var a := float(y) / maxf(streak_len - 1.0, 1.0)
		img.set_pixel(0, y, Color(0.76, 0.88, 0.96, alpha * a))
	p.texture = ImageTexture.create_from_image(img)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(460.0, 20.0, 0.0)
	pm.direction = Vector3(-0.26, 0.965, 0.0) # ~15 degree slant
	pm.spread = 2.0
	pm.initial_velocity_min = speed * 0.88
	pm.initial_velocity_max = speed * 1.12
	pm.gravity = Vector3.ZERO
	pm.particle_flag_align_y = true
	p.process_material = pm
	cam.add_child(p)
	return p


static func _create_mist_emitter(cam: Camera2D, node_name: String, amount: int, z_idx: int) -> GPUParticles2D:
	var p := GPUParticles2D.new()
	p.name = node_name
	p.amount = amount
	p.lifetime = 6.5
	p.preprocess = 4.0
	p.z_index = z_idx
	p.position = Vector2(180.0, 24.0)
	p.visibility_rect = Rect2(Vector2(-680.0, -180.0), Vector2(1200.0, 320.0))
	p.texture = _make_soft_fog_tex(48, 24)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(360.0, 56.0, 0.0)
	pm.direction = Vector3(-1.0, 0.0, 0.0)
	pm.spread = 6.0
	pm.initial_velocity_min = 16.0
	pm.initial_velocity_max = 32.0
	pm.gravity = Vector3.ZERO
	pm.scale_min = 2.0
	pm.scale_max = 3.8

	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.7, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 0.0),
		Color(1.0, 1.0, 1.0, 0.11),
		Color(1.0, 1.0, 1.0, 0.09),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var grad_tex := GradientTexture1D.new()
	grad_tex.gradient = grad
	pm.color_ramp = grad_tex
	p.process_material = pm
	cam.add_child(p)
	return p


static func _create_ember_emitter(cam: Camera2D, node_name: String, amount: int, z_idx: int) -> GPUParticles2D:
	var p := GPUParticles2D.new()
	p.name = node_name
	p.amount = amount
	p.lifetime = 2.6
	p.preprocess = 1.5
	p.z_index = z_idx
	p.position = Vector2(0.0, 100.0)
	p.visibility_rect = Rect2(Vector2(-480.0, -340.0), Vector2(960.0, 420.0))

	var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 0.56, 0.18, 0.95))
	p.texture = ImageTexture.create_from_image(img)
	p.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var pm := ParticleProcessMaterial.new()
	pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	pm.emission_box_extents = Vector3(420.0, 60.0, 0.0)
	pm.direction = Vector3(-0.45, -0.90, 0.0)
	pm.spread = 28.0
	pm.initial_velocity_min = 24.0
	pm.initial_velocity_max = 62.0
	pm.gravity = Vector3(-18.0, -14.0, 0.0)
	pm.scale_min = 0.6
	pm.scale_max = 1.35

	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(1.0, 0.72, 0.24, 0.0), Color(1.0, 0.48, 0.14, 0.92), Color(0.85, 0.18, 0.08, 0.0)])
	var grad_tex := GradientTexture1D.new()
	grad_tex.gradient = grad
	pm.color_ramp = grad_tex
	p.process_material = pm
	cam.add_child(p)
	return p
