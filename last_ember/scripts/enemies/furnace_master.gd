class_name FurnaceMaster
extends EnemyBase

signal phase2_started(boss: FurnaceMaster)
signal phase2_burst_triggered(boss: FurnaceMaster)
signal finale_execution_requested(boss: FurnaceMaster)

enum AiState {
	IDLE,
	CHASE,
	STEP_BACK,
	WINDUP_COMBO,
	ATTACK_COMBO,
	WINDUP_LUNGE,
	ATTACK_LUNGE,
	WINDUP_SLAM,
	ATTACK_SLAM,
	DEFLECT_CLANG,
	ATTACK_DEFLECT_COUNTER,
	PHASE_RETREAT,
	PHASE_CHARGE,
	PHASE_BURST,
	WINDUP_FLURRY,
	ATTACK_FLURRY,
	WINDUP_LEAP,
	ATTACK_LEAP,
	PARRIED_RECOIL,
	EXHAUSTED,
	RECOVERY,
	STAGGERED,
	FINALE_KNEEL,
}

const FIRE_WAVE_SCRIPT := preload("res://scripts/combat/ground_fire_wave.gd")
const SPRITE_DIR := "res://assets/sprites/enemies/furnace_master/"
const PHASE2_HP := 340
const FURNACE_CENTER_X := 4560.0

var phase: int = 1
var ai_state: AiState = AiState.IDLE
var is_finale_frozen: bool = false

var _cooldown_timer: float = 0.72
var _combo_step: int = 0
var _pattern_index: int = 0
var _greed_hits: int = 0
var _greed_timer: float = 0.0
var _pending_phase2: bool = false
var _exhaust_duration: int = 40
var _leap_target_vx: float = 0.0
var _lunge_tex: Texture2D = null
var _leap_tex: Texture2D = null
var _kneel_anim_started: bool = false


func _on_enemy_ready() -> void:
	display_name = "守炉老宗师"
	max_hp = 680
	max_posture = 150
	move_speed = 148.0
	exec_damage = 160
	body_width = 36.0
	body_height = 64.0
	is_elite = true
	facing = -1.0
	hp = max_hp
	posture = max_posture
	_lunge_tex = load(SPRITE_DIR + "master_lunge.png") as Texture2D
	_leap_tex = load(SPRITE_DIR + "master_leap_slam_p2.png") as Texture2D
	_setup_animated_sprite(SPRITE_DIR, [
		{"name": &"idle", "file": "master_idle.png", "count": 8, "fps": 7.0, "loop": true},
		{"name": &"run", "file": "master_run.png", "count": 8, "fps": 11.0, "loop": true},
		{"name": &"step", "file": "master_step.png", "count": 8, "fps": 14.0, "loop": false},
		{"name": &"combo_p1", "file": "master_combo_p1.png", "count": 12, "fps": 16.0, "loop": false},
		{"name": &"parried", "file": "master_parried.png", "count": 8, "fps": 12.0, "loop": false},
		{"name": &"lunge", "file": "master_lunge.png", "count": 8, "fps": 14.0, "loop": false},
		{"name": &"ground_slam", "file": "master_ground_slam.png", "count": 8, "fps": 12.0, "loop": false},
		{"name": &"deflect", "file": "master_deflect.png", "count": 8, "fps": 15.0, "loop": false},
		{"name": &"phase_burst", "file": "master_phase_burst.png", "count": 8, "fps": 12.0, "loop": false},
		{"name": &"flurry_p2", "file": "master_flurry_p2.png", "count": 12, "fps": 18.0, "loop": false},
		{"name": &"leap_slam_p2", "file": "master_leap_slam_p2.png", "count": 8, "fps": 12.0, "loop": false},
		{"name": &"exhausted", "file": "master_exhausted.png", "count": 8, "fps": 6.0, "loop": true},
		{"name": &"kneel_broken", "file": "master_kneel_broken.png", "count": 8, "fps": 7.0, "loop": false},
	], 208, 136, 128, 0.65)


