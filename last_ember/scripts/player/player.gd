class_name Player
extends CharacterBody2D

signal state_text_changed(text: String)
signal combat_event_logged(text: String)
signal hp_changed(current_hp: int, max_hp: int)
signal flame_changed(remaining: float, max_duration: float)
signal player_died()

enum ActionState {
	LOCOMOTION,
	SLASH_1,
	SLASH_2,
	SLASH_3,
	PARRY,
	DODGE,
	SHADOW_THRUST,
	EXECUTE,
	HURT,
	DEAD,
	SHEATHE_END,
}

const FRAME := 1.0 / 60.0
const MAX_SPEED := 195.0
const ACCEL := MAX_SPEED / 0.05
const DECEL := MAX_SPEED / 0.05
const JUMP_VELOCITY := -325.0
const GRAVITY := 1050.0
const DODGE_SPEED := 360.0
const MAX_HP := 100
const EXECUTION_HEAL := 30
const FLAME_DURATION := 3.0

const SPRITE_CELL_W := 160
const SPRITE_CELL_H := 112
const SPRITE_SCALE := 0.65
const SPRITE_DIR := "res://assets/sprites/player/"

@onready var visual_root: Node2D = $VisualRoot
@onready var sprite: AnimatedSprite2D = $VisualRoot/Sprite
@onready var hitbox: Hitbox = $Hitbox
@onready var hitbox_shape: CollisionShape2D = $Hitbox/CollisionShape2D
@onready var hurtbox: Hurtbox = $Hurtbox

var _sprite_mat: ShaderMaterial = null
var _flame_spark_accum: float = 0.0
var _dash_tex: Texture2D = null

var current_state: ActionState = ActionState.LOCOMOTION
var facing: float = 1.0
var hp: int = MAX_HP
var hitstop_timer: float = 0.0
var flame_blade_timer: float = 0.0
var shadow_derive_timer: float = 0.0
var hurt_flash_timer: float = 0.0
var arena_min_x: float = -295.0
var arena_max_x: float = 295.0
var input_locked: bool = false

var _state_frames: int = 0
var _hit_confirmed: bool = false
var _combo_buffered: bool = false
var _afterimage_step: int = 0
var _dodge_dir: float = 1.0
var _execute_target: Node2D = null
var _execute_phase: int = 0
var _execute_timer: float = 0.0
var _blade_angle: float = -0.25
var _last_flame_emitted: float = -1.0
var _was_on_floor: bool = true
var _land_timer: float = 0.0
var _sheathe_elapsed: float = 0.0
var _input_grace_timer: float = 0.0


func _ready() -> void:
	add_to_group("player")
	floor_snap_length = 8.0
	hurtbox.owner_actor = self
	hurtbox.hit_received.connect(_on_hurtbox_hit_received)
	hitbox.landed_hit.connect(_on_hitbox_landed_hit)
	_build_sprite_frames()
	_attach_rim_light()
	_sprite_mat = sprite.material as ShaderMaterial
	_dash_tex = load(SPRITE_DIR + "player_dash.png") as Texture2D
	hp_changed.emit(hp, MAX_HP)
	_emit_flame_if_changed(true)
	_emit_state_text("待机")


func _attach_rim_light() -> void:
	if get_node_or_null("PlayerRimLight") != null:
		return
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0.72, 0.86, 1.0, 0.85), Color(0.72, 0.86, 1.0, 0.0)])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 128
	tex.height = 128
	var rim := PointLight2D.new()
	rim.name = "PlayerRimLight"
	rim.position = Vector2(0.0, -26.0)
	rim.texture = tex
	rim.energy = 0.36
	rim.texture_scale = 1.25
	add_child(rim)


func set_arena_bounds(min_x: float, max_x: float) -> void:
	arena_min_x = min_x
	arena_max_x = max_x


func grant_input_grace(duration: float = 0.14) -> void:
	_input_grace_timer = maxf(_input_grace_timer, duration)


func set_input_locked(locked: bool) -> void:
	var was_locked := input_locked
	input_locked = locked
	if was_locked and not locked:
		grant_input_grace(0.14)


func heal(amount: int) -> void:
	if amount <= 0 or current_state == ActionState.DEAD:
		return
	var prev_hp := hp
	hp = mini(MAX_HP, hp + amount)
	hp_changed.emit(hp, MAX_HP)
	if hp > prev_hp:
		VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(0.0, -24.0), Vector2.UP, 6, Color(1.0, 0.78, 0.42, 0.92), 75.0)


func refill_hp_silent() -> void:
	if current_state == ActionState.DEAD or hp >= MAX_HP:
		return
	hp = MAX_HP
	hp_changed.emit(hp, MAX_HP)
	VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(0.0, -24.0), Vector2.UP, 8, Color(1.0, 0.80, 0.46, 0.86), 72.0)


