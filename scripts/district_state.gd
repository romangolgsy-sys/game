extends Node
class_name DistrictState
## Сохранение/восстановление состояния района.

const SAVE_KEY: String = "district_01_state"

var player_position: Vector3 = Vector3.ZERO
var npc_states: Array = []
var vehicle_state: Dictionary = {}

func collect_from_scene(district: Node) -> void:
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		player_position = player.global_position
	
	var pool: NPCPool = district.get_node_or_null("NPCPool") as NPCPool
	if pool != null:
		npc_states = pool.save_state()
	
	var vehicle: Vehicle = district.get_node_or_null("Vehicle") as Vehicle
	if vehicle != null:
		vehicle_state = vehicle.to_dict()

func save_to_game_manager() -> void:
	GameManager.set_flag(SAVE_KEY, {
		"player_pos": [player_position.x, player_position.y, player_position.z],
		"npc_states": npc_states.duplicate(true),
		"vehicle_state": vehicle_state.duplicate(true),
	})

func load_from_game_manager(district: Node) -> void:
	var data: Dictionary = GameManager.get_flag(SAVE_KEY, {}) as Dictionary
	if data.is_empty():
		return
	
	var pp: Array = data.get("player_pos", [0, 0, 0])
	player_position = Vector3(float(pp[0]), float(pp[1]), float(pp[2]))
	var player: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if player != null:
		player.global_position = player_position
	
	var pool: NPCPool = district.get_node_or_null("NPCPool") as NPCPool
	if pool != null and data.has("npc_states"):
		pool.load_state(data["npc_states"])
	
	var vehicle: Vehicle = district.get_node_or_null("Vehicle") as Vehicle
	if vehicle != null and data.has("vehicle_state"):
		vehicle.from_dict(data["vehicle_state"])
