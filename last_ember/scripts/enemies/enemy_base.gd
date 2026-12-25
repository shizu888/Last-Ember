class_name EnemyBase
extends CharacterBody2D

signal enemy_died(enemy: EnemyBase)
signal stats_changed(enemy: EnemyBase)
signal posture_broken(enemy: EnemyBase)

const FRAME := 1.0 / 60.0
const GRAVITY := 1050.0
const HIT_FLASH_SHADER := preload("res://shaders/hit_flash.gdshader")
const EXEC_MARK_TEX := preload("res://assets/ui/icon_execute_mark.png")
const DUAL_FRAME_TEX := preload("res://assets/ui/enemy_dual_frame.png")

@export var display_name: String = ""
@export var max_hp: int = 60
@export var max_posture: int = 50
@export var move_speed: float = 100.0
@export var exec_damage: int = 9999
@export var body_height: float = 46.0
@export var body_width: float = 24.0
@export var is_elite: bool = false
@export var lock_executable_on_low_hp: bool = false
@export var starts_active: bool = false

@onready var hitbox: Hitbox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox
@onready var body_collision: CollisionShape2D = $CollisionShape2D
@onready var visual_root: Node2D = $VisualRoot

var facing: float = -1.0
var hp: int = 60
var posture: int = 50
var hitstop_timer: float = 0.0
var flash_timer: float = 0.0
var is_active: bool = false
var is_dead: bool = false
var is_staggered: bool = false
var is_executed: bool = false
var keep_corpse_visible: bool = false
var arena_min_x: float = 16.0
var arena_max_x: float = 5184.0

var sprite: AnimatedSprite2D = null
var _sprite_mat: ShaderMaterial = null
var _exec_mark: Sprite2D = null
var _spawn_pos: Vector2 = Vector2.ZERO
var _state_frames: int = 0
var _stagger_duration_frames: int = 120
var _death_fade_timer: float = 0.0
var _death_anim_started: bool = false


func _ready() -> void:
	floor_snap_length = 8.0
	_spawn_pos = global_position
	hp = max_hp
	posture = max_posture
	is_active = starts_active
	add_to_group("enemies")
	hurtbox.owner_actor = self
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)
	_build_exec_mark()
	_on_enemy_ready()
	stats_changed.emit(self)


func _on_enemy_ready() -> void:
	pass


func _build_exec_mark() -> void:
	_exec_mark = Sprite2D.new()
	_exec_mark.name = "ExecuteMark"
	_exec_mark.texture = EXEC_MARK_TEX
	_exec_mark.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_exec_mark.scale = Vector2(0.16, 0.16)
	_exec_mark.position = Vector2(0.0, -body_height * 0.56)
	_exec_mark.z_index = 12
	_exec_mark.visible = false
	add_child(_exec_mark)


func _setup_animated_sprite(sprite_dir: String, anim_specs: Array, cell_w: int, cell_h: int, foot_y: int, sprite_scale: float) -> void:
	var existing := visual_root.get_node_or_null("Sprite") as AnimatedSprite2D
	if existing != null:
		sprite = existing
	else:
		sprite = AnimatedSprite2D.new()
		sprite.name = "Sprite"
		visual_root.add_child(sprite)

	sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sprite.centered = false
	sprite.offset = Vector2(-float(cell_w) * 0.5, -float(foot_y))
	sprite.scale = Vector2(sprite_scale, sprite_scale)

	_sprite_mat = ShaderMaterial.new()
	_sprite_mat.shader = HIT_FLASH_SHADER
	_sprite_mat.set_shader_parameter("flash_amount", 0.0)
	_sprite_mat.set_shader_parameter("flash_color", Color(1.0, 1.0, 1.0, 1.0))
	_sprite_mat.set_shader_parameter("tint_color", Color(1.0, 1.0, 1.0, 1.0))
	sprite.material = _sprite_mat

	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	for spec in anim_specs:
		var anim_name: StringName = spec["name"]
		var filename: String = spec["file"]
		var count: int = spec["count"]
		var fps: float = spec.get("fps", 10.0)
		var loop: bool = spec.get("loop", false)
		var tex := load(sprite_dir + filename) as Texture2D
		if tex == null:
			push_warning("Missing enemy sprite: " + sprite_dir + filename)
			continue
		sf.add_animation(anim_name)
		sf.set_animation_speed(anim_name, fps)
		sf.set_animation_loop(anim_name, loop)
		for i in range(count):
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = Rect2(i * cell_w, 0, cell_w, cell_h)
			sf.add_frame(anim_name, atlas)

	sprite.sprite_frames = sf
	if sf.has_animation(&"idle"):
		sprite.play(&"idle")


