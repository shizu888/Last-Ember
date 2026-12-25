class_name HalberdGuard
extends EnemyBase

enum AiState {
	IDLE,
	CHASE,
	WINDUP_THRUST,
	ATTACK_THRUST,
	WINDUP_LEAP,
	ATTACK_LEAP,
	RECOVERY,
	STAGGERED,
}

const SPRITE_DIR := "res://assets/sprites/enemies/halberd_guard/"

var ai_state: AiState = AiState.IDLE
var _cooldown_timer: float = 0.8
var _next_is_crimson: bool = true


func _on_enemy_ready() -> void:
	max_hp = 85
	max_posture = 65
	move_speed = 85.0
	body_width = 28.0
	body_height = 52.0
	hp = max_hp
	posture = max_posture
	_setup_animated_sprite(SPRITE_DIR, [
		{"name": &"idle", "file": "guard_idle.png", "count": 8, "fps": 7.0, "loop": true},
		{"name": &"walk", "file": "guard_walk.png", "count": 8, "fps": 9.5, "loop": true},
		{"name": &"thrust", "file": "guard_thrust.png", "count": 8, "fps": 14.0, "loop": false},
		{"name": &"leap_slam", "file": "guard_leap_slam.png", "count": 8, "fps": 12.0, "loop": false},
		{"name": &"death", "file": "guard_death.png", "count": 8, "fps": 10.0, "loop": false},
	], 176, 112, 106, 0.65)


func _on_enemy_reset() -> void:
	ai_state = AiState.IDLE
	_cooldown_timer = 0.8
	_next_is_crimson = true
	_play_sprite_loop(&"idle")


func _on_enter_stagger() -> void:
	ai_state = AiState.STAGGERED


func is_parryable_attack_imminent(player: Node2D, max_dist: float) -> bool:
	if is_dead or is_executed or absf(player.global_position.x - global_position.x) > max_dist + 12.0:
		return false
	return (ai_state == AiState.WINDUP_THRUST and _state_frames >= 10) or ai_state == AiState.ATTACK_THRUST


func is_perfect_dodge_window(player: Node2D, max_dist: float) -> bool:
	if is_dead or is_executed or absf(player.global_position.x - global_position.x) > max_dist + 14.0:
		return false
	if ai_state == AiState.WINDUP_LEAP and _state_frames >= 22:
		return true
	if ai_state == AiState.ATTACK_LEAP:
		return true
	if ai_state == AiState.WINDUP_THRUST and _state_frames >= 14:
		return true
	if ai_state == AiState.ATTACK_THRUST:
		return true
	return false


func _step_ai(delta: float) -> void:
	if not is_active:
		velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
		return

	var dist := absf(_get_player_dx())
	match ai_state:
		AiState.IDLE:
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			_face_player()
			_cooldown_timer -= delta
			if _cooldown_timer <= 0.0:
				ai_state = AiState.CHASE
		AiState.CHASE:
			_face_player()
			var trigger_dist := 115.0 if _next_is_crimson else 68.0
			if dist > trigger_dist:
				velocity.x = facing * move_speed
			else:
				velocity.x = 0.0
				_state_frames = 0
				if _next_is_crimson:
					ai_state = AiState.WINDUP_LEAP
					AudioManager.play_sfx(&"telegraph_crimson")
					VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 14.0, -48.0), true)
				else:
					ai_state = AiState.WINDUP_THRUST
					AudioManager.play_sfx(&"telegraph_platinum")
					VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 16.0, -34.0), false)
				_next_is_crimson = not _next_is_crimson
		AiState.WINDUP_THRUST:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 26:
				ai_state = AiState.ATTACK_THRUST
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.PLATINUM, 16, Vector2(105.0 * facing, 0.0), Vector2(36.0, -24.0), Vector2(54.0, 26.0), "halberd_thrust")
				AudioManager.play_sfx(&"slash_light")
				VfxSpawner.spawn_thrust_pierce(get_parent(), global_position + Vector2(28.0 * facing, -26.0), facing, false)
		AiState.ATTACK_THRUST:
			_state_frames += 1
			velocity.x = facing * 115.0 if _state_frames <= 3 else move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 6:
				hitbox.deactivate()
				ai_state = AiState.RECOVERY
				_state_frames = 0
		AiState.WINDUP_LEAP:
			_state_frames += 1
			if _state_frames == 14 and is_on_floor():
				velocity.y = -215.0
				velocity.x = facing * 145.0
			elif _state_frames < 14:
				velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 36:
				ai_state = AiState.ATTACK_LEAP
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.CRIMSON, 24, Vector2(155.0 * facing, -35.0), Vector2(32.0, -22.0), Vector2(56.0, 40.0), "halberd_leap_slam")
				AudioManager.play_sfx(&"boss_slam", -2.0)
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(18.0 * facing, -24.0), facing, 48.0, Color(1.0, 0.2, 0.18, 0.98), 0.16, false)
				VfxSpawner.spawn_ground_dust(get_parent(), global_position, facing)
				CombatFeel.add_directional_shake(Vector2(0.0, 1.0), 4.0)
		AiState.ATTACK_LEAP:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			if _state_frames >= 7:
				hitbox.deactivate()
				ai_state = AiState.RECOVERY
				_state_frames = 0
		AiState.RECOVERY:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 40:
				ai_state = AiState.IDLE
				_cooldown_timer = randf_range(0.65, 1.05)
		AiState.STAGGERED:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			if _state_frames >= _stagger_duration_frames:
				is_staggered = false
				posture = max_posture
				ai_state = AiState.IDLE
				_cooldown_timer = 0.75
				stats_changed.emit(self)


func _update_enemy_animation() -> void:
	match ai_state:
		AiState.IDLE:
			_play_sprite_loop(&"idle")
		AiState.CHASE:
			_play_sprite_loop(&"walk")
		AiState.WINDUP_THRUST:
			_set_sprite_frame(&"thrust", clampi(int(floor(float(_state_frames) / 26.0 * 4.0)), 0, 3))
		AiState.ATTACK_THRUST:
			_set_sprite_frame(&"thrust", 4 if _state_frames <= 3 else 5)
		AiState.WINDUP_LEAP:
			_set_sprite_frame(&"leap_slam", clampi(int(floor(float(_state_frames) / 36.0 * 4.0)), 0, 3))
		AiState.ATTACK_LEAP:
			_set_sprite_frame(&"leap_slam", 4 if _state_frames <= 3 else 5)
		AiState.RECOVERY:
			_set_sprite_frame(&"thrust", 6 if _state_frames <= 20 else 7)
		AiState.STAGGERED:
			_set_sprite_frame(&"death", 2 if (int(_state_frames / 10) % 2 == 0) else 3)


func _draw() -> void:
	_draw_bars_and_diamond(body_height)