func play_ending_sheathe() -> void:
	hitbox.deactivate()
	hurtbox.invulnerable = true
	velocity = Vector2.ZERO
	input_locked = true
	flame_blade_timer = 0.0
	shadow_derive_timer = 0.0
	_emit_flame_if_changed(true)
	_sheathe_elapsed = 0.0
	current_state = ActionState.SHEATHE_END
	_emit_state_text("归鞘")


func reset_for_checkpoint(spawn_pos: Vector2) -> void:
	hitbox.deactivate()
	hurtbox.invulnerable = false
	set_collision_mask_value(3, true)
	global_position = spawn_pos
	velocity = Vector2.ZERO
	facing = 1.0
	hp = MAX_HP
	hitstop_timer = 0.0
	flame_blade_timer = 0.0
	shadow_derive_timer = 0.0
	hurt_flash_timer = 0.0
	input_locked = false
	_state_frames = 0
	_hit_confirmed = false
	_combo_buffered = false
	_execute_target = null
	_execute_phase = 0
	_execute_timer = 0.0
	_was_on_floor = true
	_land_timer = 0.0
	_sheathe_elapsed = 0.0
	current_state = ActionState.LOCOMOTION
	hp_changed.emit(hp, MAX_HP)
	_emit_flame_if_changed(true)
	_emit_state_text("待机")
	queue_redraw()


func apply_hitstop(frames: int) -> void:
	hitstop_timer = maxf(hitstop_timer, float(frames) * FRAME)


func _physics_process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	if _input_grace_timer > 0.0:
		_input_grace_timer = maxf(0.0, _input_grace_timer - real_delta)
	if flame_blade_timer > 0.0:
		flame_blade_timer = maxf(0.0, flame_blade_timer - real_delta)
	_emit_flame_if_changed(false)
	if shadow_derive_timer > 0.0:
		shadow_derive_timer = maxf(0.0, shadow_derive_timer - real_delta)
	if hurt_flash_timer > 0.0:
		hurt_flash_timer = maxf(0.0, hurt_flash_timer - real_delta)

	# Local hitstop: freezes only this actor's movement & state progression, NOT particles/camera
	if hitstop_timer > 0.0:
		hitstop_timer -= real_delta
		queue_redraw()
		return

	match current_state:
		ActionState.LOCOMOTION:
			_process_locomotion(delta)
		ActionState.SLASH_1:
			_process_slash(delta, 3, 2, 8, 12.0, false, false)
		ActionState.SLASH_2:
			_process_slash(delta, 2, 2, 10, 8.0, true, false)
		ActionState.SLASH_3:
			_process_slash(delta, 5, 3, 14, 16.0, false, true)
		ActionState.PARRY:
			_process_parry(delta)
		ActionState.DODGE:
			_process_dodge(delta)
		ActionState.SHADOW_THRUST:
			_process_shadow_thrust(delta)
		ActionState.EXECUTE:
			_process_execute(real_delta)
		ActionState.HURT:
			_process_hurt(delta)
		ActionState.DEAD:
			_process_dead(delta)
		ActionState.SHEATHE_END:
			_sheathe_elapsed += real_delta
			velocity.x = 0.0
			if not is_on_floor():
				velocity.y += GRAVITY * delta
			move_and_slide()

	if _land_timer > 0.0:
		_land_timer = maxf(0.0, _land_timer - real_delta)
	var now_on_floor := is_on_floor()
	if not _was_on_floor and now_on_floor and current_state == ActionState.LOCOMOTION:
		_land_timer = 0.12
	_was_on_floor = now_on_floor

	_update_visual_transform()
	_update_sprite_animation(real_delta)
	queue_redraw()


