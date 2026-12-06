class_name CardManager
extends HBoxContainer

@export var card_ui_scene: PackedScene = preload("res://src/cards/card_ui.tscn")
@export var cards: Array[CardData] = []

var _spawned_cards: Array[BattleCard] = []
var _cards_enabled: bool = true
var _player_cooldowns: Dictionary = {}
var _preview_source_card: BattleCard = null

func _ready() -> void:
	if not EventBus.on_entity_cooldowns_changed.is_connected(_on_entity_cooldowns_changed):
		EventBus.on_entity_cooldowns_changed.connect(_on_entity_cooldowns_changed)
	if not EventBus.on_card_enhance.is_connected(_refresh_cards_state):
		EventBus.on_card_enhance.connect(_refresh_cards_state)
	populate_cards(cards)

func populate_cards(card_list: Array[CardData]) -> void:
	clear_cards()
	for data in card_list:
		if data != null:
			add_card(data)

func add_card(data: CardData) -> BattleCard:
	if card_ui_scene == null or data == null:
		return null
		
	var card_instance := card_ui_scene.instantiate() as BattleCard
	if card_instance == null:
		push_warning("CardManager: card_ui_scene root must use BattleCard script")
		return null
		
	add_child(card_instance)
	card_instance.setup(data)
	card_instance.disabled = _is_card_disabled(data)
	card_instance.set_cooldown_remaining(_get_card_cooldown(data))
	card_instance.hover_changed.connect(_on_card_hover_changed)
	_spawned_cards.append(card_instance)
	return card_instance

func clear_cards() -> void:
	_preview_source_card = null
	for card in _spawned_cards:
		if is_instance_valid(card):
			card.queue_free()
	_spawned_cards.clear()

func _on_card_hover_changed(source_card: BattleCard, hovered: bool) -> void:
	if hovered:
		if source_card == null or not (source_card.card_data is SkillCardData) or not source_card.card_data.is_in_enhance_mode():
			return
		var skill_data := source_card.card_data as SkillCardData
		_preview_source_card = source_card
		_apply_enhance_preview(true, skill_data.enhance_state)
	elif source_card == _preview_source_card:
		_preview_source_card = null
		_apply_enhance_preview(false)

func _apply_enhance_preview(active: bool, state: GameManagement.StateCard = GameManagement.StateCard.NORMAL) -> void:
	for card in _spawned_cards:
		if not is_instance_valid(card) or card.card_data == null:
			continue
		if active and card.card_data.is_in_enhance_mode():
			continue
		card.set_enhance_preview(active, state)

func set_cards_enabled(enabled: bool) -> void:
	_cards_enabled = enabled
	_refresh_cards_state()

func _on_entity_cooldowns_changed(entity: Node, cooldowns: Dictionary) -> void:
	if entity == null or not entity.is_in_group("player"):
		return
	_player_cooldowns = cooldowns.duplicate(true)
	_refresh_cards_state()

func _refresh_cards_state() -> void:
	for card in _spawned_cards:
		if is_instance_valid(card):
			card.disabled = _is_card_disabled(card.card_data)
			card.set_cooldown_remaining(_get_card_cooldown(card.card_data))

func _get_card_cooldown(data: CardData) -> int:
	if data == null or data.id.is_empty():
		return 0
	return maxi(0, int(_player_cooldowns.get(data.id, 0)))

func _is_card_disabled(data: CardData) -> bool:
	if not _cards_enabled:
		return true
	if data == null or data.id.is_empty():
		return false
	if data.is_in_enhance_mode() and GameManagement.state_card != GameManagement.StateCard.NORMAL:
		return true
	return _get_card_cooldown(data) > 0
