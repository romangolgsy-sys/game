extends NPC
class_name ShopNPC

signal shop_requested(seller: ShopNPC)

func _ready() -> void:
	super._ready()
	state = State.IDLE
	var zone: Interactable = get_node_or_null("InteractZone") as Interactable
	if zone != null:
		zone.prompt_text = "Поговорить"
		zone.interacted.connect(_on_player_interact)

func _on_player_interact(player: Node3D) -> void:
	shop_requested.emit(self)
