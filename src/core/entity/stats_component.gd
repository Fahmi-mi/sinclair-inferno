class_name StatsComponent
extends Node

signal hp_changed(current_hp: int, max_hp: int)
signal died

var max_hp: int = 0
var current_hp: int = 0
var attack: int = 0
var defense: int = 0
var temp_defense: int = 0

func initialize(stats: EntityStats, starting_hp: int = -1) -> void:
	max_hp = maxi(1, stats.max_hp)
	attack = maxi(0, stats.attack)
	defense = maxi(0, stats.defense)
	temp_defense = 0
	
	if starting_hp >= 0:
		current_hp = clampi(starting_hp, 0, max_hp)
	else:
		current_hp = max_hp
		
	hp_changed.emit(current_hp, max_hp)
	
func take_damage(raw_damage: int) -> int:
	if not is_alive():
		return 0
		
	var effective_defense := defense + temp_defense
	var final_damage := maxi(1, raw_damage - effective_defense)
	current_hp = maxi(0, current_hp - final_damage)
	hp_changed.emit(current_hp, max_hp)
	
	if current_hp == 0:
		died.emit()
		
	return final_damage
	
func apply_defend() -> void:
	temp_defense += defense
	
func reset_turn_modifiers() -> void:
	temp_defense = 0
	
func is_alive() -> bool:
	return current_hp > 0
