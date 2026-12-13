extends Node

signal garage_changed

var owned_vehicles: Array[String] = []
var selected_vehicle: String = ""

const VEHICLE_PATHS := {
	"scooter": "res://resources/vehicles/scooter.tres",
	"sedan": "res://resources/vehicles/sedan.tres",
	"jeep": "res://resources/vehicles/jeep.tres",
	"truck": "res://resources/vehicles/truck.tres",
	"motorcycle": "res://resources/vehicles/motorcycle.tres",
	"helicopter": "res://resources/vehicles/helicopter.tres"
}

func buy_vehicle(vehicle_id: String) -> bool:
	if owned_vehicles.has(vehicle_id):
		return false
	if not VEHICLE_PATHS.has(vehicle_id):
		return false
	var data: VehicleData = load(VEHICLE_PATHS[vehicle_id])
	if not GameManager.spend_money(data.price):
		return false
	owned_vehicles.append(vehicle_id)
	garage_changed.emit()
	return true

func has_vehicle(vehicle_id: String) -> bool:
	return owned_vehicles.has(vehicle_id)

func select_vehicle(vehicle_id: String) -> void:
	if owned_vehicles.has(vehicle_id):
		selected_vehicle = vehicle_id

func get_selected_data() -> VehicleData:
	if selected_vehicle == "":
		return null
	return load(VEHICLE_PATHS[selected_vehicle])
