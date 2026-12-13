extends CanvasLayer
class_name DialogUI
## Диалоговая система.

const DIALOG_DIR: String = "res://dialogues"

@onready var speaker_label: Label = $Panel/VBox/SpeakerLabel
@onready var text_label: Label = $Panel/VBox/TextLabel
@onready var choices_box: VBoxContainer = $Panel/VBox/ChoicesBox

var _nodes: Dictionary = {}
var _current_node_id: String = "start"

func start_dialog(dialog_id: String) -> void:
	var path: String = "%s/%s.json" % [DIALOG_DIR, dialog_id]
	if not FileAccess.file_exists(path):
		push_warning("Dialog: не найден %s" % path)
		queue_free()
		return
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		queue_free()
		return
	var text: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Dialog: битый JSON %s" % path)
		queue_free()
		return
	var data: Dictionary = parsed
	_nodes.clear()
	for n in data.get("nodes", []):
		var n_dict: Dictionary = n
		_nodes[String(n_dict.get("id", ""))] = n_dict

	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null and pl.has_method("set_movement_enabled"):
		pl.set_movement_enabled(false)

	_current_node_id = "start"
	_show_node(_current_node_id)

func _show_node(node_id: String) -> void:
	if not _nodes.has(node_id):
		_close()
		return
	var node: Dictionary = _nodes[node_id]
	speaker_label.text = String(node.get("speaker", ""))
	text_label.text = String(node.get("text", ""))
	for c in choices_box.get_children():
		c.queue_free()
	var choices: Array = node.get("choices", [])
	if choices.is_empty():
		var btn: Button = Button.new()
		btn.text = "Дальше"
		btn.pressed.connect(_on_next_pressed.bind(node))
		choices_box.add_child(btn)
	else:
		for i in choices.size():
			var ch: Dictionary = choices[i]
			var btn: Button = Button.new()
			btn.text = String(ch.get("text", "..."))
			btn.pressed.connect(_on_choice.bind(ch))
			choices_box.add_child(btn)

func _on_choice(choice: Dictionary) -> void:
	var next: Variant = choice.get("next", null)
	if next == null:
		_execute_action_from_node(_nodes.get(_current_node_id, {}))
		_close()
	else:
		if choice.has("action"):
			_execute_action(String(choice["action"]))
		_current_node_id = String(next)
		_show_node(_current_node_id)

func _on_next_pressed(node: Dictionary) -> void:
	_execute_action_from_node(node)
	var next: Variant = node.get("next", null)
	if next == null:
		_close()
	else:
		_current_node_id = String(next)
		_show_node(_current_node_id)

func _execute_action_from_node(node: Dictionary) -> void:
	if node.has("action"):
		_execute_action(String(node["action"]))

func _execute_action(action_str: String) -> void:
	var parts: PackedStringArray = action_str.split(":")
	if parts.size() < 2:
		return
	match String(parts[0]):
		"start_mission":
			MissionManager.add_mission(String(parts[1]), String(parts[1]))
			MissionManager.set_mission_state(String(parts[1]), MissionManager.STATE_ACTIVE)
		"set_flag":
			if parts.size() >= 3:
				GameManager.set_flag(String(parts[1]), String(parts[2]))
		"give_money":
			GameManager.add_money(int(parts[1]))
		"give_item":
			GameManager.add_item(String(parts[1]))

func _close() -> void:
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null and pl.has_method("set_movement_enabled"):
		pl.set_movement_enabled(true)
	queue_free()
