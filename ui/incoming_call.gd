extends CanvasLayer
## UI входящего звонка.

signal accepted()
signal declined()

@onready var name_label: Label = $Panel/VBox/NameLabel
@onready var accept_btn: Button = $Panel/VBox/HBox/AcceptButton
@onready var decline_btn: Button = $Panel/VBox/HBox/DeclineButton

func _ready() -> void:
	accept_btn.pressed.connect(_on_accept)
	decline_btn.pressed.connect(_on_decline)
	TimeManager.set_paused(true)
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null and pl.has_method("set_movement_enabled"):
		pl.set_movement_enabled(false)

func setup(caller_name: String) -> void:
	name_label.text = "📞 Звонит: %s" % caller_name

func _on_accept() -> void:
	_cleanup()
	accepted.emit()

func _on_decline() -> void:
	_cleanup()
	declined.emit()

func _cleanup() -> void:
	TimeManager.set_paused(false)
	var pl := get_tree().get_first_node_in_group("player") as Node3D
	if pl != null and pl.has_method("set_movement_enabled"):
		pl.set_movement_enabled(true)
	queue_free()
