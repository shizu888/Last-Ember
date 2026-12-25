extends Node

const SFX_DIR := "res://assets/audio/sfx/"
const AMB_DIR := "res://assets/audio/ambience/"
const BGM_DIR := "res://assets/audio/bgm/"

const POOL_SIZE := 12
const SILENT_DB := -60.0

const SLOT_FILES := {
	&"slash_light": ["slash_light_01.wav", "slash_light_02.ogg", "slash_light_03.ogg"],
	&"slash_heavy": ["slash_heavy_01.wav", "slash_heavy_02.ogg"],
	&"hit_flesh": ["hit_flesh_01.wav", "hit_flesh_02.wav", "hit_flesh_03.wav"],
	&"hit_heavy": ["hit_heavy_01.wav", "hit_heavy_02.wav", "hit_heavy_03.wav"],
	&"parry_clash": ["parry_clash_01.wav", "parry_clash_02.wav", "parry_clash_03.wav"],
	&"parry_ring": ["parry_ring_01.wav", "parry_ring_02.wav"],
	&"guard_chip": ["guard_chip_01.wav", "guard_chip_02.ogg"],
	&"telegraph_platinum": ["telegraph_platinum_01.ogg", "telegraph_platinum_02.ogg"],
	&"telegraph_crimson": ["telegraph_crimson_01.ogg", "telegraph_crimson_02.ogg"],
	&"dodge_whoosh": ["dodge_whoosh_01.ogg", "dodge_whoosh_02.ogg"],
	&"perfect_dodge": ["perfect_dodge_01.wav", "perfect_dodge_02.ogg"],
	&"execute_cut": ["execute_cut_01.wav", "execute_cut_02.wav"],
	&"boss_slam": ["boss_slam_01.ogg", "boss_slam_02.ogg", "boss_slam_03.ogg"],
	&"blade_draw": ["blade_draw_01.ogg", "blade_draw_02.ogg"],
	&"blade_sheathe": ["blade_sheathe_01.ogg", "blade_sheathe_02.ogg"],
	&"blade_break": ["blade_break_01.ogg", "blade_break_02.ogg"],
	&"body_fall": ["body_fall_01.ogg", "body_fall_02.ogg"],
	&"player_hurt": ["player_hurt_01.ogg", "player_hurt_02.ogg"],
	&"ui_select": ["ui_select_01.ogg"],
	&"ui_confirm": ["ui_confirm_01.ogg"],
	&"banner_chime": ["parry_ring_01.wav", "parry_ring_02.wav"],
}

const SLOT_BASE_DB := {
	&"slash_light": -4.0,
	&"slash_heavy": -2.0,
	&"hit_flesh": -2.0,
	&"hit_heavy": 0.0,
	&"parry_clash": 1.0,
	&"parry_ring": -7.0,
	&"guard_chip": -3.0,
	&"telegraph_platinum": -7.0,
	&"telegraph_crimson": -5.0,
	&"dodge_whoosh": -5.0,
	&"perfect_dodge": -5.0,
	&"execute_cut": 1.0,
	&"boss_slam": 1.0,
	&"blade_draw": -4.0,
	&"blade_sheathe": -3.0,
	&"blade_break": 2.0,
	&"body_fall": -4.0,
	&"player_hurt": -1.5,
	&"ui_select": -14.0,
	&"ui_confirm": -8.0,
	&"banner_chime": -14.0,
}

const SLOT_FIXED_PITCH := {
	&"banner_chime": 0.62,
	&"ui_select": 1.05,
	&"ui_confirm": 0.96,
}

var _sfx_slots: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _pool_cursor: int = 0

var _amb_rain: AudioStreamPlayer = null
var _amb_furnace: AudioStreamPlayer = null
var _bgm_normal: AudioStreamPlayer = null
var _bgm_bridge: AudioStreamPlayer = null
var _bgm_boss_p2: AudioStreamPlayer = null

var _bgm_state: StringName = &"silent"
var _bgm_targets: Dictionary = {&"normal": SILENT_DB, &"bridge": SILENT_DB, &"boss_p2": SILENT_DB}
var _bgm_fade_speed: float = 24.0
var _rain_evaporating: bool = false
var _furnace_proximity: float = 0.0
var _vacuum_timer: float = 0.0
var _pool_base_dbs: Array[float] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_pool()
	_load_sfx_slots()
	_load_ambience_and_bgm()


func _build_pool() -> void:
	for i in range(POOL_SIZE):
		var p := AudioStreamPlayer.new()
		p.name = "SfxVoice_%d" % i
		p.bus = &"Master"
		add_child(p)
		_pool.append(p)
		_pool_base_dbs.append(0.0)


func _load_sfx_slots() -> void:
	for slot in SLOT_FILES.keys():
		var arr: Array[AudioStream] = []
		var files: Array = SLOT_FILES[slot]
		for fname in files:
			var path := SFX_DIR + str(fname)
			if ResourceLoader.exists(path):
				var stream := load(path) as AudioStream
				if stream != null:
					arr.append(stream)
		if not arr.is_empty():
			_sfx_slots[slot] = arr


