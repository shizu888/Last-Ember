extends Node2D

const LEVEL_MIN_X := 16.0
const LEVEL_MAX_X := 5184.0
const ELITE_MIN_X := 1776.0
const ELITE_MAX_X := 2784.0
const BOSS_MIN_X := 3936.0
const BOSS_MAX_X := 5064.0
const BRIDGE_CENTER_X := 3350.0
const BRIDGE_ZOOM := Vector2(2.65, 2.65)
const NORMAL_ZOOM := Vector2(3.0, 3.0)

const CHECKPOINT_ZONE_1 := Vector2(140.0, 0.0)
const CHECKPOINT_ZONE_2 := Vector2(1690.0, -8.0)
const CHECKPOINT_ZONE_3 := Vector2(2980.0, -16.0)
const CHECKPOINT_ZONE_4 := Vector2(3880.0, -16.0)

@export var skip_title_on_ready: bool = false
@export var skip_cutscenes_for_test: bool = false

@onready var camera: Camera2D = $MainCamera
@onready var player: Player = $World/Player

@onready var elite_left_gate: StaticBody2D = $World/Gates/EliteLeftGate
@onready var elite_right_gate: StaticBody2D = $World/Gates/EliteRightGate
@onready var boss_left_gate: StaticBody2D = $World/Gates/BossLeftGate
@onready var boss_right_gate: StaticBody2D = $World/Gates/BossRightGate

@onready var wave1_root: Node2D = $World/Enemies/Wave1
@onready var wave2_root: Node2D = $World/Enemies/Wave2
@onready var elite_warden: FurnaceWarden = $World/Enemies/FurnaceWarden
@onready var boss_master: FurnaceMaster = $World/Enemies/FurnaceMaster

@onready var game_ui_layer: CanvasLayer = $GameUiLayer
@onready var player_hud: PlayerHud = $GameUiLayer/PlayerHud
@onready var area_banner: AreaBanner = $GameUiLayer/AreaBanner
@onready var whisper_subtitle: WhisperSubtitle = $GameUiLayer/WhisperSubtitle
@onready var death_overlay: DeathOverlay = $OverlayLayer/DeathOverlay
@onready var title_screen: TitleScreen = $OverlayLayer/TitleScreen
@onready var pause_menu: PauseMenu = $OverlayLayer/PauseMenu
@onready var cutscene_player: CutscenePlayer = $OverlayLayer/CutscenePlayer

var _visual_refs: Dictionary = {}
var _furnace_fire: AnimatedSprite2D = null
var _furnace_light: PointLight2D = null
var _brazier_lights: Array = []
var _rain_far: GPUParticles2D = null
var _rain_mid: GPUParticles2D = null
var _rain_front: GPUParticles2D = null
var _ambient_embers: GPUParticles2D = null

var _on_title: bool = true
var _furnace_extinguished: bool = false
var _checkpoint_pos: Vector2 = CHECKPOINT_ZONE_1
var _checkpoint_index: int = 0

var _wave1_enemies: Array[EnemyBase] = []
var _wave2_enemies: Array[EnemyBase] = []
var _wave1_triggered: bool = false
var _wave2_triggered: bool = false
var _wave1_cleared: bool = false
var _wave2_cleared: bool = false

var _zone2_entered: bool = false
var _elite_triggered: bool = false
var _elite_cleared: bool = false
var _zone3_entered: bool = false
var _zone4_entered: bool = false
var _boss_gate_triggered: bool = false
var _boss_intro_seen: bool = false
var _boss_cleared: bool = false
var _rain_evap_timer: float = 0.0
var _furnace_flare_timer: float = 0.0
var _skip_opening_once: bool = false
var _in_bridge_zoom: bool = false
var _pulse_time: float = 0.0
var _opening_whisper_timer: float = 2.0
var _opening_whisper_done: bool = false


