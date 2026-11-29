extends TextureRect

@onready var status_effect_panel: PanelContainer = $StatusEffectPanel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	status_effect_panel.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_mouse_entered() -> void:
	status_effect_panel.visible = true


func _on_mouse_exited() -> void:
	status_effect_panel.visible = false
