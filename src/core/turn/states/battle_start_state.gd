extends TurnState

func enter() -> void:
	turn_manager.player.setup()
	for enemy in turn_manager.enemies:
		if enemy != null:
			enemy.setup()
			enemy.on_battle_start()
			
	EventBus.on_battle_started.emit()
	turn_manager.begin_player_phase()
	transitioned.emit("player_turn")