func _ready() -> void:
	_visual_refs = Level01Visuals.build_all(self)
	_furnace_fire = _visual_refs.get("furnace_fire", null)
	_furnace_light = _visual_refs.get("furnace_light", null)
	_brazier_lights = _visual_refs.get("brazier_lights", [])
	_rain_far = _visual_refs.get("rain_far", null)
	_rain_mid = _visual_refs.get("rain_mid", null)
	_rain_front = _visual_refs.get("rain_front", null)
	_ambient_embers = _visual_refs.get("ambient_embers", null)

	CombatFeel.register_camera(camera)
	player.set_arena_bounds(LEVEL_MIN_X, LEVEL_MAX_X)
	player.hp_changed.connect(player_hud.update_player_hp)
	player.flame_changed.connect(player_hud.update_flame)
	player.player_died.connect(_on_player_died)
	death_overlay.retry_requested.connect(_retry_from_checkpoint)
	death_overlay.title_requested.connect(_return_to_title)
	title_screen.start_requested.connect(_begin_game_from_title)
	title_screen.quit_requested.connect(func() -> void: get_tree().quit())
	pause_menu.resume_requested.connect(func() -> void: player.grant_input_grace(0.14))
	pause_menu.retry_checkpoint_requested.connect(_retry_from_checkpoint)
	pause_menu.title_requested.connect(_return_to_title)
	cutscene_player.cutscene_finished.connect(_on_cutscene_finished)
	cutscene_player.replay_requested.connect(_replay_from_start)
	cutscene_player.title_requested.connect(_return_to_title)

	player_hud.update_player_hp(player.hp, Player.MAX_HP)
	player_hud.update_flame(player.flame_blade_timer, Player.FLAME_DURATION)

	_collect_wave(wave1_root, _wave1_enemies)
	_collect_wave(wave2_root, _wave2_enemies)
	elite_warden.enemy_died.connect(_on_elite_died)
	elite_warden.stats_changed.connect(_on_elite_stats_changed)
	elite_warden.posture_broken.connect(_on_posture_broken)
	elite_warden.set_arena_bounds(ELITE_MIN_X, ELITE_MAX_X)

	boss_master.stats_changed.connect(_on_boss_stats_changed)
	boss_master.posture_broken.connect(_on_posture_broken)
	boss_master.phase2_started.connect(_on_boss_phase2_started)
	boss_master.phase2_burst_triggered.connect(_on_boss_phase2_burst)
	boss_master.finale_execution_requested.connect(_on_boss_finale_requested)
	boss_master.set_arena_bounds(BOSS_MIN_X, BOSS_MAX_X)

	_set_gate_pair_active(elite_left_gate, elite_right_gate, false)
	_set_gate_pair_active(boss_left_gate, boss_right_gate, false)

	camera.limit_left = 0
	camera.limit_right = 5200
	camera.limit_top = -320
	camera.limit_bottom = 220
	camera.global_position = Vector2(280.0, -52.0)

	if skip_title_on_ready or OS.get_cmdline_args().has("--skip-title"):
		_skip_opening_once = true
		title_screen.hide_title_instant()
		_begin_game_from_title()
	else:
		_enter_title_mode()
	Level01Visuals.update_parallax(_visual_refs, _get_effective_cam_center(), _pulse_time)


func _enter_title_mode() -> void:
	_on_title = true
	player.set_input_locked(true)
	game_ui_layer.visible = false
	camera.global_position = Vector2(280.0, -54.0)
	AudioManager.set_bgm_state(&"silent", 1.2)
	title_screen.show_title()


func _make_cutscene_ctx() -> Dictionary:
	return {
		"camera": camera,
		"player": player,
		"boss": boss_master,
		"level": self,
		"whisper": whisper_subtitle,
		"hud": player_hud,
	}


func _begin_game_from_title() -> void:
	_on_title = false
	_opening_whisper_timer = 2.0
	_opening_whisper_done = false
	if _skip_opening_once or skip_cutscenes_for_test:
		_skip_opening_once = false
		_start_zone1_live()
		return
	game_ui_layer.visible = false
	cutscene_player.play_opening(_make_cutscene_ctx())


