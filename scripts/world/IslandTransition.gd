extends Area3D

@export var target_spawn_point: Node3D # Точка, куда телепортируется игрок
@export var is_bridge_open: bool = false # Если мост разведен, проход заблокирован

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("Player"):
		if is_bridge_open:
			print("Мост разведен! Проезд закрыт.")
			# Тут можно показать сообщение игроку
			return
			
		if target_spawn_point:
			print("Переход на другой остров...")
			body.global_position = target_spawn_point.global_position
		else:
			print("Точка спавна не назначена!")
