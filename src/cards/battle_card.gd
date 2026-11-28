class_name BattleCard
extends Control

signal clicked(card_id: String)

@export var hover_offset_y: float = -24.0
@export var hover_duration: float = 0.14

@onready var visual_slot: Control = $VisualSlot

var card_data: CardData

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

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = CURSOR_ARROW if disabled else CURSOR_POINTING_HAND
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	if card_data != null:
		_apply_visual()

func setup(data: CardData) -> void:
	card_data = data
	if is_node_ready():
		_apply_visual()

func _apply_visual() -> void:
	if visual_slot == null:
		return

	for child in visual_slot.get_children():
		child.queue_free()

	if card_data == null or card_data.visual_scene == null:
		return

	var visual_instance := card_data.visual_scene.instantiate()
	if visual_instance is Control:
		visual_instance.mouse_filter = Control.MOUSE_FILTER_IGNORE
		visual_instance.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visual_slot.add_child(visual_instance)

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
	EventBus.on_action_requested.emit(card_data.id)

func _on_mouse_entered() -> void:
	_is_pointer_inside = true
	if disabled:
		return
	_animate_hover(true)

func _on_mouse_exited() -> void:
	_is_pointer_inside = false
	_animate_hover(false)

func _animate_hover(hovered: bool) -> void:
	if visual_slot == null:
		return
	if _hover_tween != null and _hover_tween.is_valid():
		_hover_tween.kill()

	z_index = 10 if hovered else 0
	var target_y := hover_offset_y if hovered else 0.0
	_hover_tween = create_tween()
	_hover_tween.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_hover_tween.tween_property(visual_slot, "position:y", target_y, hover_duration)
