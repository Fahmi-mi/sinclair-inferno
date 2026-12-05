extends Node

# battle
signal on_battle_started
signal on_turn_started(is_player_turn: bool)
signal on_action_requested(action_id: String)
signal on_card_requested(card_data: CardData)
signal on_player_action_finished(action_type: String, card_data: CardData)
signal on_end_turn_requested
signal on_entity_hp_changed(entity: Node, current_hp: int, max_hp: int)
signal on_entity_state_changed(entity: Node, state_name: String)
signal on_entity_died(entity: Node)
signal on_battle_ended(player_won: bool)
signal on_entity_shield_changed(entity: Node, current_shield: int)
signal on_entity_statuses_changed(entity: Node, statuses: Dictionary)
signal on_entity_cooldowns_changed(entity: Node, cooldowns: Dictionary)
signal on_enemy_skill_used(enemy: Node, skill_id: String)
signal on_enemy_passive_triggered(enemy: Node, passive_id: String)
signal on_enemy_card_triggered(enemy: Node, card_id: String)
signal on_card_enhance()
signal on_cursor_quit_popup(popup: Node)
signal on_game_ended()

# for animations
signal on_game_entered
