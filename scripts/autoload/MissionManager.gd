extends Node

var active_missions = []
var completed_missions = []

func _ready():
	# Подключаемся к StateManager, чтобы узнавать о взрослении
	# StateManager.add_age() вызовет это через сигнал
	pass

func start_mission(mission_id: String):
	print("[Mission] Запуск миссии: ", mission_id)
	# Тут загрузка сцены миссии или запуск логики
	# В реальности: get_tree().change_scene_to_file("res://scenes/missions/" + mission_id + ".tscn")

func complete_mission(mission_id: String):
	print("[Mission] Миссия завершена: ", mission_id)
	StateManager.complete_mission(mission_id)
