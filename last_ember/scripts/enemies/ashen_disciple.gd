class_name AshenDisciple
extends EnemyBase

enum AiState {
	IDLE,
	CHASE,
	WINDUP_SLASH,
	ATTACK_SLASH,
	RECOVERY,
	STAGGERED,
}

const SPRITE_DIR := "res://assets/sprites/enemies/ashen_disciple/"

var ai_state: AiState = AiState.IDLE
var _cooldown_timer: float = 0.7


func _on_enemy_ready() -> void:
	max_hp = 55
	max_posture = 45
	move_speed = 105.0
	body_width = 22.0
	body_height = 42.0
	hp = max_hp
	posture = max_posture
	_setup_animated_sprite(SPRITE_DIR, [
		{"name": &"idle", "file": "disciple_idle.png", "count": 8, "fps": 7.5, "loop": true},
		{"name": &"run", "file": "disciple_run.png", "count": 8, "fps": 11.0, "loop": true},
		{"name": &"slash", "file": "disciple_slash.png", "count": 8, "fps": 14.0, "loop": false},
		{"name": &"death", "file": "disciple_death.png", "count": 8, "fps": 10.0, "loop": false},
	], 144, 96, 90, 0.65)


func _on_enemy_reset() -> void:
	ai_state = AiState.IDLE
	_cooldown_timer = 0.7
	_play_sprite_loop(&"idle")


func _on_enter_stagger() -> void:
	ai_state = AiState.STAGGERED


func is_parryable_attack_imminent(player: Node2D, max_dist: float) -> bool:
	if is_dead or is_executed or absf(player.global_position.x - global_position.x) > max_dist:
		return false
	return (ai_state == AiState.WINDUP_SLASH and _state_frames >= 13) or ai_state == AiState.ATTACK_SLASH


func is_perfect_dodge_window(player: Node2D, max_dist: float) -> bool:
	if is_dead or is_executed or absf(player.global_position.x - global_position.x) > max_dist:
		return false
	return (ai_state == AiState.WINDUP_SLASH and _state_frames >= 18) or ai_state == AiState.ATTACK_SLASH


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
			if dist > 48.0:
				velocity.x = facing * move_speed
			else:
				velocity.x = 0.0
				ai_state = AiState.WINDUP_SLASH
				_state_frames = 0
				AudioManager.play_sfx(&"telegraph_platinum")
				VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 14.0, -30.0), false)
		AiState.WINDUP_SLASH:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 30:
				ai_state = AiState.ATTACK_SLASH
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.PLATINUM, 16, Vector2(90.0 * facing, 0.0), Vector2(26.0, -21.0), Vector2(40.0, 32.0), "disciple_slash")
				AudioManager.play_sfx(&"slash_light")
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(12.0 * facing, -22.0), facing, 34.0, Color(0.95, 0.98, 1.0, 0.94), 0.12, false)
		AiState.ATTACK_SLASH:
			_state_frames += 1
			velocity.x = facing * 85.0 if _state_frames <= 3 else move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 6:
				hitbox.deactivate()
				ai_state = AiState.RECOVERY
				_state_frames = 0
		AiState.RECOVERY:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 36:
				ai_state = AiState.IDLE
				_cooldown_timer = randf_range(0.55, 0.95)
		AiState.STAGGERED:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			if _state_frames >= _stagger_duration_frames and not (lock_executable_on_low_hp and hp <= 1):
				is_staggered = false
				posture = max_posture
				ai_state = AiState.IDLE
				_cooldown_timer = 0.65
				stats_changed.emit(self)


func _update_enemy_animation() -> void:
	match ai_state:
		AiState.IDLE:
			_play_sprite_loop(&"idle")
		AiState.CHASE:
			_play_sprite_loop(&"run")
		AiState.WINDUP_SLASH:
			_set_sprite_frame(&"slash", clampi(int(floor(float(_state_frames) / 30.0 * 4.0)), 0, 3))
		AiState.ATTACK_SLASH:
			_set_sprite_frame(&"slash", 4 if _state_frames <= 3 else 5)
		AiState.RECOVERY:
			_set_sprite_frame(&"slash", 6 if _state_frames <= 18 else 7)
		AiState.STAGGERED:
			_set_sprite_frame(&"death", 2 if (int(_state_frames / 10) % 2 == 0) else 3)


func _draw() -> void:
	_draw_bars_and_diamond(body_height)
