extends Control

const SFX_POOL_SIZE: int = 10

@export_group("UI & General SFX")
@export var turn_change_sfx: AudioStream = preload("res://assets/audio/turn-changes.wav")
@export var turn_change_volume_db: float = -10.0
@export var card_hover_sfx: AudioStream
@export var stage_change_sfx: AudioStream

@export_group("Card Skill SFX")
@export var card_sfx: Dictionary[String, AudioStream] = {
	"attack": null,
	"attack_wrath": null,
	"attack_sloth": null,
	"attack_pride": null,
	"attack_greed": null,
	"shield": null,
	"shield_wrath": null,
	"shield_sloth": null,
	"shield_pride": null,
	"shield_greed": null,
	"empower": null,
	"empower_wrath": null,
	"empower_sloth": null,
	"empower_pride": null,
	"empower_greed": null,
	"empower_greed_repeat": null,
	"enhanced": null,
	"enhanced_wrath": null,
	"enhanced_sloth": null,
	"enhanced_pride": null,
	"enhanced_greed": null,
	"wrath_unpurified": null,
	"wrath_purified": null,
	"sloth_unpurified": null,
	"sloth_purified": null,
	"pride_unpurified": null,
	"pride_purified": null,
	"greed_unpurified": null,
	"greed_purified": null,
}
@export var default_card_sfx: AudioStream

@export_group("Enemy SFX")
@export var enemy_sfx: Dictionary[String, AudioStream] = {
	"wrath_basic": null,
	"wrath_skills": null,
	"wrath_take_damage": null,
	"sloth_basic": null,
	"sloth_skills": null,
	"sloth_passive": null,
	"sloth_take_damage": null,
	"pride_basic": null,
	"pride_skills": null,
	"pride_passive": null,
	"pride_take_damage": null,
	"greed_basic": null,
	"greed_basic_repeat": null,
	"greed_skills": null,
	"greed_take_damage": null,
}
@export var default_enemy_sfx: AudioStream

@export_group("Player Take Damage SFX")
@export var player_take_damage_by_phase: Array[AudioStream] = [
	preload("res://assets/audio/inclair/tdamage-p1-1.wav"),
	preload("res://assets/audio/inclair/tdamage-p2-1.wav"),
	preload("res://assets/audio/inclair/tdamage-p3-1.wav"),
]
@export var player_shield_block_sfx: AudioStream

@export_group("Status Trigger SFX")
@export var status_sfx: Dictionary[String, AudioStream] = {
	"poison": null,
	"regen": null,
	"deflect": null,
	"suckling_deflect": null,
	"absorbed_shield": null,
	"pridefull": null,
}

@export_group("BGM")
@export var bgm_main_menu: AudioStream
@export var bgm_gameplay: AudioStream
@export var bgm_win: AudioStream
@export var bgm_lose: AudioStream
@export var bgm_volume_db: float = -6.0
@export var choose_card_bgm_volume_db: float = -10.0

var _sfx_pool: Array[AudioStreamPlayer] = []
var _pool_cursor: int = 0
var _bgm_player: AudioStreamPlayer
var _bgm_should_loop: bool = false

func _ready() -> void:
	for _i in range(SFX_POOL_SIZE):
		var player := AudioStreamPlayer.new()
		add_child(player)
		_sfx_pool.append(player)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)

func random_pitch() -> float:
	return randf_range(0.9, 1.1)

func play_sfx(stream: AudioStream, volume_db: float = 0.0, use_random_pitch: bool = true) -> void:
	if stream == null or _sfx_pool.is_empty():
		return
	var player := _acquire_sfx_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = random_pitch() if use_random_pitch else 1.0
	player.play()

func _acquire_sfx_player() -> AudioStreamPlayer:
	for player in _sfx_pool:
		if not player.playing:
			return player
	var fallback := _sfx_pool[_pool_cursor]
	_pool_cursor = (_pool_cursor + 1) % _sfx_pool.size()
	return fallback

func _pick_stream(map: Dictionary, keys: Array, fallback: AudioStream = null) -> AudioStream:
	for key in keys:
		var candidate = map.get(key, null)
		if candidate is AudioStream:
			return candidate
	return fallback

