class_name BaseEntity
extends Area2D

signal action_animation_finished

var entity_data: EntityData
@export var max_hp: int = 20
@onready var state_machine: EntityStateMachine = get_node_or_null("EntityStateMachine")
@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var enemy_stat_pop_up: EnemyStatsPopup = $EnemyStatPopUp

var _signals_bound: bool = false
var current_hp: int
var shield: int = 0
var shield_duration: int = 0
var active_statuses: Dictionary = {}
var is_active_popup: bool = false

func _ready() -> void:
	if entity_data != null:
		max_hp = entity_data.max_hp
		popup_setup()
	current_hp = max_hp
	EventBus.on_cursor_quit_popup.connect(_on_mouse_exited)
	_bind_internal_signals()
	_update_collision_size()

func _update_collision_size() -> void:
	if animated_sprite.sprite_frames == null:
		return
	
	var anim := animated_sprite.animation
	if not animated_sprite.sprite_frames.has_animation(anim):
		return
	
	var tex := animated_sprite.sprite_frames.get_frame_texture(anim, animated_sprite.frame)
	if tex == null:
		return
	
	var rect := collision_shape.shape as RectangleShape2D
	rect.size = tex.get_size() * animated_sprite.scale.abs()
	collision_shape.position = animated_sprite.position
	
	
func setup() -> void:
	_bind_internal_signals()
	if state_machine != null:
		state_machine.bind_sprite(animated_sprite)
		state_machine.reset_to_idle()
	EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)
	EventBus.on_entity_shield_changed.emit(self, shield)
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func add_shield(amount: int, duration: int = 1) -> void:
	if amount <= 0:
		return
	shield += amount
	if duration < 0 or shield_duration < 0:
		shield_duration = -1
	else:
		shield_duration = maxi(shield_duration, duration)
	EventBus.on_entity_shield_changed.emit(self, shield)
	
func clear_shield() -> void:
	if shield == 0 and shield_duration == 0:
		return
	shield = 0
	shield_duration = 0
	EventBus.on_entity_shield_changed.emit(self, shield)
	
func modify_health(amount: int) -> int:
	if not is_alive() and amount < 0:
		action_animation_finished.emit.call_deferred()
		return 0
		
	if amount < 0 and shield > 0:
		var incoming_damage := -amount
		var absorbed := mini(shield, incoming_damage)
		shield -= absorbed
		EventBus.on_entity_shield_changed.emit(self, shield)
		var remaining_damage := incoming_damage - absorbed
		if remaining_damage == 0:
			play_action_state(EntityStateMachine.State.DEFEND)
			return 0
		amount = -remaining_damage
		
	var prev_hp := current_hp
	current_hp = clampi(current_hp + amount, 0, max_hp)
	EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)
	
	if amount < 0 and not is_alive():
		play_action_state(EntityStateMachine.State.DEAD)
		on_death()
	elif amount < 0:
		play_action_state(EntityStateMachine.State.HIT)
		
	return maxi(0, prev_hp - current_hp)
	
func on_death() -> void:
	EventBus.on_entity_died.emit(self)
	
func play_action_state(state: EntityStateMachine.State) -> void:
	if state_machine != null:
		state_machine.play_state(state)
	else:
		action_animation_finished.emit.call_deferred()
		
func reset_turn_modifiers() -> void:
	if shield > 0 and shield_duration > 0:
		shield_duration -= 1
		if shield_duration <= 0:
			clear_shield()
			
func apply_status(status_id: String, status_type: String, stacks: int, value_per_stack: int, duration: int) -> void:
	if not is_alive() or stacks <= 0:
		return
		
	if active_statuses.has(status_id):
		var entry: Dictionary = active_statuses[status_id]
		entry["stacks"] = int(entry["stacks"]) + stacks
		entry["value_per_stack"] = value_per_stack
		entry["duration"] = duration
	else:
		active_statuses[status_id] = {
			"type": status_type,
			"stacks": stacks,
			"value_per_stack": value_per_stack,
			"duration": duration
		}
		
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func clear_statuses() -> void:
	if active_statuses.is_empty():
		return
	active_statuses.clear()
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func has_status(status_id: String) -> bool:
	return active_statuses.has(status_id) and int(active_statuses[status_id].get("stacks", 0)) > 0
	
func get_status_stacks(status_id: String) -> int:
	if not active_statuses.has(status_id):
		return 0
	return int(active_statuses[status_id].get("stacks", 0))
	
func trigger_status(status_id: String) -> void:
	if not is_alive() or not active_statuses.has(status_id):
		return
		
	var entry: Dictionary = active_statuses[status_id]
	var total_value := int(entry["stacks"]) * int(entry["value_per_stack"])
	match status_id:
		"dot":
			modify_health(-total_value)
		"regen":
			modify_health(total_value)
			
func trigger_all_periodic_statuses() -> void:
	for status_id in ["dot", "regen"]:
		if active_statuses.has(status_id) and is_alive():
			trigger_status(status_id)
			
func process_turn_statuses() -> void:
	trigger_all_periodic_statuses()
	if not is_alive():
		return
		
	var changed := false
	for status_id in active_statuses.keys():
		var entry: Dictionary = active_statuses[status_id]
		var duration := int(entry.get("duration", -1))
		if duration > 0:
			duration -= 1
			if duration <= 0:
				active_statuses.erase(status_id)
			else:
				entry["duration"] = duration
			changed = true
			
	if changed:
		EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
		
func on_hit_received(_attacker: BaseEntity, _raw_damage: int) -> void:
	#SoundManager.player_take_damage()
	pass

	
func is_alive() -> bool:
	return current_hp > 0
	
func _bind_internal_signals() -> void:
	if _signals_bound or state_machine == null:
		return
		
	_signals_bound = true
	
	state_machine.state_changed.connect(
		func(state_name: String) -> void:
			EventBus.on_entity_state_changed.emit(self, state_name)
	)
	state_machine.action_animation_finished.connect(
		func() -> void:
			action_animation_finished.emit()
	)


func _on_mouse_entered() -> void:
	if state_machine.current_state == state_machine.State.IDLE and not is_active_popup and self.is_in_group("enemy"):
		enemy_stat_pop_up.activate_panel(true)


func popup_setup() -> void:
	enemy_stat_pop_up.enemy_name.text = entity_data.entity_name
	enemy_stat_pop_up.enemy_description.text = entity_data.description
	enemy_stat_pop_up.attack_name.text = entity_data.attack_name
	enemy_stat_pop_up.attack_description.text = entity_data.attack_description
	enemy_stat_pop_up.skill_name.text = entity_data.skill_name
	enemy_stat_pop_up.skill_description.text = entity_data.skill_description
	enemy_stat_pop_up.passive_name.text = entity_data.passive_name
	enemy_stat_pop_up.passive_description.text = entity_data.passive_description

func _on_mouse_exited() -> void:
	if not enemy_stat_pop_up.is_on_panel:
		enemy_stat_pop_up.activate_panel(false)
