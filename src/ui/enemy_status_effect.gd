extends TextureRect

@onready var status_effect_panel: PanelContainer = $StatusEffectPanel
@onready var stack_count_label: Label = %StackCount
@export var stack_count: int = 0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	status_effect_panel.visible = false
	if stack_count == 0:
		stack_count_label.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if stack_count >= 0:
		stack_count_label.visible = true
		stack_count_label.text = str(stack_count)


func _on_mouse_entered() -> void:
	status_effect_panel.visible = true


func _on_mouse_exited() -> void:
	status_effect_panel.visible = false
