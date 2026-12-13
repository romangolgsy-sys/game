extends CanvasLayer

signal item_purchased(item_id: String, price: int)

const ITEMS: Array = [
	{"id": "cigarettes", "name": "Сигареты", "price": 5},
	{"id": "water", "name": "Вода", "price": 3},
	{"id": "beer", "name": "Пиво", "price": 8},
]

@onready var money_label: Label = $Panel/VBox/MoneyLabel
@onready var items_box: VBoxContainer = $Panel/VBox/ItemsBox
@onready var close_button: Button = $Panel/VBox/CloseButton
@onready var message_label: Label = $Panel/VBox/MessageLabel

func _ready() -> void:
	visible = false
	close_button.pressed.connect(close)
	GameManager.money_changed.connect(_on_money_changed)

func open() -> void:
	visible = true
	_rebuild_items()
	_update_money_label()
	message_label.text = ""

func close() -> void:
	visible = false

func _rebuild_items() -> void:
	for c in items_box.get_children(): c.queue_free()
	for item in ITEMS:
		var btn: Button = Button.new()
		btn.text = "%s — $%d" % [item["name"], item["price"]]
		btn.pressed.connect(func(): _try_buy(item))
		items_box.add_child(btn)

func _try_buy(item: Dictionary) -> void:
	var price: int = int(item["price"])
	if GameManager.spend_money(price):
		GameManager.add_item(String(item["id"]))
		message_label.text = "Куплено: %s" % item["name"]
		item_purchased.emit(String(item["id"]), price)
	else:
		message_label.text = "Недостаточно денег"

func _update_money_label() -> void:
	money_label.text = "Деньги: $%d" % GameManager.money

func _on_money_changed(_val: int) -> void:
	if visible: _update_money_label()