func _process_locomotion(delta: float) -> void:
	if input_locked:
		velocity.x = move_toward(velocity.x, 0.0, DECEL * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta
		move_and_slide()
		return

	var input_dir := Input.get_axis("move_left", "move_right")
	if input_dir != 0.0:
		facing = signf(input_dir)
		velocity.x = move_toward(velocity.x, input_dir * MAX_SPEED, ACCEL * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, DECEL * delta)

	if not is_on_floor():
		velocity.y += GRAVITY * delta
		if Input.is_action_pressed("move_down") and velocity.y > -40.0:
			velocity.y += GRAVITY * 0.75 * delta
	elif Input.is_action_just_pressed("jump"):
		velocity.y = JUMP_VELOCITY

	move_and_slide()

	if Input.is_action_just_pressed("dodge"):
		_try_dodge()
		return
	if _input_grace_timer <= 0.0 and Input.is_action_just_pressed("parry"):
		_enter_parry()
		return
	if _input_grace_timer <= 0.0 and Input.is_action_just_pressed("attack"):
		_try_attack_from_neutral()
		return

	if not is_on_floor():
		_emit_state_text("滞空")
	elif absf(velocity.x) > 10.0:
		_emit_state_text("奔跑")
	else:
		_emit_state_text("待机")


func _try_attack_from_neutral() -> void:
	var exec_target := _find_executable_enemy(58.0)
	if exec_target != null:
		if exec_target.has_method("is_finale_executable") and exec_target.is_finale_executable():
			exec_target.request_finale_execution()
			return
		_enter_execute(exec_target)
		return
	if shadow_derive_timer > 0.0:
		_enter_shadow_thrust()
		return
	_enter_slash(ActionState.SLASH_1)


func _enter_slash(target_state: ActionState) -> void:
	current_state = target_state
	_state_frames = 0
	_hit_confirmed = false
	_combo_buffered = false
	hitbox.deactivate()

	var input_dir := Input.get_axis("move_left", "move_right")
	if input_dir != 0.0:
		facing = signf(input_dir)

	if target_state == ActionState.SLASH_2:
		_try_micro_snap(15.0, 34.0)
		_emit_state_text("轻斩 2 段（反手横斩）")
	elif target_state == ActionState.SLASH_3:
		_emit_state_text("重斩 3 段（蓄力终结）")
	else:
		_emit_state_text("轻斩 1 段")


func _process_slash(delta: float, startup: int, active: int, recovery: int, slide_px: float, backhand: bool, is_heavy: bool) -> void:
	_state_frames += 1

	if _input_grace_timer <= 0.0 and Input.is_action_just_pressed("attack"):
		_combo_buffered = true

	# Any-frame defensive cancel so reactions with RMB/Shift always feel crisp
	if Input.is_action_just_pressed("dodge"):
		hitbox.deactivate()
		_try_dodge()
		return
	if _input_grace_timer <= 0.0 and Input.is_action_just_pressed("parry"):
		hitbox.deactivate()
		_enter_parry()
		return

	if _state_frames == startup + 1:
		# Active frame starts
		var is_flame := flame_blade_timer > 0.0
		var data := AttackData.new()
		data.attacker = self
		data.direction = facing
		data.is_flame = is_flame
		data.is_finisher = is_heavy
		if is_heavy:
			data.attack_name = "slash_3"
			data.damage = 28 if is_flame else 20
			data.posture_damage = 34 if is_flame else 24
			data.knockback = Vector2(145.0 * facing, -30.0)
			data.hitstop_frames = 5
			data.shake_px = 6.0
		else:
			data.attack_name = "slash_2" if backhand else "slash_1"
			data.damage = 16 if is_flame else 11
			data.posture_damage = 18 if is_flame else 12
			data.knockback = Vector2(45.0 * facing, 0.0)
			data.hitstop_frames = 5 if is_flame else 2
			data.shake_px = 6.0 if is_flame else 2.5

		hitbox.position = Vector2(28.0 * facing, -22.0)
		(hitbox_shape.shape as RectangleShape2D).size = Vector2(46.0 if is_heavy else 38.0, 36.0)
		hitbox.activate(data)

		velocity.x = facing * (slide_px / (float(active) * FRAME))
		AudioManager.play_sfx(&"slash_heavy" if is_heavy else &"slash_light")
		var arc_color := Color(1.0, 0.45, 0.12, 0.96) if is_flame else Color(0.92, 0.96, 1.0, 0.92)
		VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(10.0 * facing, -24.0), facing, 44.0 if is_heavy else 34.0, arc_color, 0.14 if is_heavy else 0.11, backhand, is_flame)
		if is_heavy:
			VfxSpawner.spawn_ground_dust(get_parent(), global_position, facing)
		if is_flame:
			VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(24.0 * facing, -24.0), Vector2(facing, -0.2), 8, Color(1.0, 0.48, 0.14, 1.0), 150.0)
	elif _state_frames > startup + active:
		hitbox.deactivate()
		velocity.x = move_toward(velocity.x, 0.0, DECEL * delta)
		if _combo_buffered and _state_frames >= startup + active + 2:
			if current_state == ActionState.SLASH_1:
				_enter_slash(ActionState.SLASH_2)
				return
			elif current_state == ActionState.SLASH_2:
				_enter_slash(ActionState.SLASH_3)
				return
	else:
		velocity.x = move_toward(velocity.x, 0.0, DECEL * delta * 0.6)

	if not is_on_floor():
		velocity.y += GRAVITY * delta
	move_and_slide()

	if _state_frames >= startup + active + recovery:
		hitbox.deactivate()
		current_state = ActionState.LOCOMOTION


func _enter_parry() -> void:
	current_state = ActionState.PARRY
	_state_frames = 0
	hitbox.deactivate()
	var input_dir := Input.get_axis("move_left", "move_right")
	if input_dir != 0.0:
		facing = signf(input_dir)
	velocity.x = facing * 65.0
	_emit_state_text("进攻弹反")
	VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(12.0 * facing, -24.0), facing, 26.0, Color(0.88, 0.96, 1.0, 0.78), 0.12, false)


