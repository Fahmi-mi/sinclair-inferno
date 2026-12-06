extends Control

@onready var path_to_main_menu = "res://src/ui/menus/main_menu.tscn"
@onready var discord_button: PanelContainer = $DiscordButton
@onready var game_panel: PanelContainer = $GamePanel

const HOVER_DURATION := 0.15
const HOVER_MODULATE := Color(1.15, 1.15, 1.15, 1.0)
const GLOW_SHADOW_SIZE := 18

var _hover_tweens: Dictionary = {}


func _ready() -> void:
	SoundManager.play_win_bgm()
	_setup_discord_hover()
	_setup_game_panel_hover()


func _setup_discord_hover() -> void:
	if discord_button == null:
		return
	var base_style := discord_button.get_theme_stylebox("panel")
	var style: StyleBoxFlat = base_style.duplicate() if base_style is StyleBoxFlat else StyleBoxFlat.new()
	style.content_margin_left = 0.0
	style.content_margin_top = 0.0
	style.content_margin_right = 0.0
	style.content_margin_bottom = 0.0
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.85, 0.9, 1.0, 0.0)
	style.shadow_color = Color(0.45, 0.52, 1.0, 0.0)
	style.shadow_size = 0
	style.shadow_offset = Vector2.ZERO
	discord_button.add_theme_stylebox_override("panel", style)

	var hover_target: Control = discord_button.get_node_or_null("LinkButton")
	if hover_target == null:
		hover_target = discord_button
	hover_target.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var base_bg := style.bg_color
	hover_target.mouse_entered.connect(func() -> void:
		_animate_glow(
			discord_button,
			style,
			true,
			base_bg.lightened(0.08),
			Color(0.85, 0.9, 1.0, 0.9),
			Color(0.45, 0.52, 1.0, 0.85)
		)
	)
	hover_target.mouse_exited.connect(func() -> void:
		_animate_glow(
			discord_button,
			style,
			false,
			base_bg,
			Color(0.85, 0.9, 1.0, 0.0),
			Color(0.45, 0.52, 1.0, 0.0)
		)
	)


func _setup_game_panel_hover() -> void:
	if game_panel == null:
		return
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.95, 0.88, 0.69, 0.0)
	style.content_margin_left = 0.0
	style.content_margin_top = 0.0
	style.content_margin_right = 0.0
	style.content_margin_bottom = 0.0
	style.corner_radius_top_left = 10
	style.corner_radius_top_right = 10
	style.corner_radius_bottom_right = 10
	style.corner_radius_bottom_left = 10
	style.expand_margin_left = 8.0
	style.expand_margin_top = 8.0
	style.expand_margin_right = 8.0
	style.expand_margin_bottom = 8.0
	style.border_width_left = 2
	style.border_width_top = 2
	style.border_width_right = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.95, 0.89, 0.69, 0.0)
	style.shadow_color = Color(0.95, 0.85, 0.55, 0.0)
	style.shadow_size = 0
	style.shadow_offset = Vector2.ZERO
	game_panel.add_theme_stylebox_override("panel", style)

	var hover_target: Control = game_panel.get_node_or_null("LinkButton")
	if hover_target == null:
		hover_target = game_panel
	hover_target.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	hover_target.mouse_entered.connect(func() -> void:
		_animate_glow(
			game_panel,
			style,
			true,
			Color(0.95, 0.88, 0.69, 0.1),
			Color(0.899, 0.888, 0.876, 0.9),
			Color(0.864, 0.853, 0.846, 0.75)
		)
	)
	hover_target.mouse_exited.connect(func() -> void:
		_animate_glow(
			game_panel,
			style,
			false,
			Color(0.95, 0.88, 0.69, 0.0),
			Color(0.95, 0.89, 0.69, 0.0),
			Color(0.95, 0.85, 0.55, 0.0)
		)
	)


func _animate_glow(
	panel: PanelContainer,
	style: StyleBoxFlat,
	hovered: bool,
	target_bg: Color,
	target_border: Color,
	target_shadow: Color
) -> void:
	var existing: Tween = _hover_tweens.get(panel)
	if existing != null and existing.is_valid():
		existing.kill()

	var tween := create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(panel, "modulate", HOVER_MODULATE if hovered else Color.WHITE, HOVER_DURATION)
	tween.tween_property(style, "bg_color", target_bg, HOVER_DURATION)
	#tween.tween_property(style, "border_color", target_border, HOVER_DURATION)
	tween.tween_property(style, "shadow_color", target_shadow, HOVER_DURATION)
	tween.tween_property(style, "shadow_size", GLOW_SHADOW_SIZE if hovered else 0, HOVER_DURATION)
	_hover_tweens[panel] = tween


func _on_exit_button_pressed() -> void:
	SceneTransition.change_scene(path_to_main_menu)
