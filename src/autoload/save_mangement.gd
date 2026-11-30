extends Node

const path_to_save = "user://SaveFile.json"

var content_to_save: Dictionary = {
	"current_enemy": null,
	"last_hp": null
}

func _ready() -> void:
	_load()

func _save():
	var file = FileAccess.open_encrypted_with_pass(path_to_save, FileAccess.WRITE, 'TURNBASE#1')
	if file == null:
		return
	file.store_var(content_to_save.duplicate())
	file.close()
	
func _load():
	if FileAccess.file_exists(path_to_save):
		var file = FileAccess.open_encrypted_with_pass(path_to_save, FileAccess.READ, 'TURNBASE#1')
		if file == null:
			return
		var data = file.get_var()
		file.close()
		
		if data is Dictionary:
			content_to_save["current_enemy"] = data.get("current_enemy", null)
			content_to_save["last_hp"] = data.get("last_hp", null)

func get_current_enemy():
	return content_to_save.get("current_enemy", null)

func set_current_enemy(id: String):
	content_to_save["current_enemy"] = null if id.is_empty() else id
	_save()
