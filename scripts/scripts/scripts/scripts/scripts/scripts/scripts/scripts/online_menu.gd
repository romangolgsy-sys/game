extends Control
## OnlineMenu — создание комнаты или вход по коду.

const CODE_LENGTH: int = 6
const ALPHABET: String = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"

@onready var create_button: Button = $Center/VBox/CreateButton
@onready var code_edit: LineEdit = $Center/VBox/CodeEdit
@onready var join_button: Button = $Center/VBox/JoinButton
@onready var back_button: Button = $Center/VBox/BackButton
@onready var status_label: Label = $Center/VBox/StatusLabel

func _ready() -> void:
	create_button.pressed.connect(_on_create_pressed)
	join_button.pressed.connect(_on_join_pressed)
	back_button.pressed.connect(_on_back_pressed)
	code_edit.max_length = CODE_LENGTH
	code_edit.placeholder_text = "КОД (6 симв.)"
	code_edit.text_changed.connect(_on_code_changed)
	status_label.text = ""

func _generate_code() -> String:
	var code: String = ""
	for i in CODE_LENGTH:
		code += ALPHABET[randi() % ALPHABET.length()]
	return code

func _on_create_pressed() -> void:
	randomize()
	var code: String = _generate_code()
	status_label.text = "Комната: %s" % code
	SceneManager.start_online(code)

func _on_code_changed(new_text: String) -> void:
	var filtered: String = ""
	for ch in new_text.to_upper():
		if ALPHABET.find(ch) != -1: filtered += ch
	if filtered != new_text:
		code_edit.text = filtered
		code_edit.caret_column = filtered.length()

func _on_join_pressed() -> void:
	var code: String = code_edit.text.strip_edges().to_upper()
	if code.length() != CODE_LENGTH:
		status_label.text = "Код должен быть 6 символов"
		return
	for ch in code:
		if ALPHABET.find(ch) == -1:
			status_label.text = "Только A-Z и 0-9"
			return
	status_label.text = "Подключение к %s..." % code
	SceneManager.start_online(code)

func _on_back_pressed() -> void: SceneManager.goto_main_menu()
