class_name EntityData
extends Resource

@export var entity_name: String = "Entity"
@export var entity_id: String
@export var max_hp: int = 20
@export var packed_scene: PackedScene
@export var background_texture: Texture2D

@export_group("Entity Meta")
@export var description: String
@export var attack_name: String
@export var attack_description: String
@export var skill_name: String
@export var skill_description: String
@export var passive_name: String
@export var passive_description: String
@export var counter_texture: Texture
@export var counter_description: String
