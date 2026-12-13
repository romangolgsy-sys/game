extends Area3D
class_name Interactable
## Базовый класс для всех интерактивных объектов.

enum ActionType { DOOR, PICKUP, SIT, SMOKE, ENTER }

@export var prompt_text: String = "Взаимодействовать"
@export var action_type: ActionType = ActionType.DOOR

signal interacted(player: Node3D)

func can_interact() -> bool:
	return true

func interact(player: Node3D) -> void:
	if not can_interact():
		return
	interacted.emit(player)
