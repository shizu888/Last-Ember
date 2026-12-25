extends Node2D

@onready var camera: Camera2D = $MainCamera
@onready var player: Player = $World/Player
@onready var dummy: SparringDummy = $World/SparringDummy
@onready var state_label: Label = $UiLayer/DebugPanel/Margin/VBox/StateLabel
@onready var event_label: Label = $UiLayer/DebugPanel/Margin/VBox/EventLabel
@onready var hint_label: Label = $UiLayer/DebugPanel/Margin/VBox/HintLabel

var _last_state_text := "待机"
var _last_event_text := "木桩会自动交替出招：白金光用 K/右键 弹反，猩红光用 L/Shift 虚影闪避"


func _ready() -> void:
	CombatFeel.register_camera(camera)
	player.state_text_changed.connect(_on_player_state_changed)
	player.combat_event_logged.connect(_on_combat_event_logged)
	hint_label.text = "操作: A/D 移动 | Space/W 跳 | J/左键 三段斩&处决 | K/右键 弹反 | L/Shift 闪避   [调试: 1 白金光 | 2 猩红光 | 3 立即破防 | R 重置]"
	_refresh_labels()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.physical_keycode:
			KEY_1:
				dummy.force_attack(false)
				_on_combat_event_logged("手动触发：白金光横斩 → 迎击按 K / 右键 弹反")
			KEY_2:
				dummy.force_attack(true)
				_on_combat_event_logged("手动触发：猩红光跳劈 → 命中前按 L / Shift 虚影闪避")
			KEY_3:
				dummy.force_posture_break()
				_on_combat_event_logged("木桩已破防（头顶红菱）→ 贴近按 J / 左键 触发 5.4x 实机处决")
			KEY_R:
				dummy.reset_dummy()
				_on_combat_event_logged("木桩已重置")


func _process(delta: float) -> void:
	if not CombatFeel.is_in_execution():
		var target_x := clampf(player.global_position.x * 0.35, -80.0, 80.0)
		camera.global_position = camera.global_position.lerp(Vector2(target_x, -10.0), 1.0 - exp(-8.0 * delta))
	_refresh_labels()


func _on_player_state_changed(txt: String) -> void:
	_last_state_text = txt


func _on_combat_event_logged(txt: String) -> void:
	_last_event_text = txt


func _refresh_labels() -> void:
	var flame_txt := "炽焰刀: %.1fs" % player.flame_blade_timer if player.flame_blade_timer > 0.0 else "炽焰刀: 未激活"
	var exec_txt := " | [可处决: 靠近按 J]" if dummy.can_be_executed() else ""
	state_label.text = "状态: %s  |  %s  |  木桩 HP %d/%d  架势 %d/%d%s" % [
		_last_state_text,
		flame_txt,
		dummy.hp,
		SparringDummy.MAX_HP,
		dummy.posture,
		SparringDummy.MAX_POSTURE,
		exec_txt,
	]
	event_label.text = _last_event_text
