extends Node

signal part_installed(vehicle_id: String, part_id: String)

const PART_PATHS := {
	"suspension_low": "res://resources/tuning/suspension_low.tres",
	"engine_chip": "res://resources/tuning/engine_chip.tres",
	"engine_turbo": "res://resources/tuning/engine_turbo.tres",
	"wheels_sport": "res://resources/tuning/wheels_sport.tres",
	"brakes_sport": "res://resources/tuning/brakes_sport.tres",
	"armor_glass": "res://resources/tuning/armor_glass.tres",
	"body_spoiler": "res://resources/tuning/body_spoiler.tres",
	"special_nitro": "res://resources/tuning/special_nitro.tres"
}

func get_parts_for_slot(slot: String) -> Array:
	var out: Array = []
	for pid in PART_PATHS:
		var part: TuningPart = load(PART_PATHS[pid])
		if part.slot == slot:
			out.append(part)
	return out

func install_part(vehicle_node: Node, part_id: String) -> bool:
	if not PART_PATHS.has(part_id):
		return false
	var part: TuningPart = load(PART_PATHS[part_id])
	if not GameManager.spend_money(part.price):
		return false
	if vehicle_node.has_method("apply_tuning"):
		vehicle_node.apply_tuning(part.id, part.stat_mods)
		part_installed.emit(vehicle_node.name, part.id)
		return true
	return false

func get_all_slots() -> Array[String]:
	return ["suspension", "wheels", "engine", "brakes", "armor", "body", "interior", "special"]