func _set_sprite_frame(anim_name: StringName, frame_idx: int) -> void:
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(anim_name):
		return
	sprite.pause()
	sprite.animation = anim_name
	var max_f := maxi(0, sprite.sprite_frames.get_frame_count(anim_name) - 1)
	sprite.frame = clampi(frame_idx, 0, max_f)


func _play_sprite_loop(anim_name: StringName) -> void:
	if sprite == null or sprite.sprite_frames == null or not sprite.sprite_frames.has_animation(anim_name):
		return
	if sprite.animation != anim_name or not sprite.is_playing():
		sprite.play(anim_name)


func set_arena_bounds(min_x: float, max_x: float) -> void:
	arena_min_x = min_x
	arena_max_x = max_x


func set_active(active: bool) -> void:
	if is_dead:
		return
	is_active = active


func apply_hitstop(frames: int) -> void:
	hitstop_timer = maxf(hitstop_timer, float(frames) * FRAME)


func can_be_executed() -> bool:
	if is_dead or is_executed:
		return false
	if is_staggered:
		return true
	var low_hp_ratio := float(hp) / float(maxi(1, max_hp))
	return hp > 0 and low_hp_ratio <= 0.25 and not is_elite


func is_parryable_attack_imminent(_player: Node2D, _max_dist: float) -> bool:
	return false


func is_perfect_dodge_window(_player: Node2D, _max_dist: float) -> bool:
	return false


func on_parried(player: Node2D, hitstop_frames: int) -> void:
	if is_dead or is_executed:
		return
	hitbox.deactivate()
	apply_hitstop(hitstop_frames)
	flash_timer = 0.08
	posture = maxi(0, posture - 45)
	velocity.x = signf(global_position.x - player.global_position.x) * 85.0
	if posture <= 0:
		_enter_stagger(156 if is_elite else 130, true)
	else:
		_on_parried_not_broken()
	stats_changed.emit(self)


func _on_parried_not_broken() -> void:
	_enter_stagger(75, false)


func begin_executed(_player: Node2D) -> void:
	hitbox.deactivate()
	hurtbox.invulnerable = true
	is_executed = true
	is_staggered = false
	velocity = Vector2.ZERO
	_on_executed_start()


func _on_executed_start() -> void:
	pass


func finish_executed() -> void:
	flash_timer = 0.14
	is_executed = false
	hp = maxi(0, hp - exec_damage)
	stats_changed.emit(self)
	if hp <= 0:
		posture = 0
		_die()
	else:
		posture = max_posture
		hurtbox.invulnerable = false
		var p := _get_player()
		var away := 1.0 if p == null or global_position.x >= p.global_position.x else -1.0
		velocity.x = away * 120.0
		_on_survived_execution()
		stats_changed.emit(self)


func _on_survived_execution() -> void:
	pass


func reset_enemy() -> void:
	hitbox.deactivate()
	hurtbox.invulnerable = false
	hurtbox.monitorable = true
	body_collision.set_deferred("disabled", false)
	if not is_in_group("enemies"):
		add_to_group("enemies")
	global_position = _spawn_pos
	velocity = Vector2.ZERO
	hp = max_hp
	posture = max_posture
	is_dead = false
	is_staggered = false
	is_executed = false
	is_active = starts_active
	hitstop_timer = 0.0
	flash_timer = 0.0
	_state_frames = 0
	_death_fade_timer = 0.0
	_death_anim_started = false
	visible = true
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	if _exec_mark != null:
		_exec_mark.visible = false
	_on_enemy_reset()
	stats_changed.emit(self)
	queue_redraw()


