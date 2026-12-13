extends Node

const ITEMS := {
	"cigarettes": {"name": "Сигареты", "price": 2},
	"water": {"name": "Вода", "price": 1},
	"beer": {"name": "Пиво", "price": 3},
	"bread": {"name": "Хлеб", "price": 1}
}

func buy(item_id: String) -> bool:
	if not ITEMS.has(item_id):
		return false
	if not EconomyManager.spend_money(ITEMS[item_id]["price"]):
		return false
	GameManager.inventory.append(item_id)
	return true

func get_price(item_id: String) -> int:
	return ITEMS.get(item_id, {}).get("price", 0)
