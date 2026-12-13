extends CanvasLayer

@onready var label: Label = $MoneyLabel

func _ready() -> void:
	EconomyManager.money_changed.connect(_update)
	_update(GameManager.money)

func _update(amount: int) -> void:
	label.text = "$%d" % amount
