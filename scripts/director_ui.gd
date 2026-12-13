extends CanvasLayer
## UI диалога с директором.

signal dialogue_resolved(choice: String)

@onready var text_label: Label = $Panel/VBox/TextLabel
@onready var lie_button: Button = $Panel/VBox/LieButton
@onready var confess_button: Button = $Panel/VBox/ConfessButton

func _ready() -> void:
	add_to_group("director_ui")
	visible = false
	lie_button.pressed.connect(func(): _resolve("lie"))
	confess_button.pressed.connect(func(): _resolve("confess"))

func show_dialogue(violation: String) -> void:
	text_label.text = "Директор: «Что это было? Объяснись.»\n(Нарушение: %s)" % violation
	visible = true

func _resolve(choice: String) -> void:
	visible = false
	dialogue_resolved.emit(choice)
