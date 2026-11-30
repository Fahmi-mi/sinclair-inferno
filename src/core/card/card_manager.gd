class_name CardManager
extends HBoxContainer

@export var card_ui_scene: PackedScene = preload("res://src/cards/card_ui.tscn")
@export var cards: Array[CardData] = []

var _spawned_cards: Array[BattleCard] = []
var _cards_enabled: bool = true

func _ready() -> void:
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
	card_instance.disabled = not _cards_enabled
	_spawned_cards.append(card_instance)
	return card_instance

func clear_cards() -> void:
	for card in _spawned_cards:
		if is_instance_valid(card):
			card.queue_free()
	_spawned_cards.clear()

func set_cards_enabled(enabled: bool) -> void:
	_cards_enabled = enabled
	for card in _spawned_cards:
		if is_instance_valid(card):
			card.disabled = not enabled
