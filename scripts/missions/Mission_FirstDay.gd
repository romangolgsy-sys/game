extends Area3D

func _ready():
	body_entered.connect(_on_body_entered)

func _on_body_entered(body):
	if body.is_in_group("Player") and StateManager.player_age == 10:
		_start_first_day()

func _start_first_day():
	MissionManager.start_mission("first_day_school")
	
	# Запускаем диалог через менеджер
	DialogManager.start_dialog(
		"Учительница", 
		"Почему ты без сменки? Нарушаешь правила?",
		["Извиниться и надеть сменку", "Нагрубить и прогулять"]
	)
	
	# Ждем окончания диалога
	await DialogManager.dialog_finished
	
	# Проверяем выбор
	if StateManager.player_branch == "criminal":
		print("Миссия провалена: ты прогулял урок.")
	else:
		print("Миссия выполнена: ты надел сменку.")
		MissionManager.complete_mission("first_day_school")