func _on_enemy_reset() -> void:
	pass


func _physics_process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	if flash_timer > 0.0:
		flash_timer = maxf(0.0, flash_timer - real_delta)

	if visual_root != null:
		visual_root.scale.x = facing

	if is_dead:
		_death_fade_timer += real_delta
		_update_dead_animation()
		if _exec_mark != null:
			_exec_mark.visible = false
		if keep_corpse_visible:
			modulate.a = 1.0
			visible = true
		else:
			var fade := clampf(1.0 - (_death_fade_timer - 0.85) / 0.9, 0.0, 1.0)
			modulate.a = fade
			if fade <= 0.0:
				visible = false
		_update_enemy_shader()
		queue_redraw()
		return

	if hitstop_timer > 0.0:
		hitstop_timer -= real_delta
		_update_enemy_shader()
		queue_redraw()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	if is_executed:
		velocity = Vector2.ZERO
		if _exec_mark != null:
			_exec_mark.visible = false
		_update_enemy_shader()
		queue_redraw()
		return

	_step_ai(delta)
	move_and_slide()
	global_position.x = clampf(global_position.x, arena_min_x, arena_max_x)
	_update_enemy_animation()
	_update_enemy_shader()
	_update_exec_mark()
	queue_redraw()


func _step_ai(_delta: float) -> void:
	pass


func _update_enemy_animation() -> void:
	pass


func _update_dead_animation() -> void:
	if sprite == null or sprite.sprite_frames == null:
		return
	if sprite.sprite_frames.has_animation(&"death"):
		if not _death_anim_started:
			_death_anim_started = true
			sprite.play(&"death")


func _update_enemy_shader() -> void:
	if _sprite_mat == null:
		return
	if flash_timer > 0.0:
		_sprite_mat.set_shader_parameter("flash_amount", 1.0)
		_sprite_mat.set_shader_parameter("flash_color", Color(1.0, 1.0, 1.0, 1.0))
		_sprite_mat.set_shader_parameter("tint_color", Color(1.0, 1.0, 1.0, 1.0))
	elif is_staggered:
		var pulse := 0.14 + 0.10 * sin(Time.get_ticks_msec() * 0.016)
		_sprite_mat.set_shader_parameter("flash_amount", pulse)
		_sprite_mat.set_shader_parameter("flash_color", Color(1.0, 0.36, 0.16, 1.0))
		_sprite_mat.set_shader_parameter("tint_color", Color(1.05, 0.90, 0.85, 1.0))
	elif is_dead:
		_sprite_mat.set_shader_parameter("flash_amount", 0.0)
		_sprite_mat.set_shader_parameter("tint_color", Color(0.65, 0.62, 0.66, 1.0))
	else:
		_sprite_mat.set_shader_parameter("flash_amount", 0.0)
		_sprite_mat.set_shader_parameter("tint_color", Color(1.0, 1.0, 1.0, 1.0))


func _update_exec_mark() -> void:
	if _exec_mark == null:
		return
	var show_mark := can_be_executed()
	_exec_mark.visible = show_mark
	if show_mark:
		var pulse := 1.0 + 0.16 * sin(Time.get_ticks_msec() * 0.015)
		_exec_mark.scale = Vector2(0.18 * pulse, 0.18 * pulse)
		_exec_mark.position = Vector2(0.0, -body_height * 0.54)


func _enter_stagger(duration_frames: int, from_posture_break: bool = false) -> void:
	hitbox.deactivate()
	is_staggered = true
	_state_frames = 0
	_stagger_duration_frames = duration_frames
	if from_posture_break:
		AudioManager.play_sfx(&"parry_ring", -2.0, 0.88)
		posture_broken.emit(self)
	_on_enter_stagger()


