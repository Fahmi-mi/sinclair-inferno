extends Control

@onready var counter_panel: PanelContainer = $HBoxContainer/CounterCardVbox/CounterCard/CounterPanel


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	counter_panel.visible = false


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_counter_card_mouse_entered() -> void:
	counter_panel.visible = true


func _on_mouse_exited() -> void:
	print("Mouse has left panel")


func _on_counter_card_mouse_exited() -> void:
	counter_panel.visible = false
