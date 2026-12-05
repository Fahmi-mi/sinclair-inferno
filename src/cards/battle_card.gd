class_name BattleCard
extends Control

signal clicked(card_id: String)

@export var hover_offset_y: float = -24.0
@export var hover_duration: float = 0.14

@export var wrath_effect: PackedScene
@export var sloth_effect: PackedScene
@export var pride_effect: PackedScene
@export var greed_effect: PackedScene

@onready var visual_slot: Control = $VisualSlot
@onready var card_popup: CardPopup = $CardPopup

var card_data: CardData
var custom_hover_callback: Callable

var disabled: bool = false:
	set(value):
		disabled = value
		mouse_default_cursor_shape = CURSOR_ARROW if disabled else CURSOR_POINTING_HAND
		modulate = Color(0.6, 0.6, 0.6, 0.85) if disabled else Color.WHITE
		if disabled:
			_animate_hover(false)
		elif _is_pointer_inside:
			_animate_hover(true)

var _hover_tween: Tween
var _is_pointer_inside: bool = false
var _visual_instance: Node
var _effect_instance: Node
var _active_visual_scene: PackedScene

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_ARROW if disabled else CURSOR_POINTING_HAND
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	EventBus.on_card_enhance.connect(_update_card)
	if card_data != null:
		_apply_visual()
		_update_card()

func setup(data: CardData) -> void:
	card_data = data
	card_popup.setup(card_data.display_name, card_data.get_active_description())
	if is_node_ready():
		_apply_visual()
	_update_card()

func _apply_visual() -> void:
	if visual_slot == null:
		return

	if _visual_instance != null and is_instance_valid(_visual_instance):
		_visual_instance.queue_free()
		_visual_instance = null
	_active_visual_scene = null

	if card_data == null:
		return

	var target_visual := card_data.get_active_visual_scene()
	if target_visual == null:
		return

	_active_visual_scene = target_visual
	_visual_instance = target_visual.instantiate()
	if _visual_instance is Control:
		_visual_instance.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_visual_instance.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visual_slot.add_child(_visual_instance)
	if _effect_instance != null and is_instance_valid(_effect_instance):
		visual_slot.move_child(_effect_instance, 0)

func _apply_effect(effect_scene: PackedScene) -> void:
	if visual_slot == null:
		return

	if _effect_instance != null and is_instance_valid(_effect_instance):
		_effect_instance.queue_free()
		_effect_instance = null

	if effect_scene == null:
		return

	_effect_instance = effect_scene.instantiate()
	if _effect_instance is Control:
		_effect_instance.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_effect_instance.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visual_slot.add_child(_effect_instance)
	visual_slot.move_child(_effect_instance, 0)

func _update_card() -> void:
	if card_data == null:
		return

	if is_node_ready() and card_data.get_active_visual_scene() != _active_visual_scene:
		_apply_visual()

	if card_data.is_in_enhance_mode():
		_apply_effect(null)
	else:
		match GameManagement.state_card:
			GameManagement.StateCard.NORMAL:
				_apply_effect(null)
			GameManagement.StateCard.WRATH:
				_apply_effect(wrath_effect)
			GameManagement.StateCard.SLOTH:
				_apply_effect(sloth_effect)
			GameManagement.StateCard.PRIDE:
				_apply_effect(pride_effect)
			GameManagement.StateCard.GREED:
				_apply_effect(greed_effect)

	card_popup.set_description(card_data.get_active_description())

func _gui_input(event: InputEvent) -> void:
	if disabled:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		_on_clicked()
		accept_event()
	

func _on_clicked() -> void:
	if card_data == null or card_data.id.is_empty():
		return
	clicked.emit(card_data.id)
	EventBus.on_card_requested.emit(card_data)

func _on_mouse_entered() -> void:
	_is_pointer_inside = true
	if disabled:
		return
	#card_popup.visible = true
	_animate_hover(true)

func _on_mouse_exited() -> void:
	_is_pointer_inside = false
	#card_popup.visible = false
	_animate_hover(false)

func _animate_hover(hovered: bool) -> void:
	if custom_hover_callback.is_valid():
		custom_hover_callback.call(self, hovered)
	if visual_slot == null:
		return
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()

	z_index = 10 if hovered else 0
	var target_y := hover_offset_y if hovered else 0.0
	_hover_tween = create_tween()
	_hover_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_hover_tween.tween_property(visual_slot, "position:y", target_y, hover_duration)
	if hovered:
		_hover_tween.tween_property(card_popup, "modulate:a", 1.0, 0.2)
	else:
		_hover_tween.tween_property(card_popup, "modulate:a", 0.0, 0.2)
