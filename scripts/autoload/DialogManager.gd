extends Node

signal dialog_finished

# Пример вызова: 
# DialogManager.start_dialog("Незнакомец", "Хочешь заработать?", ["Да", "Нет"])

func start_dialog(speaker: String, text: String, choices: Array = []):
	print("--- ", speaker, " ---")
	print(text)
	
	if choices.size() > 0:
		for i in range(choices.size()):
			print("[", i + 1, "] ", choices[i])
		# В реальности тут ожидание ввода от UI
		# Для теста автоматически выбираем 1 вариант
		_handle_choice(0)
	else:
		dialog_finished.emit()

func _handle_choice(index: int):
	print("Выбран вариант: ", index)
	if index == 0:
		StateManager.set_branch("criminal") # Если выбрал "Да"
	else:
		StateManager.set_branch("normal")
	dialog_finished.emit()
