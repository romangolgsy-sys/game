extends Node
## SmsManager — СМС. (Автозагрузка)

signal sms_received(from_name: String)
signal sms_choice_made(sms_id: String, choice_index: int)

const SMS_UI_SCENE: String = "res://ui/sms.tscn"

var messages: Array = []

func send_sms(from_name: String, text: String, choices: Array = []) -> void:
	if multiplayer.has_multiplayer_peer() and not multiplayer.is_server():
		rpc_id(1, "request_sms", from_name, text, choices)
		return
	_do_send(from_name, text, choices)
	if multiplayer.has_multiplayer_peer() and multiplayer.is_server():
		rpc("receive_sms_rpc", from_name, text, choices)

@rpc("any_peer", "call_remote", "reliable")
func request_sms(from_name: String, text: String, choices: Array) -> void:
	if not multiplayer.is_server(): return
	rpc("receive_sms_rpc", from_name, text, choices)

@rpc("authority", "call_remote", "reliable")
func receive_sms_rpc(from_name: String, text: String, choices: Array) -> void:
	_do_send(from_name, text, choices)

func _do_send(from_name: String, text: String, choices: Array) -> void:
	messages.append({"from": from_name, "text": text, "choices": choices})
	sms_received.emit(from_name)
	var scene: PackedScene = load(SMS_UI_SCENE)
	if scene != null:
		var ui: CanvasLayer = scene.instantiate()
		get_tree().current_scene.add_child(ui)
		ui.show_message(from_name, text, choices)
		ui.choice_made.connect(_on_choice_made.bind(from_name))

func _on_choice_made(choice_index: int, from_name: String) -> void:
	sms_choice_made.emit(from_name, choice_index)
	GameManager.set_flag("sms_choice_%s" % from_name, choice_index)