func _on_enemy_reset() -> void:
	phase = 1
	max_posture = 150
	posture = max_posture
	move_speed = 148.0
	lock_executable_on_low_hp = false
	keep_corpse_visible = false
	is_finale_frozen = false
	_pending_phase2 = false
	_kneel_anim_started = false
	facing = -1.0
	ai_state = AiState.IDLE
	_cooldown_timer = 0.72
	_combo_step = 0
	_pattern_index = 0
	_greed_hits = 0
	_greed_timer = 0.0
	_play_sprite_loop(&"idle")


func _on_enter_stagger() -> void:
	ai_state = AiState.STAGGERED


func _on_parried_not_broken() -> void:
	ai_state = AiState.PARRIED_RECOIL
	_state_frames = 0
	_greed_hits = 0


func _on_survived_execution() -> void:
	_greed_hits = 0
	if phase == 1 and hp <= PHASE2_HP:
		hp = PHASE2_HP
		_pending_phase2 = true
		stats_changed.emit(self)
		return
	ai_state = AiState.RECOVERY
	_state_frames = 0
	_cooldown_timer = 0.65


func finish_executed() -> void:
	if phase == 1:
		flash_timer = 0.14
		is_executed = false
		hp = maxi(PHASE2_HP, hp - exec_damage)
		posture = max_posture
		hurtbox.invulnerable = false
		stats_changed.emit(self)
		if hp <= PHASE2_HP:
			_pending_phase2 = true
		else:
			_on_survived_execution()
		return
	super.finish_executed()


func is_finale_executable() -> bool:
	return phase == 2 and hp <= 1 and can_be_executed() and not is_finale_frozen


func request_finale_execution() -> void:
	hitbox.deactivate()
	hurtbox.invulnerable = true
	is_executed = true
	is_staggered = false
	velocity = Vector2.ZERO
	if _exec_mark != null:
		_exec_mark.visible = false
	finale_execution_requested.emit(self)


func enter_broken_kneel_freeze() -> void:
	keep_corpse_visible = true
	is_finale_frozen = true
	is_dead = true
	is_active = false
	is_staggered = false
	is_executed = false
	ai_state = AiState.FINALE_KNEEL
	hitbox.deactivate()
	hurtbox.invulnerable = true
	hurtbox.set_deferred("monitorable", false)
	body_collision.set_deferred("disabled", true)
	if is_in_group("enemies"):
		remove_from_group("enemies")
	velocity = Vector2.ZERO
	modulate = Color(1.0, 1.0, 1.0, 1.0)
	visible = true
	if _exec_mark != null:
		_exec_mark.visible = false
	_kneel_anim_started = true
	if sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(&"kneel_broken"):
		sprite.play(&"kneel_broken")
	stats_changed.emit(self)


func _is_phase_invulnerable() -> bool:
	return ai_state == AiState.PHASE_RETREAT or ai_state == AiState.PHASE_CHARGE or ai_state == AiState.PHASE_BURST or ai_state == AiState.FINALE_KNEEL


func _on_hurtbox_hit_received(data: AttackData) -> void:
	if is_dead or is_executed or is_finale_frozen or _is_phase_invulnerable():
		return

	# Anti-greed guard counter if player lands 3 consecutive hits outside stagger/recoil/exhausted
	var can_deflect := not is_staggered and ai_state != AiState.PARRIED_RECOIL and ai_state != AiState.EXHAUSTED and ai_state != AiState.DEFLECT_CLANG and ai_state != AiState.ATTACK_DEFLECT_COUNTER
	if can_deflect and not (phase == 2 and hp <= 1):
		_greed_hits += 1
		_greed_timer = 1.4
		if _greed_hits >= 3:
			_trigger_anti_greed_deflect()
			return

	var min_hp := PHASE2_HP if phase == 1 else 1
	hp = maxi(min_hp, hp - data.damage)
	posture = maxi(0, posture - data.posture_damage)
	apply_hitstop(data.hitstop_frames)
	flash_timer = 2.0 * FRAME if data.is_finisher or data.is_flame else 1.0 * FRAME
	if data.is_finisher:
		velocity.x = data.knockback.x * 0.35
	stats_changed.emit(self)

	if phase == 1 and hp <= PHASE2_HP:
		_begin_phase2_transition()
		return

	if phase == 2 and hp <= 1 and not is_staggered:
		_enter_stagger(360, true)
		return

	if posture <= 0 and not is_staggered:
		_enter_stagger(162, true)


