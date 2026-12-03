extends TextureRect

@onready var status_effect_panel: PanelContainer = $StatusEffectPanel
@onready var status_description: RichTextLabel = $StatusEffectPanel/MarginContainer/StatusDescription
@onready var stack_panel: PanelContainer = $StackPanel
@onready var stack_count_label: Label = %StackCount
@export var stack_count: int = 0

var _status_id: String = ""
var _status_entry: Dictionary = {}

func _ready() -> void:
	status_effect_panel.visible = false
	if not _status_id.is_empty():
		_refresh_view()
	else:
		_update_badge(stack_count if stack_count > 0 else 0)

func setup(status_id: String, entry: Dictionary) -> void:
	_status_id = status_id
	_status_entry = entry.duplicate(true)
	if is_node_ready():
		_refresh_view()

func _refresh_view() -> void:
	var icon := StatusDB.get_icon(_status_id)
	if icon != null:
		texture = icon
		
	var display_name := StatusDB.get_display_name(_status_id)
	var description := StatusDB.format_description(_status_id, _status_entry)
	status_description.text = "%s\n%s" % [display_name, description]
	
	var stacks := int(_status_entry.get("stacks", 0))
	var duration := int(_status_entry.get("duration", -1))
	var badge_value := stacks if StatusDB.is_stackable(_status_id) else duration
	_update_badge(badge_value)

func _update_badge(value: int) -> void:
	var should_show := value > 0
	stack_panel.visible = should_show
	stack_count_label.visible = should_show
	if should_show:
		stack_count_label.text = str(value)

func _on_mouse_entered() -> void:
	status_effect_panel.visible = true

func _on_mouse_exited() -> void:
	status_effect_panel.visible = false
