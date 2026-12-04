class_name CardPopup
extends Control

@onready var card_name: Label = %CardName
@onready var card_description: RichTextLabel = %CardDescription

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#self.visible = false
	self.modulate.a = 0


func setup(name: String, description: String) -> void:
	card_name.text = name
	card_description.text = description

func set_description(description: String) -> void:
	card_description.text = description
