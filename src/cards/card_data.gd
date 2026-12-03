class_name CardData
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var visual_scene: PackedScene

@export var desc_card: String = ""
@export var desc_evo_sloth: String = ""
@export var desc_evo_greed: String = ""
@export var desc_evo_wrath: String = ""
@export var desc_evo_pride: String = ""

@export_group("Action Effects")
@export var damage: int = 0
@export var shield: int = 0
@export var heal: int = 0
@export var cooldown_turns: int = 0
@export var trigger_enemy_card: bool = false

@export_group("Status Effects")
@export var self_statuses: Array[CardStatusEntry] = []
@export var enemy_statuses: Array[CardStatusEntry] = []

func has_configured_effects() -> bool:
	return (
		damage > 0
		or shield > 0
		or heal > 0
		or trigger_enemy_card
		or not self_statuses.is_empty()
		or not enemy_statuses.is_empty()
	)
