class_name Hurtbox
extends Area2D

signal hit_received(attack_data: AttackData)

var invulnerable: bool = false
var owner_actor: Node2D = null


func _ready() -> void:
	monitoring = false
	monitorable = true


func receive_hit(data: AttackData) -> bool:
	if invulnerable:
		return false
	if owner_actor != null and data.attacker == owner_actor:
		return false
	hit_received.emit(data)
	return true