func _try_load_loop_stream(dir_path: String, stem: String) -> AudioStream:
	for ext in [".ogg", ".wav"]:
		var path: String = dir_path + stem + str(ext)
		if ResourceLoader.exists(path):
			var stream := load(path) as AudioStream
			if stream != null:
				if stream is AudioStreamOggVorbis:
					(stream as AudioStreamOggVorbis).loop = true
				elif stream is AudioStreamWAV:
					(stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
				return stream
	return null


func _make_loop_player(node_name: String, stream: AudioStream) -> AudioStreamPlayer:
	if stream == null:
		return null
	var p := AudioStreamPlayer.new()
	p.name = node_name
	p.stream = stream
	p.volume_db = SILENT_DB
	p.bus = &"Master"
	add_child(p)
	p.play()
	return p


func _load_ambience_and_bgm() -> void:
	_amb_rain = _make_loop_player("AmbRain", _try_load_loop_stream(AMB_DIR, "amb_rain"))
	_amb_furnace = _make_loop_player("AmbFurnace", _try_load_loop_stream(AMB_DIR, "amb_furnace"))
	_bgm_normal = _make_loop_player("BgmNormal", _try_load_loop_stream(BGM_DIR, "bgm_normal"))
	_bgm_bridge = _make_loop_player("BgmBridge", _try_load_loop_stream(BGM_DIR, "bgm_bridge"))
	_bgm_boss_p2 = _make_loop_player("BgmBossP2", _try_load_loop_stream(BGM_DIR, "bgm_boss_p2"))


func get_loaded_sfx_slot_count() -> int:
	return _sfx_slots.size()


func get_bgm_state() -> StringName:
	return _bgm_state


func play_sfx(slot: StringName, volume_db_offset: float = 0.0, pitch_override: float = -1.0) -> void:
	if _vacuum_timer > 0.0:
		return
	if not _sfx_slots.has(slot):
		return
	var list: Array = _sfx_slots[slot]
	if list.is_empty():
		return
	var stream := list[randi() % list.size()] as AudioStream
	if stream == null:
		return

	var player := _pool[_pool_cursor]
	var base_db: float = float(SLOT_BASE_DB.get(slot, -2.0)) + volume_db_offset
	_pool_base_dbs[_pool_cursor] = base_db
	_pool_cursor = (_pool_cursor + 1) % POOL_SIZE

	var pitch: float
	if pitch_override > 0.0:
		pitch = pitch_override
	elif SLOT_FIXED_PITCH.has(slot):
		pitch = float(SLOT_FIXED_PITCH[slot]) * randf_range(0.97, 1.03)
	else:
		pitch = randf_range(0.92, 1.08)

	player.stop()
	player.stream = stream
	player.volume_db = base_db
	player.pitch_scale = pitch
	player.play()


func trigger_vacuum_silence(duration_sec: float = 0.10) -> void:
	_vacuum_timer = maxf(_vacuum_timer, duration_sec)
	for p in _pool:
		if p.playing:
			p.volume_db = SILENT_DB
	for lp in [_amb_rain, _amb_furnace, _bgm_normal, _bgm_bridge, _bgm_boss_p2]:
		if lp != null:
			lp.volume_db = SILENT_DB


func set_bgm_state(state: StringName, fade_sec: float = 1.2) -> void:
	_bgm_state = state
	var speed := 60.0 / maxf(fade_sec, 0.08)
	_bgm_fade_speed = speed
	match state:
		&"normal":
			_bgm_targets = {&"normal": -8.0, &"bridge": SILENT_DB, &"boss_p2": SILENT_DB}
		&"bridge":
			_bgm_targets = {&"normal": SILENT_DB, &"bridge": -9.0, &"boss_p2": SILENT_DB}
		&"boss_p1":
			_bgm_targets = {&"normal": -5.5, &"bridge": -14.0, &"boss_p2": SILENT_DB}
		&"boss_p2":
			_bgm_targets = {&"normal": -18.0, &"bridge": -14.0, &"boss_p2": -4.0}
		_:
			_bgm_targets = {&"normal": SILENT_DB, &"bridge": SILENT_DB, &"boss_p2": SILENT_DB}


func set_furnace_proximity(weight: float) -> void:
	_furnace_proximity = clampf(weight, 0.0, 1.0)


func set_rain_evaporate(evaporating: bool) -> void:
	_rain_evaporating = evaporating


func _process(delta: float) -> void:
	var real_delta := delta / maxf(Engine.time_scale, 0.001)
	if _vacuum_timer > 0.0:
		_vacuum_timer = maxf(0.0, _vacuum_timer - real_delta)
		if _vacuum_timer <= 0.0:
			for i in range(POOL_SIZE):
				if _pool[i].playing:
					_pool[i].volume_db = _pool_base_dbs[i]
		return

	if _amb_rain != null:
		var rain_target := -28.0 if _rain_evaporating else -11.0
		_amb_rain.volume_db = move_toward(_amb_rain.volume_db, rain_target, 28.0 * real_delta)

	if _amb_furnace != null:
		var furn_target := lerpf(SILENT_DB, -8.5, _furnace_proximity)
		_amb_furnace.volume_db = move_toward(_amb_furnace.volume_db, furn_target, 22.0 * real_delta)

	if _bgm_normal != null:
		_bgm_normal.volume_db = move_toward(_bgm_normal.volume_db, float(_bgm_targets[&"normal"]), _bgm_fade_speed * real_delta)
	if _bgm_bridge != null:
		_bgm_bridge.volume_db = move_toward(_bgm_bridge.volume_db, float(_bgm_targets[&"bridge"]), _bgm_fade_speed * real_delta)
	if _bgm_boss_p2 != null:
		_bgm_boss_p2.volume_db = move_toward(_bgm_boss_p2.volume_db, float(_bgm_targets[&"boss_p2"]), _bgm_fade_speed * real_delta)


func _exit_tree() -> void:
	for p in _pool:
		if p != null:
			p.stop()
			p.stream = null
	for lp in [_amb_rain, _amb_furnace, _bgm_normal, _bgm_bridge, _bgm_boss_p2]:
		if lp != null:
			lp.stop()
			lp.stream = null
	_sfx_slots.clear()
