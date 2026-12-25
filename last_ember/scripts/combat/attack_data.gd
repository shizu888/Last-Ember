class_name AttackData
extends RefCounted

enum TelegraphType {
	NONE,
	PLATINUM,
	CRIMSON,
}

var attack_name: String = ""
var damage: int = 10
var posture_damage: int = 15
var knockback: Vector2 = Vector2(70.0, 0.0)
var hitstop_frames: int = 2
var shake_px: float = 2.5
var telegraph: TelegraphType = TelegraphType.NONE
var is_finisher: bool = false
var is_flame: bool = false
var is_execution: bool = false
var attacker: Node2D = null
var direction: float = 1.0
