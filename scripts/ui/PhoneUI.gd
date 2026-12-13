extends CanvasLayer

func _ready():
	hide()
	$Panel/VBoxContainer/CallButton.pressed.connect(_on_call_pressed)

func _input(event):
	if event.is_action_pressed("ui_cancel"): # Кнопка Esc
		toggle_phone()

func toggle_phone():
	visible = !visible

func _on_call_pressed():
	# Логика ответа на звонок
	hide()
	# Запускаем криминальную миссию (например, первый звонок в 10 лет)
	DialogManager.start_dialog(
		"Незнакомый голос",
		"Слышал, ты ищешь легкие деньги? Есть работенка.",
		["Согласиться", "Бросить трубку"]
	)