func _process_parry(delta: float) -> void:
	_state_frames += 1
	velocity.x = move_toward(velocity.x, 0.0, DECEL * delta * 0.5)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	move_and_slide()

	# Generous active parry window: frames 1..18 (0f startup + 18f = 0.30s)
	if _state_frames >= 1 and _state_frames <= 18:
		if _try_proactive_parry_clash():
			return

	# Allow chaining straight into another parry or dodge late in recovery (multi-hit combos!)
	if _state_frames >= 20:
		if Input.is_action_just_pressed("dodge"):
			_try_dodge()
			return
		if _input_grace_timer <= 0.0 and Input.is_action_just_pressed("parry"):
			_enter_parry()
			return

	# Total: 18 active + 7 recovery = 25 frames
	if _state_frames >= 25:
		current_state = ActionState.LOCOMOTION


func _try_proactive_parry_clash() -> bool:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if not enemy.has_method("is_parryable_attack_imminent"):
			continue
		if enemy.is_parryable_attack_imminent(self, 96.0):
			_trigger_parry_success(enemy)
			return true
	return false


func _trigger_parry_success(enemy: Node2D) -> void:
	facing = signf(enemy.global_position.x - global_position.x)
	if facing == 0.0:
		facing = 1.0
	flame_blade_timer = FLAME_DURATION
	_emit_flame_if_changed(true)
	apply_hitstop(7)
	if enemy.has_method("on_parried"):
		enemy.on_parried(self, 7)
	var clash_pos := (global_position + enemy.global_position) * 0.5 + Vector2(0.0, -24.0)
	AudioManager.play_sfx(&"parry_clash")
	AudioManager.play_sfx(&"parry_ring", -2.0)
	VfxSpawner.spawn_parry_ring(get_parent(), clash_pos)
	CombatFeel.add_directional_shake(Vector2(facing, -0.25), 8.0)
	current_state = ActionState.LOCOMOTION
	_emit_state_text("弹反成功！炽焰刀 3s")
	combat_event_logged.emit("拼刀弹反成功 → 敌人大硬直 + 炽焰刀 3 秒")


func _try_dodge() -> void:
	# Check for Perfect Shadow Dodge (wider friendly window before enemy hit)
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("is_perfect_dodge_window") and enemy.is_perfect_dodge_window(self, 102.0):
			_trigger_perfect_shadow_dodge(enemy)
			return

	current_state = ActionState.DODGE
	_state_frames = 0
	_afterimage_step = 0
	hitbox.deactivate()
	var input_dir := Input.get_axis("move_left", "move_right")
	_dodge_dir = signf(input_dir) if input_dir != 0.0 else facing
	facing = _dodge_dir
	AudioManager.play_sfx(&"dodge_whoosh")
	_emit_state_text("常规闪避")


func _process_dodge(delta: float) -> void:
	_state_frames += 1
	# 0f startup, 12f i-frames (frames 1..12), 5f recovery (frames 13..17)
	var in_iframes := _state_frames >= 1 and _state_frames <= 12
	hurtbox.invulnerable = in_iframes
	set_collision_mask_value(3, not in_iframes)

	if in_iframes:
		velocity.x = _dodge_dir * DODGE_SPEED
		velocity.y = 0.0
		if _state_frames == 1:
			VfxSpawner.spawn_ground_dust(get_parent(), global_position, _dodge_dir)
	else:
		velocity.x = move_toward(velocity.x, 0.0, DECEL * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta

	move_and_slide()

	if _state_frames >= 17:
		hurtbox.invulnerable = false
		set_collision_mask_value(3, true)
		current_state = ActionState.LOCOMOTION


func _trigger_perfect_shadow_dodge(enemy: Node2D) -> void:
	var old_pos := global_position
	VfxSpawner.spawn_shadow_decoy(get_parent(), old_pos, Vector2(22.0, 44.0), facing)

	# Teleport behind enemy and face back toward them
	var side := 1.0 if global_position.x <= enemy.global_position.x else -1.0
	var target_x := clampf(enemy.global_position.x + side * 44.0, arena_min_x, arena_max_x)
	global_position.x = target_x
	facing = -side

	flame_blade_timer = FLAME_DURATION
	_emit_flame_if_changed(true)
	shadow_derive_timer = 0.60
	hurtbox.invulnerable = false
	set_collision_mask_value(3, true)
	velocity = Vector2.ZERO
	current_state = ActionState.LOCOMOTION

	CombatFeel.trigger_slowmo(0.3, 0.30)
	CombatFeel.add_directional_shake(Vector2(side, 0.0), 4.0)
	AudioManager.play_sfx(&"perfect_dodge")
	VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(0.0, -22.0), Vector2(facing, -0.3), 10, Color(0.65, 0.9, 1.0, 0.95), 130.0)
	_emit_state_text("完美虚影闪避！左键派生回身突刺")
	combat_event_logged.emit("完美虚影闪避 → 0.3s 慢放 + 可派生回身拔刀突刺")


