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

@export_group("Attack Tween")
@export var attack_lunge_distance: float = 40.0
@export var attack_in_duration: float = 0.08
@export var attack_out_duration: float = 0.14

@export_group("Hit Shake Tween")
@export var hit_shake_radius: float = 10.0
@export var hit_shake_steps: int = 6
@export var hit_shake_step_duration: float = 0.03

var current_state: State = State.IDLE
var _sprite: AnimatedSprite2D
var _target_node: Node2D
var _rest_position: Vector2 = Vector2.ZERO
var _active_tween: Tween

var phase: int = SaveMangement.get_defeated_enemies().size()
#var phase: int = 4

func set_phase(new_phase: int) -> void:
	if new_phase == phase:
		return
	phase = new_phase
	# Swap the idle loop right away; other states pick up the new phase next time they play
	if _sprite and current_state == State.IDLE:
		var anim := _get_anim_name()
		if _sprite.sprite_frames and _sprite.sprite_frames.has_animation(anim):
			_sprite.play(anim)
func _get_anim_name() -> String:
	return "p%d-%s" % [phase, get_state_name()]

func _ready() -> void:
	_target_node = get_parent() as Node2D
	if _target_node != null:
		_rest_position = _target_node.position
		
func bind_sprite(sprite: AnimatedSprite2D) -> void:
	if _sprite and _sprite.animation_finished.is_connected(_on_sprite_animation_finished):
		_sprite.animation_finished.disconnect(_on_sprite_animation_finished)
		
	_sprite = sprite
	if _sprite:
		_sprite.animation_finished.connect(_on_sprite_animation_finished)
		
func reset_to_idle() -> void:
	_stop_active_tween()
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
	#var anim_name := get_state_name()
	var anim_name := _get_anim_name()
	state_changed.emit(anim_name)
	
	if _sprite == null or _sprite.sprite_frames == null or not _sprite.sprite_frames.has_animation(anim_name):
		if emit_action_done and _is_action_state(current_state):
			if current_state == State.ATTACK:
				_play_attack_tween()
				return
			if current_state == State.HIT:
				_play_hit_shake_tween()
				return
			if current_state != State.DEAD:
				current_state = State.IDLE
				state_changed.emit(get_state_name())
			action_animation_finished.emit.call_deferred()
		return
		
	_stop_active_tween()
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
	
func _prepare_tween() -> Tween:
	if _target_node == null:
		_target_node = get_parent() as Node2D
	if _target_node == null or not is_inside_tree():
		return null
		
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
		_target_node.position = _rest_position
	else:
		_rest_position = _target_node.position
		
	_active_tween = create_tween()
	return _active_tween
	
func _stop_active_tween() -> void:
	if _active_tween != null and _active_tween.is_valid():
		_active_tween.kill()
		if _target_node != null:
			_target_node.position = _rest_position
	_active_tween = null
	
func _play_attack_tween() -> void:
	var tween := _prepare_tween()
	if tween == null:
		_finish_fallback_action(true)
		return
		
	var dir := -1.0 if _target_node.is_in_group("enemy") else 1.0
	var forward_pos := _rest_position + Vector2(attack_lunge_distance * dir, 0.0)
	tween.tween_property(_target_node, "position", forward_pos, attack_in_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(_target_node, "position", _rest_position, attack_out_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	
	if not is_inside_tree() or _active_tween != tween:
		return
	_active_tween = null
	_finish_fallback_action(false)
	
func _play_hit_shake_tween() -> void:
	var tween := _prepare_tween()
	if tween == null:
		_finish_fallback_action(true)
		return
		
	var steps := maxi(1, hit_shake_steps)
	for i in steps:
		var angle := randf() * TAU
		var dist := randf_range(0.4, 1.0) * hit_shake_radius
		var offset := Vector2(cos(angle), sin(angle)) * dist
		tween.tween_property(_target_node, "position", _rest_position + offset, hit_shake_step_duration)
	tween.tween_property(_target_node, "position", _rest_position, 0.02)
	await tween.finished
	
	if not is_inside_tree() or _active_tween != tween:
		return
	_active_tween = null
	_finish_fallback_action(false)
	
func _finish_fallback_action(deferred: bool) -> void:
	if current_state != State.DEAD:
		current_state = State.IDLE
		state_changed.emit(get_state_name())
	if deferred:
		action_animation_finished.emit.call_deferred()
	else:
		action_animation_finished.emit()
