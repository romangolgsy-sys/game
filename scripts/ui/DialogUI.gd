extends CanvasLayer

@onready var speaker_label = $Panel/VBoxContainer/SpeakerLabel
@onready var text_label = $Panel/VBoxContainer/TextLabel
@onready var choices_container = $Panel/VBoxContainer/ChoicesContainer

var current_choices = []

func _ready():
	hide()
	# Подключаемся к сигналу менеджера диалогов
	DialogManager.connect("show_dialog", _on_show_dialog)

func _on_show_dialog(speaker: String, text: String, choices: Array):
	show()
	speaker_label.text = speaker
	text_label.text = text
	
	# Очищаем старые кнопки
	for child in choices_container.get_children():
		child.queue_free()
		
	# Создаем новые кнопки
	for i in range(choices.size()):
		var btn = Button.new()
		btn.text = choices[i]
		btn.pressed.connect(_on_choice_selected.bind(i))
		choices_container.add_child(btn)

func _on_choice_selected(index: int):
	hide()
	DialogManager._handle_choice(index)
