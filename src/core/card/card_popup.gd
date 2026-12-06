class_name CardPopup
extends Control

@onready var card_name: Label = %CardName
@onready var card_description: RichTextLabel = %CardDescription
@onready var panel: PanelContainer = $SkillAndStatPanel

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	#self.visible = false
	self.modulate.a = 0


func setup(name: String, description: String) -> void:
	card_name.text = name
	card_description.text = description

func set_description(description: String) -> void:
	card_description.text = description

func set_popup_below(gap: float = 16.0) -> void:
	set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	offset_left = 0.0
	offset_right = 0.0
	offset_top = gap
	offset_bottom = gap
	grow_horizontal = Control.GROW_DIRECTION_BOTH
	grow_vertical = Control.GROW_DIRECTION_END

	if panel != null:
		panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
		panel.offset_left = -62.0
		panel.offset_right = 62.0
		panel.offset_top = 0.0
		panel.offset_bottom = 124.0
		panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
		panel.grow_vertical = Control.GROW_DIRECTION_END
