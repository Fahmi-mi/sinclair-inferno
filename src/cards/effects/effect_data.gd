class_name EffectData
extends Resource

@export_group("Action Effects")
@export var damage: int = 0
@export var shield: int = 0
@export var shield_duration: int = 1
@export var heal: int = 0
@export var lifesteal_percent: int = 0

@export_group("Status Effects")
@export var self_statuses: Array[CardStatusEntry] = []
@export var enemy_statuses: Array[CardStatusEntry] = []

func has_effects() -> bool:
	return (
		damage > 0
		or shield > 0
		or heal > 0
		or lifesteal_percent > 0
		or not self_statuses.is_empty()
		or not enemy_statuses.is_empty()
	)