func _trigger_anti_greed_deflect() -> void:
	_greed_hits = 0
	hitbox.deactivate()
	_face_player()
	ai_state = AiState.DEFLECT_CLANG
	_state_frames = 0
	velocity.x = -facing * 45.0
	apply_hitstop(5)
	AudioManager.play_sfx(&"guard_chip")
	VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(facing * 20.0, -34.0), Vector2(facing, -0.35), 10, Color(0.95, 0.96, 1.0, 0.95), 155.0)
	VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 18.0, -44.0), false)
	CombatFeel.add_directional_shake(Vector2(-facing, 0.0), 4.0)


func _begin_phase2_transition() -> void:
	if phase == 2:
		return
	phase = 2
	hp = PHASE2_HP
	max_posture = 170
	posture = max_posture
	move_speed = 166.0
	lock_executable_on_low_hp = true
	is_staggered = false
	_pending_phase2 = false
	_greed_hits = 0
	hitbox.deactivate()
	hurtbox.invulnerable = true
	ai_state = AiState.PHASE_RETREAT
	_state_frames = 0
	_pattern_index = 0
	phase2_started.emit(self)
	stats_changed.emit(self)


func is_parryable_attack_imminent(player: Node2D, max_dist: float) -> bool:
	if is_dead or is_executed or is_finale_frozen or absf(player.global_position.x - global_position.x) > max_dist + 24.0:
		return false
	match ai_state:
		AiState.WINDUP_COMBO:
			var w := 26 if _combo_step == 0 else (20 if _combo_step == 1 else 22)
			var lead := 15 if _combo_step == 0 else (13 if _combo_step == 1 else 14)
			return _state_frames >= w - lead
		AiState.ATTACK_COMBO:
			return true
		AiState.WINDUP_FLURRY:
			var wf := 24 if _combo_step == 0 else (20 if _combo_step == 4 else 16)
			var lf := 14 if _combo_step == 0 else (13 if _combo_step == 4 else 11)
			return _state_frames >= wf - lf
		AiState.ATTACK_FLURRY:
			return true
		AiState.DEFLECT_CLANG:
			return _state_frames >= 16
		AiState.ATTACK_DEFLECT_COUNTER:
			return true
	return false


func is_perfect_dodge_window(player: Node2D, max_dist: float) -> bool:
	if is_dead or is_executed or is_finale_frozen or absf(player.global_position.x - global_position.x) > max_dist + 26.0:
		return false
	match ai_state:
		AiState.WINDUP_LUNGE:
			return _state_frames >= 20
		AiState.ATTACK_LUNGE:
			return true
		AiState.WINDUP_LEAP:
			return _state_frames >= 20
		AiState.ATTACK_LEAP:
			return true
		AiState.WINDUP_COMBO, AiState.ATTACK_COMBO, AiState.WINDUP_FLURRY, AiState.ATTACK_FLURRY, AiState.ATTACK_DEFLECT_COUNTER:
			return is_parryable_attack_imminent(player, max_dist)
	return false


