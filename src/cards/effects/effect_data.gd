class_name EffectData
extends Resource

@export_group("Action Effects")
@export var damage: int = 0
@export var shield: int = 0
@export var heal: int = 0

@export_group("Status Effects")
@export var self_statuses: Array[CardStatusEntry] = []
@export var enemy_statuses: Array[CardStatusEntry] = []
