extends Area3D

@export var business_id: String = "it_company"
@export var price: int = 5000
@export var prompt: String = "Открыть бизнес"

func interact(player: Node) -> void:
	if EconomyManager.businesses.has(business_id):
		print("Бизнес уже открыт")
		return
	if EconomyManager.buy_business(business_id, price):
		print("Бизнес %s открыт за $%d" % [business_id, price])
	else:
		print("Недостаточно денег")
