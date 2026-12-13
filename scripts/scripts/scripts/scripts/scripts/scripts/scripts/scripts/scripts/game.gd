extends Node3D
## Game — заглушка игровой сцены.

@onready var info_label: Label = $UI/InfoLabel
@onready var back_button: Button = $UI/BackButton

func _ready() -> void:
	back_button.pressed.connect(_on_back)
	_update_info()

func _update_info() -> void:
	var mode_text: String = "Сюжет" if GameManager.current_mode == "story" else "Онлайн"
	info_label.text = "%s | Комната: %s | Время: %s | День: %d | Деньги: %d" % [
		mode_text, GameManager.current_room_code, TimeManager.get_time_string(), TimeManager.day, GameManager.money
	]

func _on_back() -> void:
	if GameManager.current_mode == "story":
		SaveManager.save_game("story")
	SceneManager.goto_main_menu()
