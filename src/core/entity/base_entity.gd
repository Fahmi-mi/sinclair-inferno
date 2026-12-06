class_name BaseEntity
extends Area2D

signal action_animation_finished

var entity_data: EntityData
@export var max_hp: int = 20
@onready var state_machine: EntityStateMachine = get_node_or_null("EntityStateMachine")
@onready var animated_sprite: AnimatedSprite2D = get_node_or_null("AnimatedSprite2D")
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var enemy_stat_pop_up: EnemyStatsPopup = %EnemyStatPopUp

var _signals_bound: bool = false
var current_hp: int
var shield: int = 0
var shield_duration: int = 0
var active_statuses: Dictionary = {}
var cooldowns: Dictionary = {}
var next_attack_bonus_damage: int = 0
var is_active_popup: bool = false

func _ready() -> void:
	if entity_data != null:
		max_hp = entity_data.max_hp
		popup_setup()
	current_hp = max_hp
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
	cooldowns.clear()
	next_attack_bonus_damage = 0
	_bind_internal_signals()
	if state_machine != null:
		state_machine.bind_sprite(animated_sprite)
		state_machine.reset_to_idle()
	EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)
	EventBus.on_entity_shield_changed.emit(self, shield)
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	EventBus.on_entity_cooldowns_changed.emit(self, cooldowns.duplicate(true))
	
func add_shield(amount: int, duration: int = 1) -> void:
	if amount <= 0:
		return
	if has_status(StatusDB.ID_FEAR):
		var fear_percent := clampi(get_status_value(StatusDB.ID_FEAR), 0, 100)
		amount = int(round(float(amount) * (1.0 - float(fear_percent) / 100.0)))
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

func modify_health(amount: int, ignore_shield: bool = false, apply_reduction: bool = true) -> int:
	if not is_alive() and amount < 0:
		action_animation_finished.emit.call_deferred()
		return 0
		
	var is_damage := amount < 0
	if amount > 0 and has_status(StatusDB.ID_FEAR):
		var fear_percent := clampi(get_status_value(StatusDB.ID_FEAR), 0, 100)
		amount = int(round(float(amount) * (1.0 - float(fear_percent) / 100.0)))
	elif is_damage and apply_reduction and has_status(StatusDB.ID_DAMAGE_REDUCTION):
		var reduction_percent := clampi(get_status_value(StatusDB.ID_DAMAGE_REDUCTION), 0, 100)
		var reduced := int(round(float(-amount) * (1.0 - float(reduction_percent) / 100.0)))
		amount = -maxi(0, reduced)
		
	if amount < 0 and shield > 0 and not ignore_shield:
		var incoming_damage := -amount
		var absorbed := mini(shield, incoming_damage)
		shield -= absorbed
		EventBus.on_entity_shield_changed.emit(self, shield)
		var remaining_damage := incoming_damage - absorbed
		if remaining_damage == 0:
			if is_in_group("player"):
				SoundManager.player_take_damage(_get_entity_phase(), true)
			play_action_state(EntityStateMachine.State.DEFEND)
			return 0
		amount = -remaining_damage
		
	if is_damage and amount == 0:
		play_action_state(EntityStateMachine.State.DEFEND)
		return 0
		
	var prev_hp := current_hp
	current_hp = clampi(current_hp + amount, 0, max_hp)
	EventBus.on_entity_hp_changed.emit(self, current_hp, max_hp)
	
	if amount < 0 and not is_alive():
		if is_in_group("player"):
			SoundManager.player_take_damage(_get_entity_phase(), false)
		elif is_in_group("enemy"):
			SoundManager.enemy_take_damage(_get_enemy_id())
		play_action_state(EntityStateMachine.State.DEAD)
		on_death()
	elif amount < 0:
		if is_in_group("player"):
			SoundManager.player_take_damage(_get_entity_phase(), false)
		elif is_in_group("enemy"):
			SoundManager.enemy_take_damage(_get_enemy_id())
		play_action_state(EntityStateMachine.State.HIT)
		
	return maxi(0, prev_hp - current_hp)

func _get_entity_phase() -> int:
	return state_machine.phase if state_machine != null else 1

func _get_enemy_id() -> String:
	return entity_data.entity_id if entity_data != null else ""
	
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
			