func _enter_shadow_thrust() -> void:
	shadow_derive_timer = 0.0
	Engine.time_scale = 1.0
	current_state = ActionState.SHADOW_THRUST
	_state_frames = 0
	hurtbox.invulnerable = true
	set_collision_mask_value(3, false)
	_emit_state_text("派生 · 回身拔刀突刺")
	combat_event_logged.emit("派生高速回身拔刀突刺")


func _process_shadow_thrust(delta: float) -> void:
	_state_frames += 1
	if _state_frames == 2:
		var data := AttackData.new()
		data.attacker = self
		data.direction = facing
		data.attack_name = "shadow_thrust"
		data.damage = 34
		data.posture_damage = 42
		data.knockback = Vector2(120.0 * facing, -20.0)
		data.hitstop_frames = 5
		data.shake_px = 6.5
		data.is_flame = true
		data.is_finisher = true
		hitbox.position = Vector2(24.0 * facing, -22.0)
		(hitbox_shape.shape as RectangleShape2D).size = Vector2(56.0, 32.0)
		hitbox.activate(data)
		AudioManager.play_sfx(&"slash_heavy", 1.0, 1.12)
		VfxSpawner.spawn_thrust_pierce(get_parent(), global_position + Vector2(22.0 * facing, -23.0), facing, true)
		VfxSpawner.spawn_slash_arc(get_parent(), global_position + Vector2(18.0 * facing, -24.0), facing, 46.0, Color(1.0, 0.52, 0.16, 0.98), 0.16, false, true)

	if _state_frames >= 2 and _state_frames <= 7:
		velocity.x = facing * 420.0
		velocity.y = 0.0
		VfxSpawner.spawn_afterimage(get_parent(), global_position, Vector2(22.0, 44.0), facing, Color(1.0, 0.5, 0.18, 0.58), 0.18, _dash_tex, SPRITE_CELL_W, 106, SPRITE_SCALE)
	else:
		hitbox.deactivate()
		velocity.x = move_toward(velocity.x, 0.0, DECEL * delta)
		if not is_on_floor():
			velocity.y += GRAVITY * delta

	move_and_slide()

	if _state_frames >= 14:
		hitbox.deactivate()
		hurtbox.invulnerable = false
		set_collision_mask_value(3, true)
		current_state = ActionState.LOCOMOTION


func _enter_execute(enemy: Node2D) -> void:
	current_state = ActionState.EXECUTE
	_execute_target = enemy
	_execute_phase = 0
	_execute_timer = 10.0 * FRAME # 10f near-still入帧
	hitbox.deactivate()
	hurtbox.invulnerable = true
	velocity = Vector2.ZERO
	facing = signf(enemy.global_position.x - global_position.x)
	if facing == 0.0:
		facing = 1.0
	if enemy.has_method("begin_executed"):
		enemy.begin_executed(self)
	var mid := (global_position + enemy.global_position) * 0.5 + Vector2(0.0, -24.0)
	CombatFeel.start_execution_camera(mid)
	_emit_state_text("实机慢放处决")
	combat_event_logged.emit("触发实机放大处决（5.4x 推镜 + 黑边 + 2 帧黑白反转）")


func _process_execute(real_delta: float) -> void:
	_execute_timer -= real_delta
	if _execute_phase == 0 and _execute_timer <= 0.0:
		# Cut moment: 2-frame B&W impact frame + 12px shake + ±1 deg tilt + lethal slash
		_execute_phase = 1
		_execute_timer = 0.36
		CombatFeel.trigger_impact_frame(2)
		CombatFeel.add_directional_shake(Vector2(facing, -0.35), 12.0, 1.0 * facing)
		AudioManager.play_sfx(&"execute_cut")
		if is_instance_valid(_execute_target):
			var cut_pos := _execute_target.global_position + Vector2(0.0, -24.0)
			VfxSpawner.spawn_slash_arc(get_parent(), cut_pos, facing, 56.0, Color(1.0, 0.96, 0.9, 1.0), 0.18, false)
			VfxSpawner.spawn_thrust_pierce(get_parent(), cut_pos, facing, false)
			VfxSpawner.spawn_parry_ring(get_parent(), cut_pos)
			VfxSpawner.spawn_sparks(get_parent(), cut_pos, Vector2(facing, -0.4), 22, Color(1.0, 0.38, 0.12, 1.0), 230.0)
			# Dash through enemy on cut
			global_position.x = clampf(_execute_target.global_position.x + facing * 34.0, arena_min_x, arena_max_x)
			if _execute_target.has_method("finish_executed"):
				_execute_target.finish_executed()
			heal(EXECUTION_HEAL)
	elif _execute_phase == 1 and _execute_timer <= 0.0:
		CombatFeel.end_execution_camera()
		hurtbox.invulnerable = false
		_execute_target = null
		current_state = ActionState.LOCOMOTION


func _process_hurt(delta: float) -> void:
	_state_frames += 1
	velocity.x = move_toward(velocity.x, 0.0, DECEL * delta * 0.4)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	move_and_slide()
	if _state_frames >= 12:
		current_state = ActionState.LOCOMOTION


