extends HBoxContainer

@export var card_ui_scene: PackedScene = preload("res://src/cards/card_ui.tscn")
@export var skill_card: Array[SkillCardData]
@export_file("*.tscn") var path_to_main_game: String = "res://src/world/battle_test.tscn"

var _spawned_cards: Array[BattleCard]
var _spawned_data: Array [SkillCardData]
var unpurified_card: Array[SkillCardData]
var _card_selected: bool = false

func _ready() -> void:
	SoundManager.play_gameplay_bgm(true)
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
	
	card_instance.hover_offset_y = 0.0
	card_instance.custom_hover_callback = _animate_card
	add_child(card_instance)
	card_instance.setup(data)
	card_instance.card_popup.set_popup_below()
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
	SceneTransition.change_scene(path_to_main_game)
	
const FLIP_HALF_DURATION: float = 0.1
const FLIP_MIN_SCALE_X: float = 0.001

func _animate_card(card: BattleCard, hovered: bool) -> void:
	var data := card.card_data as SkillCardData
	if data == null:
		return

	var target_scene: PackedScene = data.purrified_scene if hovered else data.get_active_visual_scene()
	if target_scene == null:
		return

	var slot := card.visual_slot
	slot.pivot_offset = slot.size * 0.5

	var old_tween: Tween = card.get_meta("flip_tween", null)
	if old_tween != null and old_tween.is_valid():
		old_tween.kill()

	# If we're already showing the target face (e.g. hover flipped back before midpoint),
	# just smoothly finish opening back to full width instead of collapsing and re-swapping.
	if card._active_visual_scene == target_scene:
		card.card_popup.set_description(data.desc_card)
		var open_duration := FLIP_HALF_DURATION * clampf(1.0 - slot.scale.x, 0.0, 1.0)
		if open_duration > 0.0:
			var open_tween := card.create_tween()
			card.set_meta("flip_tween", open_tween)
			open_tween.tween_property(slot, "scale:x", 1.0, open_duration) \
				.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		else:
			slot.scale.x = 1.0
		return

	var tween := card.create_tween()
	card.set_meta("flip_tween", tween)

	var close_duration := maxf(0.01, FLIP_HALF_DURATION * clampf(slot.scale.x, 0.0, 1.0))
	tween.tween_property(slot, "scale:x", FLIP_MIN_SCALE_X, close_duration) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

	tween.tween_callback(func():
		if not is_instance_valid(card):
			return

		if card._visual_instance != null and is_instance_valid(card._visual_instance):
			card._visual_instance.queue_free()

		var inst := target_scene.instantiate()
		if inst is Control:
			inst.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		BattleCard.set_mouse_filter_ignore_recursive(inst)
		slot.add_child(inst)
		card._visual_instance = inst
		card._active_visual_scene = target_scene

		card.card_popup.set_description(data.desc_card)
	)

	tween.tween_property(slot, "scale:x", 1.0, FLIP_HALF_DURATION) \
		.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
