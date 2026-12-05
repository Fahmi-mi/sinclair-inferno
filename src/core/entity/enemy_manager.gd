class_name EnemyManager
extends Node2D

@export var enemies: Array[EntityData] = []

var current_enemy_data: EntityData
var current_enemy: EnemyEntity

func _ready() -> void:
	load_or_spawn_enemy()
	
func load_or_spawn_enemy() -> EnemyEntity:
	if enemies.is_empty():
		push_warning("EnemyManager: Fill Enemy from inspector")
		return null
		
	var saved_id = SaveMangement.get_current_enemy()
	if saved_id != null and not saved_id.is_empty():
		current_enemy_data = find_enemy_by_id(saved_id)
		
	if current_enemy_data == null:
		current_enemy_data = choose_enemy()
		if current_enemy_data != null:
			SaveMangement.set_current_enemy(current_enemy_data.entity_id)
			
	if current_enemy_data == null:
		EventBus.on_game_ended.emit()
		return null
		
	return spawn_enemy(current_enemy_data)
	
func choose_enemy() -> EntityData:
	var defeated : Array[String] = SaveMangement.get_defeated_enemies()
	var valid_enemies: Array[EntityData] = []
	for data in enemies:
		if data != null and data.packed_scene != null and not defeated.has(data.entity_id):
			valid_enemies.append(data)
			
	if valid_enemies.is_empty():
		return null
		
	if not SaveMangement.is_tutorial_wrath_done():
		SaveMangement.set_tutorial_wrath_done(true)
		for data in valid_enemies:
			if data.entity_id == "wrath":
				return data
				
	return valid_enemies.pick_random()
	
func find_enemy_by_id(id: String) -> EntityData:
	for data in enemies:
		if data != null and data.entity_id == id:
			return data
	return null
	
func spawn_enemy(data: EntityData) -> EnemyEntity:
	if data == null or data.packed_scene == null:
		push_warning("EnemyManager: EntityData atau packed_scene null.")
		return null
		
	clear_current_enemy()
	
	var instance := data.packed_scene.instantiate()
	if not (instance is EnemyEntity):
		push_warning("EnemyManager: packed_scene root harus extends EnemyEntity.")
		instance.queue_free()
		return null
		
	current_enemy = instance as EnemyEntity
	current_enemy.entity_data = data
	current_enemy.enemy_name = data.entity_name
	add_child(current_enemy)
	return current_enemy
	
func clear_current_enemy() -> void:
	if current_enemy != null and is_instance_valid(current_enemy):
		current_enemy.queue_free()
	current_enemy = null
	
func clear_saved_enemy() -> void:
	current_enemy_data = null
	SaveMangement.set_current_enemy("")