func _step_ai(delta: float) -> void:
	if is_finale_frozen:
		velocity = Vector2.ZERO
		return
	if _pending_phase2 and phase == 1:
		_begin_phase2_transition()
		return
	if _greed_timer > 0.0:
		_greed_timer -= delta
		if _greed_timer <= 0.0:
			_greed_hits = 0

	if not is_active:
		velocity.x = move_toward(velocity.x, 0.0, 520.0 * delta)
		return

	var dist := absf(_get_player_dx())
	match ai_state:
		AiState.IDLE:
			velocity.x = move_toward(velocity.x, 0.0, 540.0 * delta)
			_face_player()
			_cooldown_timer -= delta
			if _cooldown_timer <= 0.0:
				ai_state = AiState.CHASE
		AiState.CHASE:
			_face_player()
			if phase == 1:
				_step_chase_phase1(dist)
			else:
				_step_chase_phase2(dist)
		AiState.STEP_BACK:
			_state_frames += 1
			velocity.x = -facing * 200.0 if _state_frames <= 10 else move_toward(velocity.x, 0.0, 620.0 * delta)
			if _state_frames >= 16:
				_begin_ground_slam()
		AiState.WINDUP_COMBO:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 540.0 * delta)
			var w1 := 26 if _combo_step == 0 else (20 if _combo_step == 1 else 22)
			if _state_frames >= w1:
				ai_state = AiState.ATTACK_COMBO
				_state_frames = 0
				var dmg1 := 22 if _combo_step == 2 else 14
				var kbx1 := 150.0 if _combo_step == 2 else 78.0
				_launch_hitbox(AttackData.TelegraphType.PLATINUM, dmg1, Vector2(kbx1 * facing, 0.0), Vector2(38.0, -30.0), Vector2(62.0, 48.0), "master_combo_%d" % _combo_step)
				AudioManager.play_sfx(&"slash_heavy" if _combo_step == 2 else &"slash_light")
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(20.0 * facing, -32.0), facing, 54.0 if _combo_step == 2 else 44.0, Color(0.95, 0.98, 1.0, 0.96), 0.14, _combo_step == 1, _combo_step == 2)
		AiState.ATTACK_COMBO:
			_state_frames += 1
			velocity.x = facing * (150.0 if _combo_step == 2 else 110.0) if _state_frames <= 4 else move_toward(velocity.x, 0.0, 540.0 * delta)
			if _state_frames >= 6:
				hitbox.deactivate()
				if _combo_step < 2:
					_combo_step += 1
					_face_player()
					ai_state = AiState.WINDUP_COMBO
					_state_frames = 0
					AudioManager.play_sfx(&"telegraph_platinum")
					VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 18.0, -44.0), false)
				else:
					ai_state = AiState.RECOVERY
					_state_frames = 0
		AiState.WINDUP_LUNGE:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 540.0 * delta)
			if _state_frames >= 34:
				ai_state = AiState.ATTACK_LUNGE
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.CRIMSON, 24, Vector2(180.0 * facing, -35.0), Vector2(40.0, -28.0), Vector2(64.0, 38.0), "master_lunge")
				AudioManager.play_sfx(&"slash_heavy", 1.0, 0.92)
				VfxSpawner.spawn_thrust_pierce(get_parent(), global_position + Vector2(30.0 * facing, -30.0), facing, true)
		AiState.ATTACK_LUNGE:
			_state_frames += 1
			if _state_frames <= 9:
				velocity.x = facing * 310.0
				if _state_frames % 3 == 0:
					VfxSpawner.spawn_afterimage(get_parent(), global_position, Vector2(body_width, body_height), facing, Color(1.0, 0.30, 0.14, 0.44), 0.16, _lunge_tex, 208, 128, 0.65)
			else:
				hitbox.deactivate()
				velocity.x = move_toward(velocity.x, 0.0, 640.0 * delta)
			if _state_frames >= 14:
				hitbox.deactivate()
				ai_state = AiState.RECOVERY
				_state_frames = 0
		AiState.WINDUP_SLAM:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 540.0 * delta)
			if _state_frames >= 32:
				ai_state = AiState.ATTACK_SLAM
				_state_frames = 0
				_spawn_fire_wave(230.0 if phase == 2 else 205.0)
				VfxSpawner.spawn_flame_ring(get_parent(), global_position + Vector2(facing * 26.0, 0.0), 0.95)
				VfxSpawner.spawn_ground_dust(get_parent(), global_position, facing)
				AudioManager.play_sfx(&"boss_slam")
				CombatFeel.add_directional_shake(Vector2(0.0, 1.0), 6.0)
		AiState.ATTACK_SLAM:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 540.0 * delta)
			if _state_frames >= 18:
				if phase == 2:
					_enter_exhausted(36)
				else:
					ai_state = AiState.RECOVERY
					_state_frames = 0
		AiState.DEFLECT_CLANG:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 540.0 * delta)
			if _state_frames == 10:
				AudioManager.play_sfx(&"telegraph_platinum")
			if _state_frames >= 30:
				ai_state = AiState.ATTACK_DEFLECT_COUNTER
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.PLATINUM, 18, Vector2(145.0 * facing, 0.0), Vector2(38.0, -30.0), Vector2(62.0, 44.0), "master_deflect_counter")
				AudioManager.play_sfx(&"slash_heavy")
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(20.0 * facing, -32.0), facing, 52.0, Color(0.95, 0.98, 1.0, 0.96), 0.14, false, true)
		AiState.ATTACK_DEFLECT_COUNTER:
			_state_frames += 1
			velocity.x = facing * 130.0 if _state_frames <= 4 else move_toward(velocity.x, 0.0, 560.0 * delta)
			if _state_frames >= 7:
				hitbox.deactivate()
				ai_state = AiState.RECOVERY
				_state_frames = 0
		AiState.PHASE_RETREAT:
			_state_frames += 1
			var to_furnace := signf(FURNACE_CENTER_X - global_position.x)
			if to_furnace == 0.0:
				to_furnace = 1.0
			velocity.x = to_furnace * 175.0 if absf(FURNACE_CENTER_X - global_position.x) > 24.0 else 0.0
			_face_player()
			if _state_frames >= 24:
				ai_state = AiState.PHASE_CHARGE
				_state_frames = 0
				velocity.x = 0.0
				AudioManager.play_sfx(&"blade_draw", 1.0, 0.85)
				VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(0.0, -24.0), Vector2.UP, 16, Color(1.0, 0.44, 0.12, 1.0), 150.0)
		AiState.PHASE_CHARGE:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 620.0 * delta)
			if _state_frames % 6 == 0:
				VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(0.0, -10.0), Vector2.UP, 6, Color(1.0, 0.52, 0.16, 0.95), 110.0)
			if _state_frames >= 30:
				ai_state = AiState.PHASE_BURST
				_state_frames = 0
		AiState.PHASE_BURST:
			_state_frames += 1
			velocity.x = 0.0
			if _state_frames == 1:
				VfxSpawner.spawn_flame_ring(get_parent(), global_position, 1.55)
				VfxSpawner.spawn_parry_ring(get_parent(), global_position + Vector2(0.0, -28.0))
				AudioManager.play_sfx(&"boss_slam", 2.0, 0.78)
				CombatFeel.add_directional_shake(Vector2(0.0, -1.0), 10.0)
				_push_player_safe(170.0, 240.0)
				phase2_burst_triggered.emit(self)
			if _state_frames >= 42:
				hurtbox.invulnerable = false
				ai_state = AiState.IDLE
				_cooldown_timer = 0.45
		AiState.WINDUP_FLURRY:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 540.0 * delta)
			var wf := 24 if _combo_step == 0 else (20 if _combo_step == 4 else 16)
			if _state_frames >= wf:
				ai_state = AiState.ATTACK_FLURRY
				_state_frames = 0
				var dmgf := 24 if _combo_step == 4 else (14 if _combo_step == 3 else 13)
				var kbxf := 170.0 if _combo_step == 4 else 72.0
				_launch_hitbox(AttackData.TelegraphType.PLATINUM, dmgf, Vector2(kbxf * facing, 0.0), Vector2(40.0, -30.0), Vector2(66.0, 50.0), "master_flurry_%d" % _combo_step)
				AudioManager.play_sfx(&"slash_heavy" if _combo_step == 4 else &"slash_light", 0.5 if _combo_step == 4 else 0.0)
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(22.0 * facing, -32.0), facing, 58.0 if _combo_step == 4 else 46.0, Color(1.0, 0.92, 0.85, 0.98), 0.13, (_combo_step % 2 == 1), true)
		AiState.ATTACK_FLURRY:
			_state_frames += 1
			velocity.x = facing * (165.0 if _combo_step == 4 else 128.0) if _state_frames <= 4 else move_toward(velocity.x, 0.0, 560.0 * delta)
			if _state_frames >= 6:
				hitbox.deactivate()
				if _combo_step < 4:
					_combo_step += 1
					_face_player()
					ai_state = AiState.WINDUP_FLURRY
					_state_frames = 0
					AudioManager.play_sfx(&"telegraph_platinum")
					VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 18.0, -44.0), false)
				else:
					_enter_exhausted(40)
		AiState.WINDUP_LEAP:
			_state_frames += 1
			if _state_frames == 12 and is_on_floor():
				var p := _get_player()
				var target_x := p.global_position.x if p != null else global_position.x + facing * 140.0
				_leap_target_vx = clampf((target_x - global_position.x) * 2.5, -240.0, 240.0)
				velocity.y = -275.0
				velocity.x = _leap_target_vx
			elif _state_frames < 12:
				velocity.x = move_toward(velocity.x, 0.0, 540.0 * delta)
			else:
				velocity.x = _leap_target_vx
				if _state_frames % 3 == 0:
					VfxSpawner.spawn_afterimage(get_parent(), global_position, Vector2(body_width, body_height), facing, Color(1.0, 0.28, 0.12, 0.40), 0.16, _leap_tex, 208, 128, 0.65)
			if _state_frames >= 34:
				ai_state = AiState.ATTACK_LEAP
				_state_frames = 0
				_launch_hitbox(AttackData.TelegraphType.CRIMSON, 26, Vector2(190.0 * facing, -45.0), Vector2(36.0, -24.0), Vector2(72.0, 46.0), "master_leap_slam")
				VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(22.0 * facing, -26.0), facing, 58.0, Color(1.0, 0.2, 0.18, 0.98), 0.18, false)
				VfxSpawner.spawn_flame_ring(get_parent(), global_position + Vector2(facing * 20.0, 0.0), 1.25)
				_spawn_fire_wave(225.0)
				VfxSpawner.spawn_ground_dust(get_parent(), global_position, facing)
				AudioManager.play_sfx(&"boss_slam", 2.0, 0.88)
				CombatFeel.add_directional_shake(Vector2(0.0, 1.0), 12.0)
		AiState.ATTACK_LEAP:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= 9:
				hitbox.deactivate()
				_enter_exhausted(40)
		AiState.PARRIED_RECOIL:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 460.0 * delta)
			if _state_frames >= 38:
				ai_state = AiState.RECOVERY
				_state_frames = 0
		AiState.EXHAUSTED:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 480.0 * delta)
			if _state_frames % 12 == 0:
				VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(facing * 12.0, -20.0), Vector2.UP, 3, Color(1.0, 0.45, 0.14, 0.72), 62.0)
			if _state_frames >= _exhaust_duration:
				ai_state = AiState.IDLE
				_cooldown_timer = 0.45
		AiState.RECOVERY:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 500.0 * delta)
			if _state_frames >= (22 if phase == 2 else 30):
				ai_state = AiState.IDLE
				_cooldown_timer = randf_range(0.32, 0.55) if phase == 2 else randf_range(0.45, 0.75)
		AiState.STAGGERED:
			_state_frames += 1
			velocity.x = move_toward(velocity.x, 0.0, 440.0 * delta)
			if _state_frames >= _stagger_duration_frames and not (phase == 2 and hp <= 1):
				is_staggered = false
				posture = max_posture
				ai_state = AiState.IDLE
				_cooldown_timer = 0.55
				stats_changed.emit(self)
		AiState.FINALE_KNEEL:
			velocity = Vector2.ZERO