func _process_dead(delta: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, DECEL * delta * 0.5)
	if not is_on_floor():
		velocity.y += GRAVITY * delta
	move_and_slide()


func _on_hitbox_landed_hit(_hurtbox: Hurtbox, data: AttackData) -> void:
	_hit_confirmed = true
	apply_hitstop(data.hitstop_frames)
	CombatFeel.add_directional_shake(Vector2(data.direction, 0.0), data.shake_px)
	var hit_pos := _hurtbox.global_position
	AudioManager.play_sfx(&"hit_heavy" if (data.is_finisher or data.is_flame) else &"hit_flesh")
	VfxSpawner.spawn_hit_sparks(get_parent(), hit_pos, data.direction, data.is_flame, data.is_finisher)


func _on_hurtbox_hit_received(data: AttackData) -> void:
	if current_state == ActionState.DEAD:
		return

	# If in Parry active window (frames 1..18) and enemy attack is PLATINUM -> Parry Success!
	if current_state == ActionState.PARRY and _state_frames >= 1 and _state_frames <= 18:
		if data.telegraph == AttackData.TelegraphType.PLATINUM and data.attacker != null:
			_trigger_parry_success(data.attacker)
			return
		elif data.telegraph == AttackData.TelegraphType.CRIMSON:
			combat_event_logged.emit("猩红光招式不可弹反！请用 Shift 虚影闪避")

	# Late-guard forgiveness (frames 19..22): chip damage only, no stagger unless lethal
	if current_state == ActionState.PARRY and _state_frames >= 19 and _state_frames <= 22 and data.telegraph == AttackData.TelegraphType.PLATINUM:
		var chip := maxi(1, int(round(float(data.damage) * 0.35)))
		hp = maxi(0, hp - chip)
		hp_changed.emit(hp, MAX_HP)
		hurt_flash_timer = 0.08
		AudioManager.play_sfx(&"guard_chip")
		CombatFeel.add_directional_shake(Vector2(data.direction, 0.0), 4.0)
		VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(12.0 * facing, -24.0), Vector2(-data.direction, -0.25), 6, Color(0.92, 0.96, 1.0, 0.9), 110.0)
		if hp <= 0:
			if Engine.time_scale != 1.0:
				Engine.time_scale = 1.0
			current_state = ActionState.DEAD
			hurtbox.invulnerable = true
			apply_hitstop(4)
			_emit_state_text("已熄")
			player_died.emit()
		else:
			_emit_state_text("防御擦伤")
		return

	hitbox.deactivate()
	hp = maxi(0, hp - data.damage)
	hp_changed.emit(hp, MAX_HP)
	hurt_flash_timer = 0.12
	velocity = data.knockback
	AudioManager.play_sfx(&"player_hurt")
	CombatFeel.add_directional_shake(Vector2(data.direction, 0.0), 5.0)

	if hp <= 0:
		if Engine.time_scale != 1.0:
			Engine.time_scale = 1.0
		current_state = ActionState.DEAD
		hurtbox.invulnerable = true
		apply_hitstop(4)
		_emit_state_text("已熄")
		player_died.emit()
		return

	current_state = ActionState.HURT
	_state_frames = 0
	apply_hitstop(3)
	_emit_state_text("受击硬直")


func _try_micro_snap(min_dist: float, max_dist: float) -> void:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		var dx: float = enemy.global_position.x - global_position.x
		if signf(dx) == facing and absf(dx) >= min_dist and absf(dx) <= max_dist + 28.0:
			global_position.x += facing * minf(24.0, absf(dx) - 22.0)
			return


func _find_executable_enemy(max_dist: float) -> Node2D:
	for enemy in get_tree().get_nodes_in_group("enemies"):
		if enemy.has_method("can_be_executed") and enemy.can_be_executed():
			if absf(enemy.global_position.x - global_position.x) <= max_dist and absf(enemy.global_position.y - global_position.y) <= 44.0:
				return enemy
	return null


func _emit_flame_if_changed(force: bool) -> void:
	if force or absf(flame_blade_timer - _last_flame_emitted) >= 0.01 or (flame_blade_timer == 0.0 and _last_flame_emitted != 0.0):
		_last_flame_emitted = flame_blade_timer
		flame_changed.emit(flame_blade_timer, FLAME_DURATION)


func _update_visual_transform() -> void:
	visual_root.scale.x = facing
	match current_state:
		ActionState.SLASH_1:
			_blade_angle = -1.2 if _state_frames <= 3 else 0.75
		ActionState.SLASH_2:
			_blade_angle = 1.1 if _state_frames <= 2 else -0.9
		ActionState.SLASH_3:
			_blade_angle = -1.8 if _state_frames <= 5 else 0.95
		ActionState.PARRY:
			_blade_angle = -0.75
		ActionState.SHADOW_THRUST:
			_blade_angle = 0.0
		_:
			_blade_angle = -0.25


