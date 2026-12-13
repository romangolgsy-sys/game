extends Area3D

@export var prompt: String = "Сменить одежду"
@export var available_outfits: Array[String] = ["hoodie", "mask", "cop"]

func interact(player: Node) -> void:
	var next := available_outfits[randi() % available_outfits.size()]
	OutfitManager.change_outfit(next)
	print("Одежда: %s" % OutfitManager.outfits[next]["name"])
