class_name EnemyStatsPopup
extends Control

@onready var counter_panel: PanelContainer = $HBoxContainer/CounterCardVbox/CounterCard/CounterPanel
@onready var passive_name: Label = %PassiveComponent/Name
@onready var passive_description: RichTextLabel = %PassiveComponent/Description
@onready var attack_name: Label = %AttackComponent/Name
@onready var attack_description: RichTextLabel = %AttackComponent/Description
@onready var skill_name: Label = %SkillComponent/Name
@onready var skill_description: RichTextLabel = %SkillComponent/Description
@onready var enemy_name: Label = %EnemyName
@onready var enemy_description: RichTextLabel = %EnemyDescription
@onready var counter_card: TextureRect = $HBoxContainer/CounterCardVbox/CounterCard
@onready var counter_icon: TextureRect = %CounterIcon
@onready var counter_description: RichTextLabel = $HBoxContainer/CounterCardVbox/CounterCard/CounterPanel/MarginContainer/CounterDescription


@onready var skill_and_stat_panel: PanelContainer = $HBoxContainer/SkillAndStatPanel
@onready var fade_out_timer: Timer = $FadeOutTimer


var _self_tween: Tween
var _counter_tween: Tween

var _is_open: bool = false
var hover_panel: bool = false
var hover_enemy: bool = false
var hover_card: bool = false

var modulate_speed: float = 0.3

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	skill_and_stat_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	
	counter_panel.modulate.a = 0.0
	self.modulate.a = 0.0

func set_enemy_hovered(hovered: bool) -> void:
	hover_enemy = hovered
	_refresh_hover()

func force_hide() -> void:
	fade_out_timer.stop()
	hover_card = false
	hover_enemy = false
	hover_panel = false
	if not _is_open:
		return
	_is_open = false
	skill_and_stat_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tween_self(0.0)
	_tween_counter(0.0)

func _is_mouse_over_popup() -> bool:
	if not _is_open:
		return false
	var mouse_pos := get_global_mouse_position()
	return (
		skill_and_stat_panel.get_global_rect().has_point(mouse_pos)
		or counter_card.get_global_rect().has_point(mouse_pos)
	)

func _refresh_hover() -> void:
	if hover_enemy or hover_panel or hover_card or _is_mouse_over_popup():
		fade_out_timer.stop()
		if not _is_open:
			_is_open = true
			skill_and_stat_panel.mouse_filter = Control.MOUSE_FILTER_STOP
			counter_card.mouse_filter = Control.MOUSE_FILTER_STOP
			_tween_self(1.0)
	elif _is_open:
		fade_out_timer.start()

func _tween_self(target_alpha: float) -> void:
	if _self_tween:
		_self_tween.kill()
	_self_tween = create_tween()
	_self_tween.tween_property(self, "modulate:a", target_alpha, modulate_speed)

func _tween_counter(target_alpha: float) -> void:
	if _counter_tween:
		_counter_tween.kill()
	_counter_tween = create_tween()
	_counter_tween.tween_property(counter_panel, "modulate:a", target_alpha, modulate_speed)

func _on_counter_card_mouse_entered() -> void:
	hover_card = true
	_refresh_hover()
	_tween_counter(1.0)

func _on_counter_card_mouse_exited() -> void:
	hover_card = false
	_refresh_hover()
	_tween_counter(0.0)

func _on_skill_and_stat_panel_mouse_entered() -> void:
	hover_panel = true
	_refresh_hover()

func _on_skill_and_stat_panel_mouse_exited() -> void:
	hover_panel = false
	_refresh_hover()

func _on_fade_out_timer_timeout() -> void:
	if hover_enemy or hover_panel or hover_card or _is_mouse_over_popup():
		return
	_is_open = false
	skill_and_stat_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	counter_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hover_card = false
	hover_enemy = false
	hover_panel = false
	_tween_self(0.0)
	_tween_counter(0.0)
