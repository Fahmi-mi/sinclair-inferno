extends HBoxContainer

@export var card_ui_scene: PackedScene = preload("res://src/cards/card_ui.tscn")
@export var skill_card: Array[SkillCardData]
@export_file("*.tscn") var path_to_main_game: String = "res://src/world/battle_test.tscn"

var _spawned_cards: Array[BattleCard]
var _spawned_data: Array [SkillCardData]
var unpurified_card: Array[SkillCardData]
var _card_selected: bool = false

func _ready() -> void:
	for i in skill_card:
		if not SaveMangement.is_purified(i.id):
			unpurified_card.append(i)
	unpurified_card.shuffle()
	populate_cards(unpurified_card)
	EventBus.on_card_requested.connect(_on_click_card)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func populate_cards(card_list: Array[SkillCardData]) -> void:
	clear_cards()
	for data in card_list:
		if data != null and _spawned_cards.size() < 2:
			add_card(data)

func clear_cards() -> void:
	for card in _spawned_cards:
		if is_instance_valid(card):
			card.queue_free()
	_spawned_cards.clear()
	_spawned_data.clear()

func add_card(data: SkillCardData) -> BattleCard:
	if card_ui_scene == null or data == null:
		return null

	var card_instance := card_ui_scene.instantiate() as BattleCard
	if card_instance == null:
		push_warning("Purified Scene: Forget to attach preload scene")
		return null

	add_child(card_instance)
	card_instance.setup(data)
	_spawned_cards.append(card_instance)
	_spawned_data.append(data)
	return card_instance

func _on_click_card(data: CardData) -> void:
	if _card_selected or data == null or SaveMangement.is_purified(data.id):
		return
	_card_selected = true

	# For animating the choosen card
	var purified_card: BattleCard
	var purified_data: SkillCardData

	for i in _spawned_cards.size():
		if _spawned_data.get(i).id != data.id:
			_spawned_cards.get(i).disabled = true
		else:
			purified_card = _spawned_cards.get(i)
			purified_data = _spawned_data.get(i)
	
	SaveMangement.add_purified(data.id)
	_animate_card()
	SceneTransition.change_scene(path_to_main_game)
	
func _animate_card() -> void:
	pass