func play_turn_changes() -> void:
	play_sfx(turn_change_sfx, turn_change_volume_db, false)

func hover_card() -> void:
	play_sfx(card_hover_sfx)

func play_card_sfx(
	card_id: String,
	is_skill_card: bool,
	is_purified: bool,
	enhance_state: GameManagement.StateCard = GameManagement.StateCard.NORMAL,
	use_default_fallback: bool = true
) -> void:
	var fallback := default_card_sfx if use_default_fallback else null
	if is_skill_card and not is_purified:
		play_sfx(_pick_stream(card_sfx, ["%s_unpurified" % card_id, card_id], fallback))
		return

	var base_keys: Array[String] = [card_id]
	if is_skill_card:
		base_keys.push_front("%s_purified" % card_id)
	play_sfx(_pick_stream(card_sfx, base_keys, fallback))

	var state_name := _state_card_name(enhance_state)
	if use_default_fallback and not state_name.is_empty():
		var enhance_keys: Array[String] = [
			"%s_%s" % [card_id, state_name],
			"enhanced_%s" % state_name,
			"enhanced",
		]
		play_sfx(_pick_stream(card_sfx, enhance_keys))

func play_enemy_skill(enemy_id: String, action: String, is_repeat: bool = false) -> void:
	var keys: Array[String] = []
	if is_repeat:
		keys.append("%s_%s_repeat" % [enemy_id, action])
	keys.append("%s_%s" % [enemy_id, action])
	keys.append(action)
	play_sfx(_pick_stream(enemy_sfx, keys, default_enemy_sfx))

func enemy_take_damage(enemy_id: String) -> void:
	var keys: Array[String] = []
	if not enemy_id.is_empty():
		keys.append("%s_take_damage" % enemy_id)
	keys.append("take_damage")
	play_sfx(_pick_stream(enemy_sfx, keys))

func player_take_damage(phase: int = 1, blocked_by_shield: bool = false) -> void:
	if blocked_by_shield:
		play_sfx(player_shield_block_sfx)
		return
	if player_take_damage_by_phase.is_empty():
		return
	var idx := clampi(phase - 1, 0, player_take_damage_by_phase.size() - 1)
	play_sfx(player_take_damage_by_phase[idx])

func play_status_sfx(status_id: String) -> void:
	play_sfx(_pick_stream(status_sfx, [status_id]))

func play_stage_change() -> void:
	play_sfx(stage_change_sfx, 0.0, false)

func play_main_menu_bgm() -> void:
	_play_bgm(bgm_main_menu, true, bgm_volume_db)

func stop_main_menu_bgm() -> void:
	if _bgm_player != null and _bgm_player.stream == bgm_main_menu:
		stop_bgm()

func play_gameplay_bgm(choose_card: bool = false) -> void:
	var target_vol := choose_card_bgm_volume_db if choose_card else bgm_volume_db
	_play_bgm(bgm_gameplay, true, target_vol)

func play_win_bgm() -> void:
	_play_bgm(bgm_win, true, bgm_volume_db)

func play_lose_bgm() -> void:
	_play_bgm(bgm_lose, true, bgm_volume_db)

func stop_bgm() -> void:
	_bgm_should_loop = false
	if _bgm_player != null:
		_bgm_player.stop()
		_bgm_player.stream = null

func _play_bgm(stream: AudioStream, loop: bool, volume_db: float) -> void:
	if _bgm_player == null:
		return
	if stream == null:
		stop_bgm()
		return
	_bgm_should_loop = loop
	_bgm_player.volume_db = volume_db
	if _bgm_player.stream == stream and _bgm_player.playing:
		return
	_bgm_player.stream = stream
	_bgm_player.play()

func _on_bgm_finished() -> void:
	if _bgm_should_loop and _bgm_player != null and _bgm_player.stream != null:
		_bgm_player.play()

func _state_card_name(state: GameManagement.StateCard) -> String:
	match state:
		GameManagement.StateCard.WRATH:
			return "wrath"
		GameManagement.StateCard.SLOTH:
			return "sloth"
		GameManagement.StateCard.PRIDE:
			return "pride"
		GameManagement.StateCard.GREED:
			return "greed"
		_:
			return ""
