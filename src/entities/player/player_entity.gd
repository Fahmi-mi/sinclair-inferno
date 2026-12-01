class_name PlayerEntity
extends BaseEntity

@export var attack: int = 5
@export var defense: int = 5
@export var heal: int = 5

func _ready() -> void:
	if not is_in_group("player"):
		add_to_group("player")
	super._ready()
	
func setup() -> void:
	clear_shield()
	clear_statuses()
	current_hp = GameManagement.get_player_starting_hp(max_hp)
	super.setup()
	
func defend() -> void:
	if not is_alive():
		#action_animation_finished.emit.call_deferred()
		return
	add_shield(defense, 1)
	print("Shield nambah ", defense)
	#play_action_state(EntityStateMachine.State.DEFEND)
	
func reset_turn_modifiers() -> void:
	super.reset_turn_modifiers()
