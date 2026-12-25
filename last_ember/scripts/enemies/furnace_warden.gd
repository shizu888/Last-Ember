class_name FurnaceWarden
extends EnemyBase

enum AiState {
	IDLE,
	CHASE,
	WINDUP_COMBO,
	ATTACK_COMBO,
	WINDUP_GRAB,
	ATTACK_GRAB,
	WINDUP_WAVE,
	ATTACK_WAVE,
	RECOVERY,
	STAGGERED,
}

const FIRE_WAVE_SCRIPT := preload("res://scripts/combat/ground_fire_wave.gd")
const SPRITE_DIR := "res://assets/sprites/enemies/furnace_warden/"

var ai_state: AiState = AiState.IDLE
var _cooldown_timer: float = 0.85
var _combo_step: int = 0
var _pattern_index: int = 0
var _grab_tex: Texture2D = null


func _on_enemy_ready() -> void:
	display_name = "护炉大弟子"
	max_hp = 260
	max_posture = 120
	move_speed = 135.0
	exec_damage = 130
	body_width = 30.0
	body_height = 56.0
	is_elite = true
	hp = max_hp
	posture = max_posture
	_grab_tex = load(SPRITE_DIR + "warden_grab.png") as Texture2D
	_setup_animated_sprite(SPRITE_DIR, [
		{"name": &"idle", "file": "warden_idle.png", "count": 8, "fps": 7.5, "loop": true},
		{"name": &"dash", "file": "warden_dash.png", "count": 8, "fps": 12.0, "loop": true},
		{"name": &"combo", "file": "warden_combo.png", "count": 12, "fps": 16.0, "loop": false},
		{"name": &"grab", "file": "warden_grab.png", "count": 8, "fps": 14.0, "loop": false},
		{"name": &"wave_cast", "file": "warden_wave_cast.png", "count": 8, "fps": 12.0, "loop": false},
		{"name": &"kneel", "file": "warden_kneel.png", "count": 8, "fps": 6.0, "loop": true},
		{"name": &"death", "file": "warden_death.png", "count": 8, "fps": 10.0, "loop": false},
	], 176, 112, 106, 0.65)


func _on_enemy_reset() -> void:
	ai_state = AiState.IDLE
	_cooldown_timer = 0.85
	_combo_step = 0
	_pattern_index = 0
	_play_sprite_loop(&"idle")


func _on_enter_stagger() -> void:
	ai_state = AiState.STAGGERED


func _on_parried_not_broken() -> void:
	ai_state = AiState.RECOVERY
	_state_frames = 18


func _on_survived_execution() -> void:
	ai_state = AiState.RECOVERY
	_state_frames = 0
	_cooldown_timer = 0.7


func is_parryable_attack_imminent(player: Node2D, max_dist: float) -> bool:
	if is_dead or is_executed or absf(player.global_position.x - global_position.x) > max_dist + 18.0:
		return false
	if ai_state == AiState.WINDUP_COMBO:
		var windup := 26 if _combo_step == 0 else 18
		var lead := 15 if _combo_step == 0 else 12
		return _state_frames >= windup - lead
	return ai_state == AiState.ATTACK_COMBO


func is_perfect_dodge_window(player: Node2D, max_dist: float) -> bool:
	if is_dead or is_executed or absf(player.global_position.x - global_position.x) > max_dist + 22.0:
		return false
	if ai_state == AiState.WINDUP_GRAB and _state_frames >= 21:
		return true
	if ai_state == AiState.ATTACK_GRAB:
		return true
	if ai_state == AiState.WINDUP_COMBO:
		var windup := 26 if _combo_step == 0 else 18
		return _state_frames >= windup - 11
	return ai_state == AiState.ATTACK_COMBO


