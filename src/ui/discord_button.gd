extends PanelContainer


func _ready() -> void:
	var link_button: Control = get_node_or_null("LinkButton")
	if link_button:
		link_button.mouse_entered.connect(_on_mouse_entered)
		link_button.mouse_exited.connect(_on_mouse_exited)


func _on_mouse_entered() -> void:
	modulate.a = 0.5


func _on_mouse_exited() -> void:
	modulate.a = 1.0
