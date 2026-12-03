class_name PlayerEntity
extends BaseEntity

func _ready() -> void:
	if not is_in_group("player"):
		add_to_group("player")
	super._ready()

func setup() -> void:
	clear_shield()
	clear_statuses()
	current_hp = GameManagement.get_player_starting_hp(max_hp)
	super.setup()

func reset_turn_modifiers() -> void:
	super.reset_turn_modifiers()
