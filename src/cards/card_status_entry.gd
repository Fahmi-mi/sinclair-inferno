class_name CardStatusEntry
extends Resource

@export_enum(
	"poison",
	"regen",
	"pierce_damage",
	"damage_reduction",
	"buff_damage",
	"pridefull",
	"deflect",
	"absorbed_shield",
	"suckling_deflect",
	"fear"
) var status_id: String = "poison"
@export var stacks: int = 1
@export var value_override: int = -1
@export var duration_override: int = -2
