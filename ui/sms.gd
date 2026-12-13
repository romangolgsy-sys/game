extends CanvasLayer
## UI СМС.

signal choice_made(choice_index: int)

@onready var from_label: Label = $Panel/VBox/FromLabel
@onready var text_label: Label = $Panel/VBox/TextLabel
@onready var choices_box: VBoxContainer = $Panel/VBox/ChoicesBox

func show_message(from_name: String, text: String, choices: Array) -> void:
	from_label.text = from_name
	text_label.text = text
	for c in choices_box.get_children():
		c.queue_free()
	if choices.is_empty():
		var btn: Button = Button.new()
		btn.text = "ОК"
		btn.pressed.connect(_dismiss)
		choices_box.add_child(btn)
	else:
		for i in choices.size():
			var btn: Button = Button.new()
			btn.text = String(choices[i])
			btn.pressed.connect(_on_choice.bind(i))
			choices_box.add_child(btn)
	var timer: Timer = Timer.new()
	timer.wait_time = 15.0
	timer.one_shot = true
	timer.timeout.connect(_dismiss)
	add_child(timer)
	timer.start()

func _on_choice(index: int) -> void:
	choice_made.emit(index)
	_dismiss()

func _dismiss() -> void:
	queue_free()
