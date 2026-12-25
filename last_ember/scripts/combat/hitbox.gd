class_name Hitbox
extends Area2D

signal landed_hit(hurtbox: Hurtbox, attack_data: AttackData)

var current_attack: AttackData = null
var _hit_targets: Dictionary = {}


func _ready() -> void:
	monitoring = false
	monitorable = false
	area_entered.connect(_on_area_entered)


func activate(data: AttackData) -> void:
	current_attack = data
	_hit_targets.clear()
	monitoring = true


func deactivate() -> void:
	monitoring = false
	current_attack = null
	_hit_targets.clear()


func _on_area_entered(area: Area2D) -> void:
	if current_attack == null:
		return
	if area is Hurtbox:
		var target_hurtbox := area as Hurtbox
		var target_id := target_hurtbox.get_instance_id()
		if _hit_targets.has(target_id):
			return
		_hit_targets[target_id] = true
		var accepted: bool = target_hurtbox.receive_hit(current_attack)
		if accepted:
			landed_hit.emit(target_hurtbox, current_attack)