func apply_status(
	status_id: String,
	status_type: String = "",
	stacks: int = 1,
	value_per_stack: int = -1,
	duration: int = -2
) -> void:
	if not is_alive() or stacks <= 0:
		return
		
	var resolved_type := status_type if not status_type.is_empty() else StatusDB.get_default_type(status_id)
	var resolved_value := value_per_stack if value_per_stack >= 0 else StatusDB.get_default_value(status_id)
	var resolved_duration := duration if duration != -2 else StatusDB.get_default_duration(status_id)
	var is_stackable := StatusDB.is_stackable(status_id)
	
	if active_statuses.has(status_id):
		var entry: Dictionary = active_statuses[status_id]
		if is_stackable:
			entry["stacks"] = int(entry["stacks"]) + stacks
			entry["value_per_stack"] = maxi(int(entry.get("value_per_stack", 0)), resolved_value)
		else:
			entry["stacks"] = 1
			entry["value_per_stack"] = resolved_value
			
		var existing_duration := int(entry.get("duration", -1))
		if existing_duration < 0 or resolved_duration < 0:
			entry["duration"] = -1
		else:
			entry["duration"] = maxi(existing_duration, resolved_duration)
	else:
		active_statuses[status_id] = {
			"type": resolved_type,
			"stacks": stacks if is_stackable else 1,
			"value_per_stack": resolved_value,
			"duration": resolved_duration
		}
		
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func clear_statuses() -> void:
	if active_statuses.is_empty():
		return
	active_statuses.clear()
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))

func remove_status(status_id: String) -> void:
	if not active_statuses.has(status_id):
		return
	active_statuses.erase(status_id)
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func has_status(status_id: String) -> bool:
	return active_statuses.has(status_id) and int(active_statuses[status_id].get("stacks", 0)) > 0
	
func get_status_stacks(status_id: String) -> int:
	if not active_statuses.has(status_id):
		return 0
	return int(active_statuses[status_id].get("stacks", 0))
	
func get_status_value(status_id: String) -> int:
	if not active_statuses.has(status_id):
		return 0
	return int(active_statuses[status_id].get("value_per_stack", 0))
	
func get_status_total_value(status_id: String) -> int:
	return get_status_stacks(status_id) * get_status_value(status_id)
	
func _consume_status_stack(status_id: String, amount: int = 1) -> void:
	if not active_statuses.has(status_id) or amount <= 0:
		return
	var entry: Dictionary = active_statuses[status_id]
	var remaining := int(entry.get("stacks", 0)) - amount
	if remaining <= 0:
		active_statuses.erase(status_id)
	else:
		entry["stacks"] = remaining
	EventBus.on_entity_statuses_changed.emit(self, active_statuses.duplicate(true))
	
func trigger_status(status_id: String) -> void:
	if not is_alive() or not active_statuses.has(status_id):
		return
		
	var total_value := get_status_total_value(status_id)
	match status_id:
		StatusDB.ID_POISON:
			SoundManager.play_status_sfx(status_id)
			modify_health(-total_value, false, false)
		StatusDB.ID_REGEN:
			SoundManager.play_status_sfx(status_id)
			modify_health(total_value)
			
func trigger_all_periodic_statuses() -> void:
	for status_id in active_statuses.keys():
		if StatusDB.is_periodic(status_id) and is_alive():
			trigger_status(status_id)
			
func process_turn_statuses() -> void:
	trigger_all_periodic_statuses()
	if not is_alive():
		return
	_tick_status_durations("start")
	
func process_end_turn_statuses() -> void:
	if not is_alive():
		return
	_tick_status_durations("end")
	
func _tick_status_durations(target_phase: String) -> void:
	var changed := false
	for status_id in active_statuses.keys():
		if StatusDB.get_tick_phase(status_id) != target_phase:
			continue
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
		
func calculate_outgoing_damage(base_damage: int) -> int:
	if base_damage <= 0:
		return 0
	var multiplier := 1.0
	if has_status(StatusDB.ID_BUFF_DAMAGE):
		multiplier += float(maxi(0, get_status_value(StatusDB.ID_BUFF_DAMAGE))) / 100.0
	return int(round(float(base_damage) * multiplier)) + next_attack_bonus_damage

func has_pierce_damage() -> bool:
	return has_status(StatusDB.ID_PIERCE_DAMAGE)

func perform_attack_hit(target: BaseEntity, base_damage: int) -> int:
	if target == null or not target.is_alive():
		return 0
	var outgoing := calculate_outgoing_damage(base_damage)
	next_attack_bonus_damage = 0
	var dealt := target.modify_health(-outgoing, has_pierce_damage())
	await target.action_animation_finished
	on_attack_hit(target, dealt)
	await target.on_hit_received(self, dealt)
	return dealt
	
