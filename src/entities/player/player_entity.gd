class_name PlayerEntity
extends BaseEntity

func _ready() -> void:
	if not is_in_group("player"):
		add_to_group("player")
		
func setup(stats_data: EntityStats = null, starting_hp: int = -1) -> void:
	var active_stats := stats_data if stats_data != null else default_stats
	var resolved_hp := starting_hp
	if resolved_hp < 0 and active_stats != null:
		resolved_hp = GameManagement.get_player_starting_hp(active_stats.max_hp)
		
	super.setup(active_stats, resolved_hp)