func _step_chase_phase1(dist: float) -> void:
	if dist > 180.0 and _pattern_index % 3 == 2:
		_begin_ground_slam()
		_pattern_index += 1
	elif dist > 125.0 and _pattern_index % 3 == 1:
		_begin_lunge()
		_pattern_index += 1
	elif dist > 78.0:
		velocity.x = facing * move_speed
	else:
		velocity.x = 0.0
		match _pattern_index % 3:
			0:
				_begin_combo_p1()
			1:
				_begin_lunge()
			2:
				ai_state = AiState.STEP_BACK
				_state_frames = 0
		_pattern_index += 1


func _step_chase_phase2(dist: float) -> void:
	if dist > 195.0 and _pattern_index % 4 == 2:
		_begin_ground_slam()
		_pattern_index += 1
	elif dist > 120.0 and _pattern_index % 4 == 1:
		_begin_leap_slam_p2()
		_pattern_index += 1
	elif dist > 115.0 and _pattern_index % 4 == 3:
		_begin_lunge()
		_pattern_index += 1
	elif dist > 82.0:
		velocity.x = facing * move_speed
	else:
		velocity.x = 0.0
		match _pattern_index % 4:
			0:
				_begin_flurry_p2()
			1:
				_begin_leap_slam_p2()
			2:
				_begin_ground_slam()
			3:
				_begin_lunge()
		_pattern_index += 1


