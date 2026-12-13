extends Node

# Ветка: "normal" (обычная жизнь) или "criminal" (криминал)
var player_branch = "normal"
var player_age = 10
var completed_missions = []

func set_branch(new_branch: String):
	player_branch = new_branch
	print("[State] Игрок выбрал ветку: ", player_branch)
	# Тут можно отправлять сигнал, чтобы мир изменился

func add_age():
	player_age += 1
	print("[State] Игрок повзрослел. Возраст: ", player_age)

func complete_mission(mission_id: String):
	if not completed_missions.has(mission_id):
		completed_missions.append(mission_id)
		print("[State] Миссия выполнена: ", mission_id)
