class_name SparringDummy
extends CharacterBody2D

enum DummyState {
	IDLE,
	WINDUP_PLATINUM,
	ATTACK_PLATINUM,
	WINDUP_CRIMSON,
	ATTACK_CRIMSON,
	RECOVERY,
	STAGGERED,
	EXECUTED,
	DEAD,
}

const FRAME := 1.0 / 60.0
const GRAVITY := 1050.0
const MAX_HP := 120
const MAX_POSTURE := 80

@onready var hitbox: Hitbox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox

var state: DummyState = DummyState.IDLE
var facing: float = -1.0
var hp: int = MAX_HP
var posture: int = MAX_POSTURE
var hitstop_timer: float = 0.0
var flash_timer: float = 0.0

var _state_frames: int = 0
var _idle_timer: float = 1.4
var _next_is_crimson: bool = false
var _spawn_pos: Vector2 = Vector2.ZERO
var _respawn_timer: float = 0.0


func _ready() -> void:
	add_to_group("enemies")
	_spawn_pos = global_position
	hurtbox.owner_actor = self
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)


func apply_hitstop(frames: int) -> void:
	hitstop_timer = maxf(hitstop_timer, float(frames) * FRAME)


func can_be_executed() -> bool:
	return state == DummyState.STAGGERED or (hp > 0 and hp <= 25 and state != DummyState.EXECUTED and state != DummyState.DEAD)


func is_parryable_attack_imminent(player: Node2D, max_dist: float) -> bool:
	if absf(player.global_position.x - global_position.x) > max_dist:
		return false
	if state == DummyState.WINDUP_PLATINUM and _state_frames >= 22:
		return true
	if state == DummyState.ATTACK_PLATINUM:
		return true
	return false


func is_perfect_dodge_window(player: Node2D, max_dist: float) -> bool:
	if absf(player.global_position.x - global_position.x) > max_dist:
		return false
	# Within 7 frames before hit or during active frames
	if state == DummyState.WINDUP_CRIMSON and _state_frames >= 29:
		return true
	if state == DummyState.ATTACK_CRIMSON:
		return true
	if state == DummyState.WINDUP_PLATINUM and _state_frames >= 23:
		return true
	if state == DummyState.ATTACK_PLATINUM:
		return true
	return false


func on_parried(player: Node2D, hitstop_frames: int) -> void:
	hitbox.deactivate()
	apply_hitstop(hitstop_frames)
	flash_timer = 0.08
	posture = maxi(0, posture - 45)
	velocity.x = signf(global_position.x - player.global_position.x) * 85.0
	state = DummyState.STAGGERED
	_state_frames = 0


func begin_executed(_player: Node2D) -> void:
	hitbox.deactivate()
	hurtbox.invulnerable = true
	state = DummyState.EXECUTED
	velocity = Vector2.ZERO


func finish_executed() -> void:
	hp = 0
	posture = 0
	flash_timer = 0.12
	state = DummyState.DEAD
	_respawn_timer = 1.8


func force_attack(crimson: bool) -> void:
	if state == DummyState.EXECUTED or state == DummyState.DEAD:
		return
	_face_player()
	hitbox.deactivate()
	_state_frames = 0
	if crimson:
		state = DummyState.WINDUP_CRIMSON
		VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 12.0, -44.0), true)
	else:
		state = DummyState.WINDUP_PLATINUM
		VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 12.0, -34.0), false)


func force_posture_break() -> void:
	if state == DummyState.EXECUTED or state == DummyState.DEAD:
		return
	hitbox.deactivate()
	posture = 0
	state = DummyState.STAGGERED
	_state_frames = 0


func reset_dummy() -> void:
	hitbox.deactivate()
	hurtbox.invulnerable = false
	global_position = _spawn_pos
	velocity = Vector2.ZERO
	hp = MAX_HP
	posture = MAX_POSTURE
	state = DummyState.IDLE
	_idle_timer = 1.2
	_state_frames = 0


func _physics_process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	if flash_timer > 0.0:
		flash_timer = maxf(0.0, flash_timer - real_delta)

	if hitstop_timer > 0.0:
		hitstop_timer -= real_delta
		queue_redraw()
		return

	if not is_on_floor():
		velocity.y += GRAVITY * delta

	match state:
		DummyState.IDLE:
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			_face_player()
			_idle_timer -= delta
			if _idle_timer <= 0.0:
				force_attack(_next_is_crimson)
				_next_is_crimson = not _next_is_crimson
		DummyState.WINDUP_PLATINUM:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 30:
				state = DummyState.ATTACK_PLATINUM
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.PLATINUM, 18, Vector2(95.0 * facing, 0.0))
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(14.0 * facing, -24.0), facing, 38.0, Color(0.95, 0.98, 1.0, 0.95), 0.14, false)
		DummyState.ATTACK_PLATINUM:
			_state_frames += 1
			velocity.x = facing * 90.0 if _state_frames <= 3 else move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 6:
				hitbox.deactivate()
				state = DummyState.RECOVERY
				_state_frames = 0
		DummyState.WINDUP_CRIMSON:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames == 14 and is_on_floor():
				velocity.y = -180.0
				velocity.x = facing * 95.0
			if _state_frames >= 36:
				state = DummyState.ATTACK_CRIMSON
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.CRIMSON, 28, Vector2(150.0 * facing, -35.0))
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(18.0 * facing, -20.0), facing, 46.0, Color(1.0, 0.2, 0.18, 0.98), 0.16, false)
				VfxSpawner.spawn_ground_dust(get_parent(), global_position, facing)
		DummyState.ATTACK_CRIMSON:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
			if _state_frames >= 7:
				hitbox.deactivate()
				state = DummyState.RECOVERY
				_state_frames = 0
		DummyState.RECOVERY:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 38:
				state = DummyState.IDLE
				_idle_timer = 1.25
		DummyState.STAGGERED:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			if _state_frames >= 135:
				posture = MAX_POSTURE
				state = DummyState.IDLE
				_idle_timer = 1.0
		DummyState.EXECUTED:
			velocity = Vector2.ZERO
		DummyState.DEAD:
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			_respawn_timer -= real_delta
			if _respawn_timer <= 0.0:
				reset_dummy()

	move_and_slide()
	queue_redraw()


