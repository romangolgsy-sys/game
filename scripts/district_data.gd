class_name DistrictData
extends Resource

@export var id: String = "district_01"
@export var display_name: String = "Район 1"
@export var island: int = 1  # 1 или 2
@export var center: Vector3 = Vector3.ZERO
@export var radius: float = 100.0
@export var danger_level: int = 1  # 1-5
@export var has_school: bool = false
@export var has_shop: bool = false
@export var has_black_market: bool = false
@export var has_airport: bool = false
@export var has_military: bool = false
@export var has_club: bool = false
@export var has_bank: bool = false
@export var scene_path: String = ""
