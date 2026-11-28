class_name EntityStateMachine
extends Node

enum State {
	IDLE,
	ATTACK,
	HIT,
	DEFEND,
	DEAD
}

const STATE_NAMES := {
	State.IDLE: "idle",
	State.ATTACK: "attack",
	State.HIT: "hit",
	State.DEFEND: "defend",
	State.DEAD: "dead"
}

signal state_changed(state_name: String)
signal action_animation_finished

var current_state: State = State.IDLE
var _sprite: AnimatedSprite2D

func bind_sprite(sprite: AnimatedSprite2D) -> void:
	if _sprite and _sprite.animation_finished.is_connected(_on_sprite_animation_finished):
		_sprite.animation_finished.disconnect(_on_sprite_animation_finished)
		
	_sprite = sprite
	if _sprite:
		_sprite.animation_finished.connect(_on_sprite_animation_finished)
		
func reset_to_idle() -> void:
	current_state = State.IDLE
	_apply_current_state(false)
	
func play_state(state: State) -> void:
	if current_state == State.DEAD:
		if _is_action_state(state):
			action_animation_finished.emit.call_deferred()
		return
		
	current_state = state
	_apply_current_state(true)
	
func get_state_name() -> String:
	return STATE_NAMES.get(current_state, "idle")
	
func _apply_current_state(emit_action_done: bool) -> void:
	var anim_name := get_state_name()
	state_changed.emit(anim_name)
	
	if _sprite == null or _sprite.sprite_frames == null or not _sprite.sprite_frames.has_animation(anim_name):
		if emit_action_done and _is_action_state(current_state):
			if current_state != State.DEAD:
				current_state = State.IDLE
				state_changed.emit(get_state_name())
			action_animation_finished.emit.call_deferred()
		return
		
	_sprite.play(anim_name)
	
func _on_sprite_animation_finished() -> void:
	if not _is_action_state(current_state):
		return
		
	if current_state != State.DEAD:
		current_state = State.IDLE
		_apply_current_state(false)
		
	action_animation_finished.emit()
	
func _is_action_state(state: State) -> bool:
	return state in [State.ATTACK, State.HIT, State.DEFEND, State.DEAD]
