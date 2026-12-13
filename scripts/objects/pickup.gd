extends Interactable
@export var item_id: String = "apple"

func _ready() -> void:
	prompt_text = "Поднять"

func interact(player: Node3D) -> void:
	super.interact(player)
	if not item_id.is_empty():
		GameManager.add_item(item_id)
		queue_free()