func _begin_combo_p1() -> void:
	_face_player()
	_combo_step = 0
	ai_state = AiState.WINDUP_COMBO
	_state_frames = 0
	AudioManager.play_sfx(&"telegraph_platinum")
	VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 18.0, -44.0), false)


func _begin_flurry_p2() -> void:
	_face_player()
	_combo_step = 0
	ai_state = AiState.WINDUP_FLURRY
	_state_frames = 0
	AudioManager.play_sfx(&"telegraph_platinum")
	VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 18.0, -44.0), false)


func _begin_lunge() -> void:
	_face_player()
	ai_state = AiState.WINDUP_LUNGE
	_state_frames = 0
	AudioManager.play_sfx(&"telegraph_crimson")
	VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 20.0, -48.0), true)


func _begin_leap_slam_p2() -> void:
	_face_player()
	ai_state = AiState.WINDUP_LEAP
	_state_frames = 0
	AudioManager.play_sfx(&"telegraph_crimson")
	VfxSpawner.spawn_telegraph_star(get_parent(), global_position + Vector2(facing * 16.0, -56.0), true)


func _begin_ground_slam() -> void:
	_face_player()
	ai_state = AiState.WINDUP_SLAM
	_state_frames = 0
	VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(facing * 18.0, -14.0), Vector2(facing, -0.5), 10, Color(1.0, 0.44, 0.12, 0.96), 115.0)


