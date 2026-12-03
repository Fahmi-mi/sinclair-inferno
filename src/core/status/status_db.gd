class_name StatusDB
extends RefCounted

const ID_POISON := "poison"
const ID_REGEN := "regen"
const ID_PIERCE_DAMAGE := "pierce_damage"
const ID_DAMAGE_REDUCTION := "damage_reduction"
const ID_BUFF_DAMAGE := "buff_damage"
const ID_PRIDEFULL := "pridefull"
const ID_DEFLECT := "deflect"
const ID_ABSORBED_SHIELD := "absorbed_shield"
const ID_SUCKLING_DEFLECT := "suckling_deflect"
const ID_FEAR := "fear"
const ID_THORN_ENHANCE := "thorn_enhance"

const DEFINITIONS: Dictionary = {
	ID_POISON: {
		"name": "Poison",
		"type": "debuff",
		"stackable": true,
		"periodic": true,
		"tick_phase": "start",
		"default_value": 15,
		"default_duration": 2,
		"icon_path": "",
		"description": "Menerima {total} damage tiap awal turn ({duration} turn)."
	},
	ID_REGEN: {
		"name": "Regen",
		"type": "buff",
		"stackable": true,
		"periodic": true,
		"tick_phase": "start",
		"default_value": 4,
		"default_duration": 2,
		"icon_path": "",
		"description": "Memulihkan {total} HP tiap awal turn ({duration} turn)."
	},
	ID_PIERCE_DAMAGE: {
		"name": "Pierce Damage",
		"type": "buff",
		"stackable": false,
		"periodic": false,
		"tick_phase": "start",
		"default_value": 1,
		"default_duration": 2,
		"icon_path": "",
		"description": "Damage serangan menembus Shield ({duration} turn)."
	},
	ID_DAMAGE_REDUCTION: {
		"name": "Damage Reduction",
		"type": "buff",
		"stackable": false,
		"periodic": false,
		"tick_phase": "start",
		"default_value": 50,
		"default_duration": 2,
		"icon_path": "",
		"description": "Mengurangi damage diterima sebesar {value}% ({duration} turn)."
	},
	ID_BUFF_DAMAGE: {
		"name": "Buff Damage",
		"type": "buff",
		"stackable": false,
		"periodic": false,
		"tick_phase": "start",
		"default_value": 100,
		"default_duration": 2,
		"icon_path": "",
		"description": "Meningkatkan damage serangan sebesar {value}% ({duration} turn)."
	},
	ID_PRIDEFULL: {
		"name": "Pridefull",
		"type": "buff",
		"stackable": false,
		"periodic": false,
		"tick_phase": "start",
		"default_value": 1,
		"default_duration": 4,
		"icon_path": "",
		"description": "Setiap menyerang musuh, apply {value} stack Poison ({duration} turn)."
	},
	ID_DEFLECT: {
		"name": "Deflect",
		"type": "buff",
		"stackable": true,
		"periodic": false,
		"tick_phase": "none",
		"default_value": 5,
		"default_duration": -1,
		"icon_path": "",
		"description": "Memantulkan {total} damage ke penyerang ({stacks} stack tersisa)."
	},
	ID_ABSORBED_SHIELD: {
		"name": "Absorbed Shield",
		"type": "buff",
		"stackable": false,
		"periodic": false,
		"tick_phase": "start",
		"default_value": 80,
		"default_duration": 2,
		"icon_path": "",
		"description": "Mendapat Shield sebesar {value}% damage serangan yang masuk ({duration} turn)."
	},
	ID_SUCKLING_DEFLECT: {
		"name": "Suckling Deflect",
		"type": "buff",
		"stackable": true,
		"periodic": false,
		"tick_phase": "start",
		"default_value": 50,
		"default_duration": -1,
		"icon_path": "",
		"description": "Lifesteal {lifesteal}% dari damage yang dihasilkan Deflect."
	},
	ID_FEAR: {
		"name": "Fear",
		"type": "debuff",
		"stackable": false,
		"periodic": false,
		"tick_phase": "end",
		"default_value": 30,
		"default_duration": 1,
		"icon_path": "",
		"description": "Mengurangi healing dan Shield yang diterima sebesar {value}% ({duration} turn)."
	},
	ID_THORN_ENHANCE: {
		"name": "Thorn Enhance",
		"type": "buff",
		"stackable": false,
		"periodic": false,
		"tick_phase": "start",
		"default_value": 20,
		"default_duration": 1,
		"icon_path": "",
		"description": "Meningkatkan damage Thorn sebesar {value}% ({duration} turn)."
	}
}

static func get_definition(status_id: String) -> Dictionary:
	return DEFINITIONS.get(status_id, {})
	
static func has_definition(status_id: String) -> bool:
	return DEFINITIONS.has(status_id)
	
static func get_display_name(status_id: String) -> String:
	var def := get_definition(status_id)
	return str(def.get("name", status_id.capitalize()))
	
static func get_default_type(status_id: String) -> String:
	var def := get_definition(status_id)
	return str(def.get("type", "buff"))
	
static func get_default_value(status_id: String) -> int:
	var def := get_definition(status_id)
	return int(def.get("default_value", 0))
	
static func get_default_duration(status_id: String) -> int:
	var def := get_definition(status_id)
	return int(def.get("default_duration", -1))
	
static func is_stackable(status_id: String) -> bool:
	var def := get_definition(status_id)
	return bool(def.get("stackable", true))
	
static func is_periodic(status_id: String) -> bool:
	var def := get_definition(status_id)
	return bool(def.get("periodic", false))
	
static func get_tick_phase(status_id: String) -> String:
	var def := get_definition(status_id)
	return str(def.get("tick_phase", "start"))
	
static func get_icon(status_id: String) -> Texture2D:
	var def := get_definition(status_id)
	var icon_path := str(def.get("icon_path", ""))
	if icon_path.is_empty() or not ResourceLoader.exists(icon_path):
		return null
	return load(icon_path) as Texture2D
	
static func format_description(status_id: String, entry: Dictionary) -> String:
	var def := get_definition(status_id)
	var template := str(def.get("description", status_id))
	var stacks := int(entry.get("stacks", 1))
	var value := int(entry.get("value_per_stack", get_default_value(status_id)))
	var duration := int(entry.get("duration", -1))
	var total := stacks * value
	var lifesteal := mini(100, total)
	return template.format({
		"stacks": str(stacks),
		"value": str(value),
		"total": str(total),
		"lifesteal": str(lifesteal),
		"duration": "Permanen" if duration < 0 else str(duration)
	})
