extends Node

signal business_bought(id: String)
signal income_paid(id: String, amount: int)

const BUSINESSES := {
	"it_company": {"name": "IT-компания", "cost": 5000, "income": 100, "interval": 60.0},
	"shop": {"name": "Магазин", "cost": 3000, "income": 50, "interval": 60.0}
}

var owned: Dictionary = {}  # id -> {timer}

func buy_business(id: String) -> bool:
	if not BUSINESSES.has(id) or owned.has(id):
		return false
	if not EconomyManager.spend_money(BUSINESSES[id]["cost"]):
		return false
	owned[id] = {"timer": BUSINESSES[id]["interval"]}
	business_bought.emit(id)
	return true

func _process(delta: float) -> void:
	for id in owned.keys():
		owned[id]["timer"] -= delta
		if owned[id]["timer"] <= 0.0:
			owned[id]["timer"] = BUSINESSES[id]["interval"]
			var amount: int = BUSINESSES[id]["income"]
			EconomyManager.add_money(amount)
			income_paid.emit(id, amount)