func _start_zone1_live() -> void:
	player.set_input_locked(false)
	player.grant_input_grace(0.14)
	game_ui_layer.visible = true
	AudioManager.set_bgm_state(&"normal", 1.4)
	area_banner.show_banner("焦门雨道", "赤烬阁 · 外山门")


func _on_cutscene_finished(cutscene_id: StringName) -> void:
	if cutscene_id == &"opening":
		_start_zone1_live()
	elif cutscene_id == &"boss_intro":
		game_ui_layer.visible = true
		player.set_input_locked(false)
		player.grant_input_grace(0.14)
		boss_master.set_active(true)
		player_hud.show_elite_bar(boss_master)
		area_banner.show_banner("熄烬剑炉", "末代守炉人")
		AudioManager.set_bgm_state(&"boss_p1", 1.0)


func _reset_full_chapter_state() -> void:
	get_tree().paused = false
	pause_menu.close_menu()
	death_overlay.hide_death()
	cutscene_player.stop_and_reset()
	for hazard in get_tree().get_nodes_in_group("hazards"):
		hazard.queue_free()

	_checkpoint_index = 0
	_checkpoint_pos = CHECKPOINT_ZONE_1
	_wave1_triggered = false
	_wave2_triggered = false
	_wave1_cleared = false
	_wave2_cleared = false
	_zone2_entered = false
	_elite_triggered = false
	_elite_cleared = false
	_zone3_entered = false
	_zone4_entered = false
	_boss_gate_triggered = false
	_boss_intro_seen = false
	_boss_cleared = false
	_rain_evap_timer = 0.0
	_furnace_flare_timer = 0.0
	_in_bridge_zoom = false
	_opening_whisper_done = false
	_opening_whisper_timer = 2.0
	_furnace_extinguished = false
	if _furnace_fire != null:
		_furnace_fire.visible = true
		_furnace_fire.modulate.a = 0.96
	set_rain_evaporate(false)

	CombatFeel.base_zoom = NORMAL_ZOOM
	CombatFeel.reset_camera_effects()
	_set_gate_pair_active(elite_left_gate, elite_right_gate, false)
	_set_gate_pair_active(boss_left_gate, boss_right_gate, false)
	player.set_arena_bounds(LEVEL_MIN_X, LEVEL_MAX_X)
	player.reset_for_checkpoint(CHECKPOINT_ZONE_1)

	for enemy in _wave1_enemies:
		enemy.lock_executable_on_low_hp = false
		enemy.reset_enemy()
	for enemy in _wave2_enemies:
		enemy.reset_enemy()
	elite_warden.reset_enemy()
	boss_master.reset_enemy()
	player_hud.set_boss_phase2_glow(false)
	player_hud.hide_elite_bar()
	whisper_subtitle.reset_lines()


func _return_to_title() -> void:
	_reset_full_chapter_state()
	_enter_title_mode()


func _replay_from_start() -> void:
	_reset_full_chapter_state()
	camera.global_position = Vector2(280.0, -52.0)
	_begin_game_from_title()


