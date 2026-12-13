extends Node3D
class_name NPCPool

const POOL_SIZE: int = 10
const NPC_SCENE_PATH: String = "res://scenes/npc.tscn"

const ROUTES: Array = [
	[Vector3(-20, 0, -10), Vector3(-20, 0, 20), Vector3(0, 0, 20), Vector3(0, 0, -10)],
	[Vector3(15, 0, -5), Vector3(15, 0, 25), Vector3(-15, 0, 25), Vector3(-15, 0, -5)],
	[Vector3(30, 0, 0), Vector3(30, 0, 30), Vector3(5, 0, 30)],
	[Vector3(-30, 0, 10), Vector3(-30, 0, -20), Vector3(-5, 0, -20)],
	[Vector3(10, 0, 10), Vector3(-10, 0, 10), Vector3(-10, 0, -10), Vector3(10, 0, -10)],
]

var _pool: Array[NPC] = []
var _scene: PackedScene = null

func _ready() -> void:
	_scene = load(NPC_SCENE_PATH)
	if _scene == null:
		push_error("NPCPool: не найден %s" % NPC_SCENE_PATH)
		return
	_spawn_pool()

func _spawn_pool() -> void:
	for i in POOL_SIZE:
		var npc: NPC = _scene.instantiate() as NPC
		add_child(npc)
		var route: Array = ROUTES[i % ROUTES.size()]
		var wp: Array[Vector3] = []
		for p in route:
			wp.append(p + Vector3(randf_range(-2, 2), 0, randf_range(-2, 2)))
		npc.waypoints = wp
		npc.global_position = wp[0]
		npc.npc_died.connect(_on_npc_died)
		_pool.append(npc)

func _on_npc_died(npc: NPC) -> void:
	await get_tree().create_timer(5.0).timeout
	if not is_instance_valid(npc): return
	npc.visible = true
	npc.health = npc.max_health
	npc.global_position = npc.waypoints[0] if npc.waypoints.size() > 0 else global_position
	npc.state = NPC.State.WALKING

func save_state() -> Array:
	var arr: Array = []
	for npc in _pool:
		if is_instance_valid(npc): arr.append(npc.to_dict())
	return arr

func load_state(arr: Array) -> void:
	for i in mini(arr.size(), _pool.size()):
		if is_instance_valid(_pool[i]):
			_pool[i].from_dict(arr[i])
