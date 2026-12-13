extends Node
## CallManager — входящие и исходящие звонки. (Автозагрузка)

signal call_received(caller_name: String)
signal call_accepted(caller_name: String, dialogue_id: String)
signal call_declined(caller_name: String)

const INCOMING_UI_SCENE: String = "res://ui/incoming_call.tscn"
const PROXIMITY_RADIUS: float = 15.0

var history: Array = []
var _incoming_ui: CanvasLayer = null

func trigger_incoming_call(caller_name: String, dialogue_id: String) -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		rpc_id(1, "request_call", caller_name, dialogue_id)
		return
	rpc("receive_call_rpc", caller_name, dialogue_id)

@rpc("any_peer", "call_remote", "reliable")
func request_call(caller_name: String, dialogue_id: String) -> void:
	if not multiplayer.is_server(): return
	rpc("receive_call_rpc", caller_name, dialogue_id)

@rpc("authority", "call_remote", "reliable")
func receive_call_rpc(caller_name: String, dialogue_id: String) -> void:
	var host: Node3D = get_tree().get_first_node_in_group("player")
	if host == null: return
	if multiplayer.get_remote_sender_id() != 0 and host.global_position.distance_to(_local_player_pos()) > PROXIMITY_RADIUS:
		return
	_spawn_incoming_ui(caller_name, dialogue_id)

func _local_player_pos() -> Vector3:
	var p: Node3D = get_tree().get_first_node_in_group("player") as Node3D
	if p == null: return Vector3.ZERO
	return p.global_position

func _spawn_incoming_ui(caller_name: String, dialogue_id: String) -> void:
	if _incoming_ui != null and is_instance_valid(_incoming_ui):
		return
	var scene: PackedScene = load(INCOMING_UI_SCENE)
	if scene == null:
		push_warning("CallManager: не найден %s" % INCOMING_UI_SCENE)
		return
	_incoming_ui = scene.instantiate() as CanvasLayer
	get_tree().current_scene.add_child(_incoming_ui)
	_incoming_ui.setup(caller_name)
	_incoming_ui.accepted.connect(_on_call_accepted.bind(caller_name, dialogue_id))
	_incoming_ui.declined.connect(_on_call_declined.bind(caller_name))

func _on_call_accepted(caller_name: String, dialogue_id: String) -> void:
	history.append({"contact": caller_name, "type": "in", "time": TimeManager.get_time_string()})
	call_received.emit(caller_name)
	call_accepted.emit(caller_name, dialogue_id)
	_incoming_ui = null
	var dialog_scene: PackedScene = load("res://ui/dialog.tscn")
	if dialog_scene != null:
		var dlg: CanvasLayer = dialog_scene.instantiate()
		get_tree().current_scene.add_child(dlg)
		dlg.start_dialog(dialogue_id)

func _on_call_declined(caller_name: String) -> void:
	history.append({"contact": caller_name, "type": "in", "time": TimeManager.get_time_string()})
	call_declined.emit(caller_name)
	_incoming_ui = null
	GameManager.set_flag("declined_%s" % caller_name, true)