func _collect_wave(root: Node2D, out_list: Array[EnemyBase]) -> void:
	for child in root.get_children():
		if child is EnemyBase:
			var enemy := child as EnemyBase
			enemy.set_arena_bounds(LEVEL_MIN_X, LEVEL_MAX_X)
			enemy.enemy_died.connect(_on_wave_enemy_died)
			out_list.append(enemy)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		if not _on_title and not death_overlay.is_active() and not pause_menu.is_active() and not cutscene_player.is_active():
			pause_menu.open_menu()
			get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	_pulse_time += delta
	if _rain_evap_timer > 0.0:
		_rain_evap_timer = maxf(0.0, _rain_evap_timer - delta)
		if _rain_evap_timer <= 0.0:
			set_rain_evaporate(false)
	if _furnace_flare_timer > 0.0:
		_furnace_flare_timer = maxf(0.0, _furnace_flare_timer - delta)

	_update_lights()
	var furn_prox := clampf((player.global_position.x - 3200.0) / 1360.0, 0.0, 1.0)
	if _furnace_extinguished:
		furn_prox = 0.0
	AudioManager.set_furnace_proximity(furn_prox)

	if _on_title:
		# Subtle breathing camera drift on the live rainy-night title screen
		var sway_x := 275.0 + sin(_pulse_time * 0.35) * 14.0
		camera.global_position = camera.global_position.lerp(Vector2(sway_x, -56.0), 1.0 - exp(-2.5 * delta))
		Level01Visuals.update_parallax(_visual_refs, _get_effective_cam_center(), _pulse_time)
		return

	if cutscene_player.is_active():
		Level01Visuals.update_parallax(_visual_refs, _get_effective_cam_center(), _pulse_time)
		return

	if not _opening_whisper_done:
		_opening_whisper_timer -= delta
		if _opening_whisper_timer <= 0.0:
			_opening_whisper_done = true
			whisper_subtitle.show_once(&"zone1_rain", "雨很大。火还没有熄。")

	_update_zone_triggers()
	_update_camera(delta)
	Level01Visuals.update_parallax(_visual_refs, _get_effective_cam_center(), _pulse_time)


func _update_lights() -> void:
	if _furnace_light != null and not _furnace_extinguished:
		var flare_boost := 1.15 if _furnace_flare_timer > 0.0 else 0.0
		_furnace_light.energy = 1.55 + flare_boost + 0.22 * sin(_pulse_time * 4.2) + 0.12 * sin(_pulse_time * 9.7)
	for i in range(_brazier_lights.size()):
		var bl := _brazier_lights[i] as PointLight2D
		if bl != null:
			bl.energy = 0.72 + 0.16 * sin(_pulse_time * 5.1 + float(i) * 1.9)
	if _ambient_embers != null:
		var in_furnace := player.global_position.x > 3600.0
		_ambient_embers.speed_scale = 1.35 if in_furnace else 1.0


func set_rain_evaporate(evaporating: bool) -> void:
	if _rain_far != null:
		_rain_far.emitting = not evaporating
	if _rain_mid != null:
		_rain_mid.emitting = not evaporating
	if _rain_front != null:
		_rain_front.emitting = not evaporating
	AudioManager.set_rain_evaporate(evaporating)


func extinguish_furnace() -> void:
	_furnace_extinguished = true
	var tw := create_tween().set_parallel(true)
	if _furnace_fire != null:
		tw.tween_property(_furnace_fire, "modulate:a", 0.0, 1.4)
	if _furnace_light != null:
		tw.tween_property(_furnace_light, "energy", 0.0, 1.8)