func _step_ai(delta: float) -> void:
	if not is_active:
		velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
		return

	var dist := absf(_get_player_dx())
	match ai_state:
		AiState.IDLE:
			velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
			_face_player()
			_cooldown_timer -= delta
			if _cooldown_timer <= 0.0:
				ai_state = AiState.CHASE
		AiState.CHASE:
			_face_player()
			if dist > 155.0 and _pattern_index % 3 == 2:
				_begin_fire_wave()
				_pattern_index += 1
			elif dist > 110.0 and _pattern_index % 3 == 1:
				_begin_crimson_grab()
				_pattern_index += 1
			elif dist > 68.0:
				velocity.x = facing * move_speed
			else:
				velocity.x = 0.0
				match _pattern_index % 3:
					0:
						_begin_combo()
					1:
						_begin_crimson_grab()
					2:
						_begin_fire_wave()
				_pattern_index += 1
		AiState.WINDUP_COMBO:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			var windup := 26 if _combo_step == 0 else 18
			if _state_frames >= windup:
				ai_state = AiState.ATTACK_COMBO
				_state_frames = 0
				var dmg := 20 if _combo_step == 2 else 13
				var kb_x := 140.0 if _combo_step == 2 else 70.0
				_launch_hitbox(AttackData.TelegraphType.PLATINUM, dmg, Vector2(kb_x * facing, 0.0), Vector2(34.0, -26.0), Vector2(54.0, 42.0), "warden_combo_%d" % _combo_step)
				AudioManager.play_sfx(&"slash_heavy" if _combo_step == 2 else &"slash_light")
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(18.0 * facing, -28.0), facing, 48.0 if _combo_step == 2 else 40.0, Color(0.95, 0.98, 1.0, 0.96), 0.14, _combo_step == 1)
				if _combo_step == 2:
					VfxSpawner.spawn_ground_dust(get_parent(), global_position, facing)
		AiState.ATTACK_COMBO:
			_state_frames += 1
			velocity.x = facing * (135.0 if _combo_step == 2 else 105.0) if _state_frames <= 4 else move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 6:
				hitbox.deactivate()
				if _combo_step < 2:
					_combo_step += 1
					_face_player()
					ai_state = AiState.WINDUP_COMBO
					_state_frames = 0
					VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 16.0, -38.0), false)
				else:
					ai_state = AiState.RECOVERY
					_state_frames = 0
		AiState.WINDUP_GRAB:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
			if _state_frames >= 34:
				ai_state = AiState.ATTACK_GRAB
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.CRIMSON, 24, Vector2(185.0 * facing, -45.0), Vector2(28.0, -26.0), Vector2(46.0, 44.0), "warden_dash_grab")
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(18.0 * facing, -28.0), facing, 44.0, Color(1.0, 0.2, 0.18, 0.98), 0.18, false)
		AiState.ATTACK_GRAB:
			_state_frames += 1
			if _state_frames <= 9:
				velocity.x = facing * 280.0
				if _state_frames % 3 == 0:
					VfxSpawner.spawn_afterimage(get_parent(), global_position, Vector2(body_width, body_height), facing, Color(0.95, 0.22, 0.16, 0.45), 0.16, _grab_tex, 176, 106, 0.65)
			else:
				hitbox.deactivate()
				velocity.x = move_toward(velocity.x, 0.0, 620.0 * delta)
			if _state_frames >= 13:
				hitbox.deactivate()
				ai_state = AiState.RECOVERY
				_state_frames = 0
		AiState.WINDUP_WAVE:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
			if _state_frames >= 32:
				ai_state = AiState.ATTACK_WAVE
				_state_frames = 0
				_spawn_fire_wave()
				AudioManager.play_sfx(&"boss_slam", -1.5)
				VfxSpawner.spawn_flame_ring(get_parent(), global_position + Vector2(facing * 24.0, 0.0), 0.55)
				VfxSpawner.spawn_ground_dust(get_parent(), global_position, facing)
				CombatFeel.add_directional_shake(Vector2(0.0, 1.0), 4.5)
		AiState.ATTACK_WAVE:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
			if _state_frames >= 18:
				ai_state = AiState.RECOVERY
				_state_frames = 0
		AiState.RECOVERY:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 480.0 * delta)
			if _state_frames >= 34:
				ai_state = AiState.IDLE
				_cooldown_timer = randf_range(0.55, 0.9)
		AiState.STAGGERED:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 420.0 * delta)
			if _state_frames >= _stagger_duration_frames:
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
			_play_sprite_loop(&"dash")
		AiState.WINDUP_COMBO:
			var base := _combo_step * 4
			var windup := 26 if _combo_step == 0 else 18
			var sub := clampi(int(floor(float(_state_frames) / float(windup) * 2.0)), 0, 1)
			_set_sprite_frame(&"combo", base + sub)
		AiState.ATTACK_COMBO:
			var base2 := _combo_step * 4
			_set_sprite_frame(&"combo", base2 + (2 if _state_frames <= 3 else 3))
		AiState.WINDUP_GRAB:
			_set_sprite_frame(&"grab", clampi(int(floor(float(_state_frames) / 34.0 * 3.0)), 0, 2))
		AiState.ATTACK_GRAB:
			_set_sprite_frame(&"grab", clampi(3 + int(floor(float(_state_frames) / 13.0 * 5.0)), 3, 7))
		AiState.WINDUP_WAVE:
			_set_sprite_frame(&"wave_cast", clampi(int(floor(float(_state_frames) / 32.0 * 4.0)), 0, 3))
		AiState.ATTACK_WAVE:
			_set_sprite_frame(&"wave_cast", clampi(4 + int(floor(float(_state_frames) / 18.0 * 4.0)), 4, 7))
		AiState.RECOVERY:
			_play_sprite_loop(&"idle")
		AiState.STAGGERED:
			_play_sprite_loop(&"kneel")


func _begin_combo() -> void:
	_face_player()
	_combo_step = 0
	ai_state = AiState.WINDUP_COMBO
	_state_frames = 0
	AudioManager.play_sfx(&"telegraph_platinum")
	VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 16.0, -38.0), false)


func _begin_crimson_grab() -> void:
	_face_player()
	ai_state = AiState.WINDUP_GRAB
	_state_frames = 0
	AudioManager.play_sfx(&"telegraph_crimson")
	VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 16.0, -48.0), true)


func _begin_fire_wave() -> void:
	_face_player()
	ai_state = AiState.WINDUP_WAVE
	_state_frames = 0
	VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(facing * 18.0, -10.0), Vector2(facing, -0.5), 10, Color(1.0, 0.45, 0.12, 0.95), 110.0)


func _spawn_fire_wave() -> void:
	var wave: GroundFireWave = FIRE_WAVE_SCRIPT.new()
	wave.global_position = global_position + Vector2(facing * 24.0, 0.0)
	wave.direction = facing
	wave.min_x = arena_min_x - 16.0
	wave.max_x = arena_max_x + 16.0
	get_parent().add_child(wave)
