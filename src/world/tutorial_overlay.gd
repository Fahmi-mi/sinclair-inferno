extends Control

enum Step {
	BASIC_ATTACK = 0,
	END_TURN = 1,
	ENEMY_HOVER = 2,
	SKILL_TIPS = 3,
	DONE = 4,
}

@onready var overlays_control: Control = $OverlaysControl

var current_step: int = Step.BASIC_ATTACK
var overlay_active: bool = false
var _is_transitioning: bool = false


func _ready() -> void:
	for overlay: Control in overlays_control.get_children():
		overlay.modulate.a = 0.0
	toggle_mouse_filter_stop(false)

	if SaveMangement.is_tutorial_overlay_done():
		visible = false
		queue_free()
		return

	EventBus.on_game_entered.connect(_on_game_entered)
	EventBus.on_player_action_finished.connect(_on_player_action_finished)
	EventBus.on_turn_started.connect(_on_turn_started)


func fade_in(node: Control) -> Tween:
	var new_tween := create_tween()
	new_tween.tween_property(node, "modulate:a", 1.0, 0.2)
	return new_tween


func fade_out(node: Control) -> Tween:
	var new_tween := create_tween()
	new_tween.tween_property(node, "modulate:a", 0.0, 0.2)
	return new_tween


func show_overlay(step: int) -> void:
	if overlay_active or _is_transitioning:
		return
	if step < 0 or step >= overlays_control.get_child_count():
		return

	var overlay: Control = overlays_control.get_child(step)
	overlay.visible = true
	overlay_active = true
	toggle_mouse_filter_stop(true)
	fade_in(overlay)


func close_overlay() -> void:
	if not overlay_active or _is_transitioning:
		return
	if current_step < 0 or current_step >= overlays_control.get_child_count():
		return

	_is_transitioning = true
	overlay_active = false

	var overlay: Control = overlays_control.get_child(current_step)
	var tween := fade_out(overlay)
	var closed_step := current_step
	current_step += 1

	await tween.finished
	toggle_mouse_filter_stop(false)
	_is_transitioning = false

	if closed_step == Step.ENEMY_HOVER:
		show_overlay(Step.SKILL_TIPS)
	elif current_step >= Step.DONE:
		_finish_tutorial()


func _finish_tutorial() -> void:
	SaveMangement.set_tutorial_overlay_done(true)
	visible = false
	queue_free()


func toggle_mouse_filter_stop(stop: bool = true) -> void:
	for overlay: Control in overlays_control.get_children():
		overlay.mouse_filter = Control.MOUSE_FILTER_STOP if stop else Control.MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if not overlay_active:
		return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		close_overlay()


func _on_game_entered() -> void:
	if current_step == Step.BASIC_ATTACK:
		show_overlay(Step.BASIC_ATTACK)


func _on_player_action_finished(_action_type: String, _card_data: CardData) -> void:
	if current_step == Step.END_TURN:
		show_overlay(Step.END_TURN)


func _on_turn_started(is_player_turn: bool) -> void:
	if is_player_turn and current_step == Step.ENEMY_HOVER:
		show_overlay(Step.ENEMY_HOVER)