func _update_zone_triggers() -> void:
	if player.current_state == Player.ActionState.DEAD:
		return

	var px := player.global_position.x

	# Zone 1 Wave 1 (no lock walls)
	if not _wave1_triggered and not _wave1_cleared and px >= 320.0:
		_wave1_triggered = true
		for enemy in _wave1_enemies:
			enemy.set_active(true)
		_check_wave1_last_survivor()

	# Zone 1 Wave 2 (no lock walls)
	if not _wave2_triggered and not _wave2_cleared and px >= 1000.0:
		_wave2_triggered = true
		for enemy in _wave2_enemies:
			enemy.set_active(true)

	# Zone 2 Checkpoint & Banner
	if not _zone2_entered and px >= 1620.0:
		_zone2_entered = true
		_set_checkpoint(1, CHECKPOINT_ZONE_2)
		area_banner.show_banner("残碑演武廊", "旧徒试刃处")

	# Zone 2 Whisper near broken blade mound
	if px >= 1820.0 and px <= 2100.0:
		whisper_subtitle.show_once(&"zone2_stele", "宁烧心血，不肯交刀。")

	# Zone 2 Elite Lock Arena
	if not _elite_triggered and not _elite_cleared and px >= 1860.0:
		_elite_triggered = true
		_set_gate_pair_active(elite_left_gate, elite_right_gate, true)
		player.set_arena_bounds(ELITE_MIN_X, ELITE_MAX_X)
		elite_warden.set_arena_bounds(ELITE_MIN_X, ELITE_MAX_X)
		elite_warden.set_active(true)
		player_hud.show_elite_bar(elite_warden)

	# Zone 3 Broken-Pillar Bridge (zoom out slightly, drain battle BGM)
	if not _zone3_entered and px >= 2920.0:
		_zone3_entered = true
		_set_checkpoint(2, CHECKPOINT_ZONE_3)
		area_banner.show_banner("断柱长桥", "通往正殿")
		AudioManager.set_bgm_state(&"bridge", 1.8)

	var want_bridge_zoom := px >= 2920.0 and px < 3780.0
	if want_bridge_zoom != _in_bridge_zoom:
		_in_bridge_zoom = want_bridge_zoom
		CombatFeel.set_base_zoom(BRIDGE_ZOOM if _in_bridge_zoom else NORMAL_ZOOM, 1.0)

	# Zone 4 Checkpoint (auto full heal before Boss!)
	if not _zone4_entered and px >= 3840.0:
		_zone4_entered = true
		_set_checkpoint(3, CHECKPOINT_ZONE_4)

	# Zone 4 Boss Arena Gate & Furnace Master Boss fight
	if not _boss_gate_triggered and not _boss_cleared and px >= 4020.0:
		_boss_gate_triggered = true
		_set_gate_pair_active(boss_left_gate, boss_right_gate, true)
		player.set_arena_bounds(BOSS_MIN_X, BOSS_MAX_X)
		if not _boss_intro_seen and not skip_cutscenes_for_test:
			_boss_intro_seen = true
			game_ui_layer.visible = false
			cutscene_player.play_boss_intro(_make_cutscene_ctx())
		else:
			_boss_intro_seen = true
			boss_master.set_active(true)
			player_hud.show_elite_bar(boss_master)
			area_banner.show_banner("熄烬剑炉", "末代守炉人")
			AudioManager.set_bgm_state(&"boss_p1", 1.0)


func _update_camera(delta: float) -> void:
	if CombatFeel.is_in_execution():
		return
	var target_x := clampf(player.global_position.x + player.facing * 36.0, 0.0, 5200.0)
	var target_y := player.global_position.y - (62.0 if _in_bridge_zoom else 48.0)
	camera.global_position = camera.global_position.lerp(Vector2(target_x, target_y), 1.0 - exp(-7.5 * delta))


func _get_effective_cam_center() -> Vector2:
	if camera == null:
		return Vector2.ZERO
	if is_inside_tree():
		var vp_size := get_viewport_rect().size
		if vp_size.x > 0.0 and vp_size.y > 0.0:
			var half_w := (vp_size.x * 0.5) / maxf(camera.zoom.x, 0.001)
			var half_h := (vp_size.y * 0.5) / maxf(camera.zoom.y, 0.001)
			var cx := clampf(camera.global_position.x, float(camera.limit_left) + half_w, float(camera.limit_right) - half_w)
			var cy := clampf(camera.global_position.y, float(camera.limit_top) + half_h, float(camera.limit_bottom) - half_h)
			return Vector2(cx, cy)
	return camera.global_position


func _on_wave_enemy_died(_enemy: EnemyBase) -> void:
	if not _wave1_cleared:
		_check_wave1_last_survivor()
	if not _wave2_cleared and _count_alive(_wave2_enemies) == 0:
		_wave2_cleared = true


func _check_wave1_last_survivor() -> void:
	var alive: Array[EnemyBase] = []
	for enemy in _wave1_enemies:
		if not enemy.is_dead:
			alive.append(enemy)
	if alive.is_empty():
		_wave1_cleared = true
	elif alive.size() == 1:
		alive[0].lock_executable_on_low_hp = true


func _count_alive(list: Array[EnemyBase]) -> int:
	var count := 0
	for enemy in list:
		if not enemy.is_dead:
			count += 1
	return count


func _on_elite_stats_changed(enemy: EnemyBase) -> void:
	if _elite_triggered and not _elite_cleared:
		player_hud.update_elite_stats(enemy)