func on_attack_hit(target: BaseEntity, dealt: int) -> void:
	if not is_alive():
		return
	if has_status(StatusDB.ID_PRIDEFULL) and target != null and target.is_alive():
		var poison_stacks := maxi(1, get_status_value(StatusDB.ID_PRIDEFULL))
		SoundManager.play_status_sfx(StatusDB.ID_PRIDEFULL)
		target.apply_status(StatusDB.ID_POISON, "", poison_stacks)
	if has_status(StatusDB.ID_ABSORBED_SHIELD) and dealt > 0:
		var absorb_percent := maxi(0, get_status_value(StatusDB.ID_ABSORBED_SHIELD))
		var shield_gain := int(round(float(dealt) * float(absorb_percent) / 100.0))
		if shield_gain > 0:
			SoundManager.play_status_sfx(StatusDB.ID_ABSORBED_SHIELD)
			add_shield(shield_gain, 1)
			
func on_hit_received(attacker: BaseEntity, _raw_damage: int) -> void:
	if not is_alive() or attacker == null or not attacker.is_alive():
		return
	if has_status(StatusDB.ID_DEFLECT):
		var deflect_dmg := get_status_total_value(StatusDB.ID_DEFLECT)
		_consume_status_stack(StatusDB.ID_DEFLECT, 1)
		if deflect_dmg > 0:
			SoundManager.play_status_sfx(StatusDB.ID_DEFLECT)
			attacker.modify_health(-deflect_dmg)
			if has_status(StatusDB.ID_SUCKLING_DEFLECT):
				var lifesteal_percent := mini(100, maxi(0, get_status_total_value(StatusDB.ID_SUCKLING_DEFLECT)))
				var heal_amount := int(round(float(deflect_dmg) * float(lifesteal_percent) / 100.0))
				if heal_amount > 0:
					SoundManager.play_status_sfx(StatusDB.ID_SUCKLING_DEFLECT)
					modify_health(heal_amount)
			await attacker.action_animation_finished
			
func set_cooldown(cooldown_id: String, turns: int) -> void:
	if turns > 0:
		cooldowns[cooldown_id] = turns
	else:
		cooldowns.erase(cooldown_id)
	EventBus.on_entity_cooldowns_changed.emit(self, cooldowns.duplicate(true))

func get_cooldown(cooldown_id: String) -> int:
	return int(cooldowns.get(cooldown_id, 0))

func is_on_cooldown(cooldown_id: String) -> bool:
	return get_cooldown(cooldown_id) > 0

func tick_cooldowns() -> void:
	if cooldowns.is_empty():
		return
	for cooldown_id in cooldowns.keys():
		var remaining := int(cooldowns[cooldown_id]) - 1
		if remaining <= 0:
			cooldowns.erase(cooldown_id)
		else:
			cooldowns[cooldown_id] = remaining
	EventBus.on_entity_cooldowns_changed.emit(self, cooldowns.duplicate(true))
			
func is_alive() -> bool:
	return current_hp > 0
	
func _bind_internal_signals() -> void:
	if _signals_bound or state_machine == null:
		return
		
	_signals_bound = true
	
	state_machine.state_changed.connect(
		func(state_name: String) -> void:
			EventBus.on_entity_state_changed.emit(self, state_name)
			if state_name != "idle":
				enemy_stat_pop_up.force_hide()
	)
	state_machine.action_animation_finished.connect(
		func() -> void:
			action_animation_finished.emit()
	)

func _on_mouse_entered() -> void:
	if state_machine.current_state == state_machine.State.IDLE and self.is_in_group("enemy"):
		enemy_stat_pop_up.set_enemy_hovered(true)

func popup_setup() -> void:
	enemy_stat_pop_up.enemy_name.text = entity_data.entity_name
	enemy_stat_pop_up.enemy_description.text = entity_data.description
	enemy_stat_pop_up.attack_name.text = entity_data.attack_name
	enemy_stat_pop_up.attack_description.text = entity_data.attack_description
	enemy_stat_pop_up.skill_name.text = entity_data.skill_name
	enemy_stat_pop_up.skill_description.text = entity_data.skill_description
	enemy_stat_pop_up.passive_name.text = entity_data.passive_name
	enemy_stat_pop_up.passive_description.text = entity_data.passive_description
	enemy_stat_pop_up.counter_icon.texture = entity_data.counter_texture
	enemy_stat_pop_up.counter_description.text = entity_data.counter_description

func _on_mouse_exited() -> void:
	enemy_stat_pop_up.set_enemy_hovered(false)
