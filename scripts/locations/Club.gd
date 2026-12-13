extends Area3D

@export var entry_fee: float = 20.0
@onready var music = $AudioStreamPlayer

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("Player"):
		if body.get("money") >= entry_fee:
			body.set("money", body.get("money") - entry_fee)
			print("Вход в клуб оплачен. Добро пожаловать!")
			if music: music.play()
		else:
			print("Вход запрещен. Нужно $", entry_fee)
