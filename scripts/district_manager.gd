extends Node

signal district_entered(district_id: String)
signal district_exited(district_id: String)

var districts: Dictionary = {}
var current_district: String = ""

const DISTRICT_PATHS := {
	"district_01": "res://resources/districts/district_01.tres",
	"district_02": "res://resources/districts/district_02.tres",
	"district_03": "res://resources/districts/district_03.tres",
	"district_04": "res://resources/districts/district_04.tres",
	"district_05": "res://resources/districts/district_05.tres",
	"district_06": "res://resources/districts/district_06.tres",
	"district_07": "res://resources/districts/district_07.tres",
	"district_08": "res://resources/districts/district_08.tres",
	"district_09": "res://resources/districts/district_09.tres",
	"district_10": "res://resources/districts/district_10.tres"
}

func _ready() -> void:
	for id in DISTRICT_PATHS:
		if ResourceLoader.exists(DISTRICT_PATHS[id]):
			districts[id] = load(DISTRICT_PATHS[id])

func get_district_at(pos: Vector3) -> String:
	for id in districts:
		var d: DistrictData = districts[id]
		if Vector2(pos.x, pos.z).distance_to(Vector2(d.center.x, d.center.z)) <= d.radius:
			return id
	return ""

func update_player_position(pos: Vector3) -> void:
	var id := get_district_at(pos)
	if id != current_district:
		if current_district != "":
			district_exited.emit(current_district)
		current_district = id
		if id != "":
			district_entered.emit(id)

func get_district(id: String) -> DistrictData:
	return districts.get(id, null)

func get_island_districts(island: int) -> Array:
	var out: Array = []
	for id in districts:
		if districts[id].island == island:
			out.append(districts[id])
	return out