func _build_sprite_frames() -> void:
	var sf := SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	_add_strip_anim(sf, &"idle", "player_idle.png", 8, 8.0, true)
	_add_strip_anim(sf, &"run", "player_run.png", 8, 13.0, true)
	_add_strip_anim(sf, &"slash_1", "player_slash_1.png", 8, 20.0, false)
	_add_strip_anim(sf, &"slash_2", "player_slash_2.png", 8, 20.0, false)
	_add_strip_anim(sf, &"slash_3", "player_slash_3.png", 8, 18.0, false)
	_add_strip_anim(sf, &"parry", "player_parry.png", 8, 18.0, false)
	_add_strip_anim(sf, &"dash", "player_dash.png", 4, 15.0, false)
	_add_strip_anim(sf, &"hurt", "player_hurt.png", 4, 14.0, false)
	_add_strip_anim(sf, &"execute", "player_execute.png", 12, 20.0, false)
	_add_strip_anim(sf, &"sheathe_walk", "player_sheathe_walk.png", 12, 7.0, false)

	var jump_tex := load(SPRITE_DIR + "player_jump.png") as Texture2D
	if jump_tex != null:
		_add_sub_anim(sf, &"jump", jump_tex, 0, 3, 12.0, false)
		_add_sub_anim(sf, &"fall", jump_tex, 3, 3, 10.0, false)
		_add_sub_anim(sf, &"land", jump_tex, 6, 2, 14.0, false)

	sprite.sprite_frames = sf
	sprite.play(&"idle")


func _add_sub_anim(sf: SpriteFrames, anim_name: StringName, tex: Texture2D, start_idx: int, count: int, fps: float, loop: bool) -> void:
	sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, loop)
	for i in range(count):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2((start_idx + i) * SPRITE_CELL_W, 0, SPRITE_CELL_W, SPRITE_CELL_H)
		sf.add_frame(anim_name, atlas)


func _add_strip_anim(sf: SpriteFrames, anim_name: StringName, filename: String, frame_count: int, fps: float, loop: bool) -> void:
	var tex := load(SPRITE_DIR + filename) as Texture2D
	if tex == null:
		push_warning("Missing player sprite: " + filename)
		return
	sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, loop)
	for i in range(frame_count):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(i * SPRITE_CELL_W, 0, SPRITE_CELL_W, SPRITE_CELL_H)
		sf.add_frame(anim_name, atlas)


