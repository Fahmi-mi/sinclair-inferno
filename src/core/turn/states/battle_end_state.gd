extends TurnState

func enter() -> void:
	EventBus.on_battle_ended.emit(turn_manager.player.is_alive())