func _on_enter_stagger() -> void:
	pass


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	is_active = false
	is_staggered = false
	is_executed = false
	hitbox.deactivate()
	hurtbox.invulnerable = true
	hurtbox.set_deferred("monitorable", false)
	body_collision.set_deferred("disabled", true)
	if is_in_group("enemies"):
		remove_from_group("enemies")
	velocity = Vector2.ZERO
	_death_fade_timer = 0.0
	_death_anim_started = false
	if not keep_corpse_visible:
		AudioManager.play_sfx(&"body_fall")
	VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(0.0, -body_height * 0.45), Vector2.UP, 12, Color(0.85, 0.34, 0.16, 0.9), 120.0)
	enemy_died.emit(self)
	stats_changed.emit(self)


func _on_hurtbox_hit_received(data: AttackData) -> void:
	if is_dead or is_executed:
		return
	var min_hp := 1 if lock_executable_on_low_hp else 0
	hp = maxi(min_hp, hp - data.damage)
	posture = maxi(0, posture - data.posture_damage)
	apply_hitstop(data.hitstop_frames)
	flash_timer = 2.0 * FRAME if data.is_finisher or data.is_flame else 1.0 * FRAME
	if not is_elite or data.is_finisher:
		velocity.x = data.knockback.x * (0.45 if is_elite else 1.0)
	stats_changed.emit(self)

	if hp <= 0:
		_die()
		return

	if lock_executable_on_low_hp and hp <= 1 and not is_staggered:
		_enter_stagger(240, true)
		return

	if posture <= 0 and not is_staggered:
		_enter_stagger(156 if is_elite else 130, true)


func _launch_hitbox(telegraph: AttackData.TelegraphType, dmg: int, kb: Vector2, offset: Vector2, size: Vector2, attack_name: String = "") -> void:
	var data := AttackData.new()
	data.attacker = self
	data.attack_name = attack_name
	data.direction = facing
	data.damage = dmg
	data.knockback = kb
	data.telegraph = telegraph
	hitbox.position = Vector2(offset.x * facing, offset.y)
	(hitbox_shape.shape as RectangleShape2D).size = size
	hitbox.activate(data)


func _get_player() -> Node2D:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	return players[0] as Node2D


func _get_player_dx() -> float:
	var p := _get_player()
	if p == null:
		return 9999.0
	return p.global_position.x - global_position.x


func _face_player() -> void:
	var dx := _get_player_dx()
	if absf(dx) > 4.0 and absf(dx) < 9000.0:
		facing = signf(dx)


func _draw_bars_and_diamond(h: float) -> void:
	if is_dead:
		return
	var show_bars := hp < max_hp or posture < max_posture or is_staggered
	if not show_bars or is_elite:
		return
	var bar_w := 34.0
	var bar_x := -bar_w * 0.5
	var hp_y := -h - 14.0
	# Backing + HP fill + Posture fill + U02 minimal iron dual frame
	draw_rect(Rect2(Vector2(bar_x, hp_y), Vector2(bar_w, 3.0)), Color(0.08, 0.08, 0.10, 0.85))
	draw_rect(Rect2(Vector2(bar_x, hp_y), Vector2(bar_w * (float(hp) / float(maxi(1, max_hp))), 3.0)), Color(0.84, 0.22, 0.18, 1.0))
	var pos_y := hp_y + 3.5
	draw_rect(Rect2(Vector2(bar_x, pos_y), Vector2(bar_w, 2.0)), Color(0.08, 0.08, 0.10, 0.85))
	draw_rect(Rect2(Vector2(bar_x, pos_y), Vector2(bar_w * (float(posture) / float(maxi(1, max_posture))), 2.0)), Color(0.95, 0.78, 0.34, 1.0))
	if DUAL_FRAME_TEX != null:
		draw_texture_rect(DUAL_FRAME_TEX, Rect2(Vector2(bar_x - 2.0, hp_y - 1.5), Vector2(bar_w + 4.0, 8.5)), false)
