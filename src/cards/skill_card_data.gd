class_name SkillCardData
extends CardData

@export_group("Skill & Purified")
@export var enhance_state: GameManagement.StateCard = GameManagement.StateCard.NORMAL
@export var purrified_scene: PackedScene
@export var desc_unpurified: String = ""
@export var unpurified_cooldown_turns: int = 0

func is_purified() -> bool:
	return SaveMangement.is_purified(id)

func is_in_enhance_mode() -> bool:
	return not is_purified()

func get_active_visual_scene() -> PackedScene:
	if is_purified() and purrified_scene != null:
		return purrified_scene
	return visual_scene

func get_active_cooldown() -> int:
	if is_in_enhance_mode():
		return unpurified_cooldown_turns
	return cooldown_turns

func get_active_description() -> String:
	if is_in_enhance_mode() and not desc_unpurified.is_empty():
		return desc_unpurified
	return super.get_active_description()