func _update_sprite_animation(real_delta: float) -> void:
	if sprite == null or sprite.sprite_frames == null:
		return

	sprite.rotation = 0.0
	sprite.position = Vector2.ZERO
	sprite.scale = Vector2(SPRITE_SCALE, SPRITE_SCALE)

	match current_state:
		ActionState.LOCOMOTION:
			if not is_on_floor():
				sprite.pause()
				if velocity.y < -60.0:
					sprite.animation = &"jump"
					sprite.frame = 0 if velocity.y < -200.0 else 1
				elif velocity.y < 30.0:
					sprite.animation = &"jump"
					sprite.frame = 2
				else:
					sprite.animation = &"fall"
					sprite.frame = 0 if velocity.y < 140.0 else (1 if velocity.y < 260.0 else 2)
			elif _land_timer > 0.0 and absf(velocity.x) <= 20.0:
				sprite.pause()
				sprite.animation = &"land"
				sprite.frame = 0 if _land_timer > 0.06 else 1
			elif absf(velocity.x) > 10.0:
				if sprite.animation != &"run" or not sprite.is_playing():
					sprite.play(&"run")
			else:
				if sprite.animation != &"idle" or not sprite.is_playing():
					sprite.play(&"idle")
		ActionState.SLASH_1:
			sprite.pause()
			sprite.animation = &"slash_1"
			# 13f total: 3 startup / 2 active / 8 recovery -> 8 frames
			var idx1 := clampi(int(floor(float(_state_frames) / 13.0 * 8.0)), 0, 7)
			if _state_frames >= 4 and _state_frames <= 5:
				idx1 = 3 if _state_frames == 4 else 4
			sprite.frame = idx1
		ActionState.SLASH_2:
			sprite.pause()
			sprite.animation = &"slash_2"
			# 14f total: 2 / 2 / 10 -> 8 frames
			var idx2 := clampi(int(floor(float(_state_frames) / 14.0 * 8.0)), 0, 7)
			if _state_frames >= 3 and _state_frames <= 4:
				idx2 = 2 if _state_frames == 3 else 3
			sprite.frame = idx2
		ActionState.SLASH_3:
			sprite.pause()
			sprite.animation = &"slash_3"
			# 22f total: 5 / 3 / 14 -> 8 frames
			var idx3 := clampi(int(floor(float(_state_frames) / 22.0 * 8.0)), 0, 7)
			if _state_frames >= 6 and _state_frames <= 8:
				idx3 = 3 if _state_frames <= 6 else 4
			sprite.frame = idx3
		ActionState.PARRY:
			sprite.pause()
			sprite.animation = &"parry"
			if _state_frames <= 1:
				sprite.frame = 0
			elif _state_frames <= 18:
				sprite.frame = clampi(1 + int((_state_frames - 2) / 6), 1, 3)
			else:
				sprite.frame = clampi(4 + int((_state_frames - 19) / 2), 4, 7)
		ActionState.DODGE:
			sprite.pause()
			sprite.animation = &"dash"
			# 17f total -> 4 crisp low-crouch frames, NO afterimages (BUG-001)
			sprite.frame = clampi(int(floor(float(_state_frames) / 17.0 * 4.0)), 0, 3)
		ActionState.SHADOW_THRUST:
			sprite.pause()
			sprite.animation = &"dash"
			sprite.frame = 1 if _state_frames <= 5 else 2
			sprite.scale = Vector2(SPRITE_SCALE * 1.08, SPRITE_SCALE * 0.94)
		ActionState.HURT:
			sprite.pause()
			sprite.animation = &"hurt"
			sprite.frame = clampi(int(floor(float(_state_frames) / 12.0 * 4.0)), 0, 3)
		ActionState.EXECUTE:
			sprite.pause()
			sprite.animation = &"execute"
			if _execute_phase == 0:
				var p0 := clampf(1.0 - _execute_timer / maxf(10.0 * FRAME, 0.001), 0.0, 1.0)
				sprite.frame = clampi(int(floor(p0 * 3.0)), 0, 2)
			else:
				var p1 := clampf((0.36 - _execute_timer) / 0.36, 0.0, 1.0)
				sprite.frame = clampi(3 + int(floor(p1 * 9.0)), 3, 11)
		ActionState.SHEATHE_END:
			sprite.pause()
			sprite.animation = &"sheathe_walk"
			sprite.frame = clampi(int(floor(_sheathe_elapsed * 6.5)), 0, 11)
		ActionState.DEAD:
			sprite.pause()
			sprite.animation = &"hurt"
			sprite.frame = 0
			sprite.rotation = -1.48
			sprite.position = Vector2(18.0, -8.0)

	# Shader feedback: crisp white hit flash, warm flame-blade aura, icy cyan shadow-derive glint
	if _sprite_mat != null:
		if hurt_flash_timer > 0.0:
			_sprite_mat.set_shader_parameter("flash_amount", 1.0)
			_sprite_mat.set_shader_parameter("flash_color", Color(1.0, 1.0, 1.0, 1.0))
			_sprite_mat.set_shader_parameter("tint_color", Color(1.0, 1.0, 1.0, 1.0))
		elif current_state == ActionState.DEAD:
			_sprite_mat.set_shader_parameter("flash_amount", 0.0)
			_sprite_mat.set_shader_parameter("tint_color", Color(0.58, 0.56, 0.60, 0.92))
		elif flame_blade_timer > 0.0:
			var pulse := 0.08 + 0.05 * sin(Time.get_ticks_msec() * 0.018)
			_sprite_mat.set_shader_parameter("flash_amount", pulse)
			_sprite_mat.set_shader_parameter("flash_color", Color(1.0, 0.48, 0.14, 1.0))
			_sprite_mat.set_shader_parameter("tint_color", Color(1.06, 0.96, 0.88, 1.0))
			_flame_spark_accum += real_delta
			if _flame_spark_accum >= 0.11:
				_flame_spark_accum = 0.0
				VfxSpawner.spawn_sparks(get_parent(), global_position + Vector2(-8.0 * facing, -18.0), Vector2(-facing * 0.4, -1.0), 2, Color(1.0, 0.52, 0.14, 0.9), 58.0)
		elif shadow_derive_timer > 0.0:
			_sprite_mat.set_shader_parameter("flash_amount", 0.16)
			_sprite_mat.set_shader_parameter("flash_color", Color(0.66, 0.94, 1.0, 1.0))
			_sprite_mat.set_shader_parameter("tint_color", Color(0.92, 1.04, 1.12, 1.0))
		else:
			_sprite_mat.set_shader_parameter("flash_amount", 0.0)
			_sprite_mat.set_shader_parameter("tint_color", Color(1.0, 1.0, 1.0, 1.0))


func _emit_state_text(txt: String) -> void:
	state_text_changed.emit(txt)


func _draw() -> void:
	# Sprite renders protagonist; keep subtle flame/shadow blade diegetic cue glow when buffed
	if current_state == ActionState.DEAD:
		return
	if flame_blade_timer > 0.0:
		var a := 0.20 + 0.12 * sin(Time.get_ticks_msec() * 0.016)
		draw_circle(Vector2(0.0, -20.0), 14.0, Color(1.0, 0.44, 0.12, a))
	elif shadow_derive_timer > 0.0:
		draw_circle(Vector2(0.0, -22.0), 14.0, Color(0.62, 0.92, 1.0, 0.20))