func _launch_hitbox(telegraph: AttackData.TelegraphType, dmg: int, kb: Vector2) -> void:
	var data := AttackData.new()
	data.attacker = self
	data.direction = facing
	data.damage = dmg
	data.knockback = kb
	data.telegraph = telegraph
	hitbox.position = Vector2(30.0 * facing, -22.0)
	(hitbox_shape.shape as RectangleShape2D).size = Vector2(46.0, 38.0)
	hitbox.activate(data)


func _on_hurtbox_hit_received(data: AttackData) -> void:
	if state == DummyState.DEAD or state == DummyState.EXECUTED:
		return
	hp = maxi(1, hp - data.damage)
	posture = maxi(0, posture - data.posture_damage)
	apply_hitstop(data.hitstop_frames)
	flash_timer = 2.0 * FRAME if data.is_finisher or data.is_flame else 1.0 * FRAME
	velocity.x = data.knockback.x

	if posture <= 0 and state != DummyState.STAGGERED:
		hitbox.deactivate()
		state = DummyState.STAGGERED
		_state_frames = 0


func _face_player() -> void:
	var players := get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return
	var p: Node2D = players[0]
	var dx := p.global_position.x - global_position.x
	if absf(dx) > 4.0:
		facing = signf(dx)


func _draw() -> void:
	if state == DummyState.DEAD:
		# Fallen silhouette
		draw_rect(Rect2(Vector2(-24.0, -10.0), Vector2(48.0, 10.0)), Color(0.22, 0.14, 0.14, 0.7))
		return

	var is_flash := flash_timer > 0.0
	var body_col := Color(1.0, 1.0, 1.0, 1.0) if is_flash else Color(0.32, 0.18, 0.16, 1.0)
	if state == DummyState.STAGGERED and not is_flash:
		body_col = Color(0.45, 0.24, 0.18, 1.0)

	var h := 32.0 if state == DummyState.STAGGERED else 46.0
	draw_rect(Rect2(Vector2(-12.0, -h), Vector2(24.0, h)), body_col)
	# Glowing ember eye/core
	draw_rect(Rect2(Vector2(3.0 * facing - 3.0, -h + 8.0), Vector2(6.0, 4.0)), Color(1.0, 0.45, 0.15, 1.0))

	# Telegraph aura during windup
	if state == DummyState.WINDUP_PLATINUM:
		draw_arc(Vector2(facing * 12.0, -34.0), 10.0, 0.0, TAU, 16, Color(0.92, 0.97, 1.0, 0.95), 2.0)
	elif state == DummyState.WINDUP_CRIMSON:
		draw_arc(Vector2(facing * 12.0, -40.0), 12.0, 0.0, TAU, 16, Color(1.0, 0.18, 0.18, 0.98), 2.5)

	# Executable indicator (bright ember diamond above head)
	if can_be_executed():
		var cy := -h - 22.0
		draw_colored_polygon(PackedVector2Array([
			Vector2(0.0, cy - 6.0),
			Vector2(6.0, cy),
			Vector2(0.0, cy + 6.0),
			Vector2(-6.0, cy),
		]), Color(1.0, 0.35, 0.12, 1.0))

	# Compact HP & Posture bars above head
	var bar_w := 34.0
	var bar_x := -bar_w * 0.5
	var hp_y := -h - 12.0
	draw_rect(Rect2(Vector2(bar_x, hp_y), Vector2(bar_w, 3.0)), Color(0.1, 0.1, 0.12, 0.85))
	draw_rect(Rect2(Vector2(bar_x, hp_y), Vector2(bar_w * (float(hp) / float(MAX_HP)), 3.0)), Color(0.85, 0.22, 0.18, 1.0))
	var pos_y := hp_y + 4.0
	draw_rect(Rect2(Vector2(bar_x, pos_y), Vector2(bar_w, 2.5)), Color(0.1, 0.1, 0.12, 0.85))
	draw_rect(Rect2(Vector2(bar_x, pos_y), Vector2(bar_w * (float(posture) / float(MAX_POSTURE)), 2.5)), Color(0.95, 0.76, 0.28, 1.0))
