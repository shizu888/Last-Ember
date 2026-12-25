class_name StateMachine
extends Node

signal state_changed(old_state: StringName, new_state: StringName)

@export var initial_state: State

var current_state: State
var states: Dictionary = {}


func init(actor: Node2D) -> void:
	for child in get_children():
		if child is State:
			states[child.name] = child
			child.state_machine = self
			child.actor = actor
	if initial_state:
		current_state = initial_state
		current_state.enter()


func transition_to(state_name: StringName, data: Dictionary = {}) -> void:
	if not states.has(state_name):
		push_warning("StateMachine: missing state '%s'" % state_name)
		return
	var old_name: StringName = current_state.name if current_state else &""
	if current_state:
		current_state.exit()
	current_state = states[state_name]
	current_state.enter(data)
	state_changed.emit(old_name, current_state.name)


func physics_update(delta: float) -> void:
	if current_state:
		current_state.physics_update(delta)


func handle_input(event: InputEvent) -> void:
	if current_state:
		current_state.handle_input(event)
