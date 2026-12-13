extends CanvasLayer

@onready var stars_label: Label = $StarsLabel

func _ready() -> void:
	WantedManager.wanted_changed.connect(_update)
	_update(WantedManager.wanted)

func _update(stars: int) -> void:
	var out := ""
	for i in stars:
		out += "★"
	stars_label.text = out
	stars_label.visible = stars > 0
