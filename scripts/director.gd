extends NPC
class_name Director
## Директор. Принимает жалобы на нарушения и открывает диалог.

signal dialogue_opened(player: Node3D, violation: String)
signal dialogue_closed(outcome: String)

const LIE_RISK_CHANCE: float = 0.5   # 50% что враньё раскроется позже

var _active_dialogue: bool = false

func _ready() -> void:
	super._ready()
	add_to_group("director")
	state = State.IDLE
	var zone: Interactable = get_node_or_null("InteractZone") as Interactable
	if zone != null:
		zone.prompt_text = "Поговорить с директором"
		zone.interacted.connect(_on_player_interact)

func _on_player_interact(player: Node3D) -> void:
	# Если уже есть активное нарушение — начинаем диалог
	var pending: String = GameManager.get_flag("pending_violation", "") as String
	if pending.is_empty():
		return
	_open_dialogue(player, pending)

func report_violation(player: Node3D, violation: String) -> void:
	# Сохраняем нарушение как флаг
	GameManager.set_flag("pending_violation", violation)
	# Если директора нет на месте — он ждёт игрока в кабинете
	_open_dialogue(player, violation)

func _open_dialogue(player: Node3D, violation: String) -> void:
	if _active_dialogue: return
	_active_dialogue = true
	dialogue_opened.emit(player, violation)
	# Найдём UI директора
	var ui := get_tree().get_first_node_in_group("director_ui") as CanvasLayer
	if ui != null and ui.has_method("show_dialogue"):
		ui.show_dialogue(violation)
		ui.dialogue_resolved.connect(_on_dialogue_resolved)
		player.set_movement_enabled(false)

func _on_dialogue_resolved(choice: String) -> void:
	_active_dialogue = false
	var player := get_tree().get_first_node_in_group("player") as Node3D
	if player != null and player.has_method("set_movement_enabled"):
		player.set_movement_enabled(true)

	match choice:
		"lie":
			# Игрок соврал — 50% шанс, что родители узнают позже
			if randf() < LIE_RISK_CHANCE:
				GameManager.set_flag("parents_notified", true)
				GameManager.add_reputation(-15)
				GameManager.spend_money(20)
				dialogue_closed.emit("lie_caught")
			else:
				GameManager.add_reputation(-5)
				dialogue_closed.emit("lie_escaped")
		"confess":
			GameManager.set_flag("parents_notified", true)
			GameManager.set_flag("house_arrest", true)
			GameManager.add_reputation(-20)
			GameManager.spend_money(30)
			dialogue_closed.emit("confess")
	GameManager.set_flag("pending_violation", "")
