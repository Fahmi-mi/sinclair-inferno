extends Node

const path_to_save = "user://save_data.json"

var content_to_save: Dictionary = {
	"current_enemy": null,
	"defeated_enemies": [],
	"purified_cards": [],
	"last_hp": null,
	"tutorial_wrath_done": false,
	"tutorial_overlay_done": false
}

var _loaded: bool = false

func _ready() -> void:
	_ensure_loaded()
	
func _ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	_load()
	
func _save() -> void:
	var file := FileAccess.open(path_to_save, FileAccess.WRITE)
	if file == null:
		return
	file.store_string(JSON.stringify({
		"tutorial_wrath_done": bool(content_to_save.get("tutorial_wrath_done", false)),
		"tutorial_overlay_done": bool(content_to_save.get("tutorial_overlay_done", false))
	}))
	file.close()
	
func _load() -> void:
	if not FileAccess.file_exists(path_to_save):
		return
	var file := FileAccess.open(path_to_save, FileAccess.READ)
	if file == null:
		return
	var text := file.get_as_text()
	file.close()
	if text.strip_edges().is_empty():
		return
	var json := JSON.new()
	if json.parse(text) == OK and json.data is Dictionary:
		content_to_save["tutorial_wrath_done"] = bool(json.data.get("tutorial_wrath_done", false))
		content_to_save["tutorial_overlay_done"] = bool(json.data.get("tutorial_overlay_done", false))
			
func get_current_enemy():
	_ensure_loaded()
	return content_to_save.get("current_enemy", null)
	
func set_current_enemy(id: String) -> void:
	_ensure_loaded()
	content_to_save["current_enemy"] = null if id.is_empty() else id
	
func get_defeated_enemies() -> Array[String]:
	_ensure_loaded()
	var result: Array[String] = []
	var raw = content_to_save.get("defeated_enemies", [])
	if raw is Array:
		for id in raw:
			result.append(str(id))
	return result
	
func add_defeated_enemy(id: String) -> void:
	_ensure_loaded()
	if id.is_empty():
		return
	var defeated := get_defeated_enemies()
	if not defeated.has(id):
		defeated.append(id)
		content_to_save["defeated_enemies"] = defeated
		
func get_last_hp() -> int:
	_ensure_loaded()
	var raw = content_to_save.get("last_hp", null)
	if raw == null:
		return -1
	return int(raw)
	
func set_last_hp(hp: int) -> void:
	_ensure_loaded()
	content_to_save["last_hp"] = hp if hp >= 0 else null
	
func is_tutorial_wrath_done() -> bool:
	_ensure_loaded()
	return bool(content_to_save.get("tutorial_wrath_done", false))
	
func set_tutorial_wrath_done(done: bool) -> void:
	_ensure_loaded()
	if bool(content_to_save.get("tutorial_wrath_done", false)) == done and FileAccess.file_exists(path_to_save):
		return
	content_to_save["tutorial_wrath_done"] = done
	_save()

func is_tutorial_overlay_done() -> bool:
	_ensure_loaded()
	return bool(content_to_save.get("tutorial_overlay_done", false))

func set_tutorial_overlay_done(done: bool) -> void:
	_ensure_loaded()
	content_to_save["tutorial_overlay_done"] = done
	_save()
	
func reset_run_data() -> void:
	_ensure_loaded()
	content_to_save["current_enemy"] = null
	content_to_save["defeated_enemies"] = []
	content_to_save["purified_cards"] = []
	content_to_save["last_hp"] = null

func get_purified() -> Array[String]:
	_ensure_loaded()
	var result: Array[String] = []
	var raw = content_to_save.get("purified_cards", [])
	if raw is Array:
		for id in raw:
			result.append(str(id))
	return result

func is_purified(id: String) -> bool:
	if id.is_empty():
		return false
	return get_purified().has(id)

func add_purified(id: String) -> void:
	_ensure_loaded()
	if id.is_empty():
		return
	var purified := get_purified()
	if not purified.has(id):
		purified.append(id)
		content_to_save["purified_cards"] = purified

func get_current_phase() -> int:
	var x: int = get_defeated_enemies().size()
	if x >= 2:
		return 3
	if x >= 1:
		return 2
	return 1
	
