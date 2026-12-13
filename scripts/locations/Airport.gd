extends Area3D

@export var ticket_price: float = 50.0
@export var destination_pos: Vector3 = Vector3(0, 0, 0)

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("Player"):
		# Тут должен быть вызов твоего UI для покупки билета
		print("Аэропорт: С вас $", ticket_price)
		# Псевдо-логика покупки (для теста)
		if body.get("money") >= ticket_price:
			body.set("money", body.get("money") - ticket_price)
			print("Билет куплен. Перелет...")
			body.global_position = destination_pos
		else:
			print("Недостаточно денег!")
