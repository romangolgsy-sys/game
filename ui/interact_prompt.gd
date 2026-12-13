extends CanvasLayer

@onready var label: Label = $Label
@onready var interact_button: Button = $InteractButton
signal interact_pressed()

func _ready() -> void:
	hide_prompt()
	if interact_button:
		interact_button.pressed.connect(func(): interact_pressed.emit())

func show_prompt(text: String) -> void:
	label.text = "[E] %s" % text
	visible = true
	if interact_button: interact_button.visible = true

func hide_prompt() -> void:
	visible = false
	label.text = ""
	if interact_button: interact_button.visible = false