func _enter_exhausted(duration_frames: int) -> void:
	hitbox.deactivate()
	_exhaust_duration = duration_frames
	ai_state = AiState.EXHAUSTED
	_state_frames = 0


func _push_player_safe(radius: float, push_speed: float) -> void:
	var p := _get_player() as Player
	if p == null:
		return
	var dx := p.global_position.x - global_position.x
	if absf(dx) <= radius:
		var push_dir := 1.0 if dx >= 0.0 else -1.0
		p.velocity.x = push_dir * push_speed
		p.velocity.y = minf(p.velocity.y, -95.0)


func _spawn_fire_wave(speed_val: float) -> void:
	var wave: GroundFireWave = FIRE_WAVE_SCRIPT.new()
	wave.global_position = global_position + Vector2(facing * 26.0, 0.0)
	wave.direction = facing
	wave.speed = speed_val
	wave.min_x = arena_min_x - 16.0
	wave.max_x = arena_max_x + 16.0
	get_parent().add_child(wave)


func _update_dead_animation() -> void:
	if is_finale_frozen and sprite != null and sprite.sprite_frames != null and sprite.sprite_frames.has_animation(&"kneel_broken"):
		if not _kneel_anim_started:
			_kneel_anim_started = true
			sprite.play(&"kneel_broken")
		return
	super._update_dead_animation()