func _on_boss_stats_changed(enemy: EnemyBase) -> void:
	if _boss_gate_triggered and not _boss_cleared:
		player_hud.update_elite_stats(enemy)


func _on_boss_phase2_started(_boss: FurnaceMaster) -> void:
	player_hud.set_boss_phase2_glow(true)


func _on_boss_phase2_burst(_boss: FurnaceMaster) -> void:
	_rain_evap_timer = 2.5
	_furnace_flare_timer = 2.5
	set_rain_evaporate(true)
	player_hud.set_boss_phase2_glow(true)
	whisper_subtitle.show_once(&"boss_phase2", "来！看谁先断！")
	AudioManager.set_bgm_state(&"boss_p2", 0.9)


func _on_boss_finale_requested(_boss: FurnaceMaster) -> void:
	_boss_cleared = true
	for hazard in get_tree().get_nodes_in_group("hazards"):
		hazard.queue_free()
	player_hud.hide_elite_bar()
	game_ui_layer.visible = false
	cutscene_player.play_boss_finale(_make_cutscene_ctx())


func _on_posture_broken(_enemy: EnemyBase) -> void:
	player_hud.trigger_posture_shatter()


func _on_elite_died(_enemy: EnemyBase) -> void:
	_elite_cleared = true
	_set_gate_pair_active(elite_left_gate, elite_right_gate, false)
	player.set_arena_bounds(LEVEL_MIN_X, LEVEL_MAX_X)
	player_hud.hide_elite_bar()


func _set_checkpoint(idx: int, pos: Vector2) -> void:
	if idx > _checkpoint_index:
		_checkpoint_index = idx
		_checkpoint_pos = pos
		player.refill_hp_silent()


func _on_player_died() -> void:
	player.set_input_locked(true)
	death_overlay.show_death()


func _retry_from_checkpoint() -> void:
	get_tree().paused = false
	for hazard in get_tree().get_nodes_in_group("hazards"):
		hazard.queue_free()

	_in_bridge_zoom = _checkpoint_index == 2
	CombatFeel.base_zoom = BRIDGE_ZOOM if _in_bridge_zoom else NORMAL_ZOOM
	CombatFeel.reset_camera_effects()
	death_overlay.hide_death()
	player.set_arena_bounds(LEVEL_MIN_X, LEVEL_MAX_X)
	player.reset_for_checkpoint(_checkpoint_pos)

	if _checkpoint_index == 0:
		if not _wave1_cleared:
			_wave1_triggered = false
			for enemy in _wave1_enemies:
				enemy.lock_executable_on_low_hp = false
				enemy.reset_enemy()
		if not _wave2_cleared:
			_wave2_triggered = false
			for enemy in _wave2_enemies:
				enemy.reset_enemy()
	elif _checkpoint_index == 1 and not _elite_cleared:
		_elite_triggered = false
		_set_gate_pair_active(elite_left_gate, elite_right_gate, false)
		elite_warden.reset_enemy()
		player_hud.hide_elite_bar()
	elif _checkpoint_index == 3:
		_boss_gate_triggered = false
		_rain_evap_timer = 0.0
		_furnace_flare_timer = 0.0
		set_rain_evaporate(false)
		_set_gate_pair_active(boss_left_gate, boss_right_gate, false)
		boss_master.reset_enemy()
		player_hud.set_boss_phase2_glow(false)
		player_hud.hide_elite_bar()
		AudioManager.set_bgm_state(&"bridge", 1.0)

	camera.global_position = Vector2(_checkpoint_pos.x + 80.0, _checkpoint_pos.y - 48.0)


func _set_gate_pair_active(left_gate: StaticBody2D, right_gate: StaticBody2D, active: bool) -> void:
	for gate in [left_gate, right_gate]:
		var col := gate.get_node("CollisionShape2D") as CollisionShape2D
		col.set_deferred("disabled", not active)
		var visual := gate.get_node("MistVisual") as ColorRect
		visual.visible = active
