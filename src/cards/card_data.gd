class_name CardData
extends Resource

@export var id: String = ""
@export var display_name: String = ""
@export var visual_scene: PackedScene
@export var cooldown_turns: int = 0
@export var trigger_enemy_card: bool = false

@export_group("Descriptions")
@export var desc_card: String = ""
@export var desc_evo_sloth: String = ""
@export var desc_evo_greed: String = ""
@export var desc_evo_wrath: String = ""
@export var desc_evo_pride: String = ""

@export_group("Source Effects")
@export var normal_action: EffectData
@export var sloth_enhance: EffectData
@export var wrath_enhance: EffectData
@export var pride_enhance: EffectData
@export var greed_enhance: EffectData

func is_in_enhance_mode() -> bool:
	return false

func get_active_effect() -> EffectData:
	var chosen: EffectData = normal_action
	match GameManagement.state_card:
		GameManagement.StateCard.WRATH:
			chosen = wrath_enhance
		GameManagement.StateCard.SLOTH:
			chosen = sloth_enhance
		GameManagement.StateCard.PRIDE:
			chosen = pride_enhance
		GameManagement.StateCard.GREED:
			chosen = greed_enhance
	return chosen if chosen != null else normal_action

func get_active_visual_scene() -> PackedScene:
	return visual_scene

func get_active_cooldown() -> int:
	return cooldown_turns

func get_active_description() -> String:
	return get_description_for_state(GameManagement.state_card)

func get_description_for_state(state: GameManagement.StateCard) -> String:
	match state:
		GameManagement.StateCard.WRATH:
			return desc_evo_wrath if not desc_evo_wrath.is_empty() else desc_card
		GameManagement.StateCard.SLOTH:
			return desc_evo_sloth if not desc_evo_sloth.is_empty() else desc_card
		GameManagement.StateCard.PRIDE:
			return desc_evo_pride if not desc_evo_pride.is_empty() else desc_card
		GameManagement.StateCard.GREED:
			return desc_evo_greed if not desc_evo_greed.is_empty() else desc_card
		_:
			return desc_card

func has_configured_effects() -> bool:
	var effect := get_active_effect()
	if effect == null:
		return trigger_enemy_card
	return trigger_enemy_card or effect.has_effects()
