class_name EnemyStatsPopup
extends Control

@onready var counter_panel: PanelContainer = $HBoxContainer/CounterCardVbox/CounterCard/CounterPanel
@onready var passive_name: Label = %PassiveComponent/Name
@onready var passive_description: RichTextLabel = %PassiveComponent/Description
@onready var attack_name: Label = %AttackComponent/Name
@onready var attack_description: RichTextLabel = %AttackComponent/Description
@onready var skill_name: Label = %SkillComponent/Name
@onready var skill_description: RichTextLabel = %SkillComponent/Description
@onready var enemy_name: Label = %EnemyName
@onready var enemy_description: RichTextLabel = %EnemyDescription

var is_on_panel:bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	counter_panel.visible = false
	self.visible = false

func _on_counter_card_mouse_entered() -> void:
	counter_panel.visible = true


func _on_mouse_exited() -> void:
	EventBus.on_cursor_quit_popup.emit()


func _on_counter_card_mouse_exited() -> void:
	counter_panel.visible = false

func activate_panel(boolean: bool) -> void:
	self.visible = boolean


func _on_mouse_entered() -> void:
	is_on_panel = true