func _update_enemy_animation() -> void:
	match ai_state:
		AiState.IDLE:
			_play_sprite_loop(&"idle")
		AiState.CHASE:
			_play_sprite_loop(&"run")
		AiState.STEP_BACK, AiState.PHASE_RETREAT:
			_set_sprite_frame(&"step", clampi(int(floor(float(_state_frames) / 24.0 * 8.0)), 0, 7))
		AiState.WINDUP_COMBO:
			var base := _combo_step * 4
			var w := 26 if _combo_step == 0 else (20 if _combo_step == 1 else 22)
			_set_sprite_frame(&"combo_p1", base + clampi(int(floor(float(_state_frames) / float(w) * 2.0)), 0, 1))
		AiState.ATTACK_COMBO:
			_set_sprite_frame(&"combo_p1", _combo_step * 4 + (2 if _state_frames <= 3 else 3))
		AiState.WINDUP_LUNGE:
			_set_sprite_frame(&"lunge", clampi(int(floor(float(_state_frames) / 34.0 * 3.0)), 0, 2))
		AiState.ATTACK_LUNGE:
			_set_sprite_frame(&"lunge", clampi(3 + int(floor(float(_state_frames) / 14.0 * 5.0)), 3, 7))
		AiState.WINDUP_SLAM:
			_set_sprite_frame(&"ground_slam", clampi(int(floor(float(_state_frames) / 32.0 * 4.0)), 0, 3))
		AiState.ATTACK_SLAM:
			_set_sprite_frame(&"ground_slam", clampi(4 + int(floor(float(_state_frames) / 18.0 * 4.0)), 4, 7))
		AiState.DEFLECT_CLANG:
			_set_sprite_frame(&"deflect", clampi(int(floor(float(_state_frames) / 30.0 * 4.0)), 0, 3))
		AiState.ATTACK_DEFLECT_COUNTER:
			_set_sprite_frame(&"deflect", clampi(4 + int(floor(float(_state_frames) / 7.0 * 4.0)), 4, 7))
		AiState.PHASE_CHARGE:
			_set_sprite_frame(&"phase_burst", clampi(int(floor(float(_state_frames) / 30.0 * 4.0)), 0, 3))
		AiState.PHASE_BURST:
			_set_sprite_frame(&"phase_burst", clampi(4 + int(floor(float(_state_frames) / 42.0 * 4.0)), 4, 7))
		AiState.WINDUP_FLURRY:
			var f_base := mini(_combo_step * 2, 10)
			var wf := 24 if _combo_step == 0 else (20 if _combo_step == 4 else 16)
			_set_sprite_frame(&"flurry_p2", f_base + clampi(int(floor(float(_state_frames) / float(wf) * 1.5)), 0, 1))
		AiState.ATTACK_FLURRY:
			var fa := mini(_combo_step * 2 + 1, 11)
			_set_sprite_frame(&"flurry_p2", fa)
		AiState.WINDUP_LEAP:
			_set_sprite_frame(&"leap_slam_p2", clampi(int(floor(float(_state_frames) / 34.0 * 4.0)), 0, 3))
		AiState.ATTACK_LEAP:
			_set_sprite_frame(&"leap_slam_p2", clampi(4 + int(floor(float(_state_frames) / 9.0 * 4.0)), 4, 7))
		AiState.PARRIED_RECOIL:
			_set_sprite_frame(&"parried", clampi(int(floor(float(_state_frames) / 38.0 * 8.0)), 0, 7))
		AiState.EXHAUSTED, AiState.STAGGERED:
			_play_sprite_loop(&"exhausted")
		AiState.RECOVERY:
			_play_sprite_loop(&"idle")
		AiState.FINALE_KNEEL:
			_set_sprite_frame(&"kneel_broken", 7)


func _update_enemy_shader() -> void:
	if _sprite_mat == null:
		return
	if is_finale_frozen:
		_sprite_mat.set_shader_parameter("flash_amount", 0.0)
		_sprite_mat.set_shader_parameter("tint_color", Color(0.76, 0.78, 0.84, 1.0))
		return
	if flash_timer > 0.0:
		super._update_enemy_shader()
		return
	if phase == 2 and not is_staggered:
		_sprite_mat.set_shader_parameter("flash_amount", 0.06 + 0.04 * sin(Time.get_ticks_msec() * 0.015))
		_sprite_mat.set_shader_parameter("flash_color", Color(1.0, 0.36, 0.12, 1.0))
		_sprite_mat.set_shader_parameter("tint_color", Color(1.08, 0.94, 0.86, 1.0))
		return
	super._update_enemy_shader()
