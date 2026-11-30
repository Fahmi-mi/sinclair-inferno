class_name Wrath
extends EnemyEntity


func _ready() -> void:
	super._ready()

func basic_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
	print("Wrath basic")
	#play_action_state(EntityStateMachine.State.ATTACK)
	#await action_animation_finished
	target.modify_health(-5)
	#await target.action_animation_finished

func skills_action(target: BaseEntity) -> void:
	if target == null or not target.is_alive():
		return
	print("Wrath Skills")
	#play_action_state(EntityStateMachine.State.ATTACK)
	#await action_animation_finished
	target.modify_health(-10)
	#await target.action_animation_finished
