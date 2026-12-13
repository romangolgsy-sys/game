extends Control
## MainMenu — главное меню.

@onready var story_button: Button = $Center/VBox/StoryButton
@onready var online_button: Button = $Center/VBox/OnlineButton
@onready var settings_button: Button = $Center/VBox/SettingsButton
@onready var quit_button: Button = $Center/VBox/QuitButton
@onready var settings_panel: Panel = $SettingsPanel
@onready var close_settings_button: Button = $SettingsPanel/VBox/CloseButton
@onready var info_label: Label = $Center/VBox/InfoLabel

func _ready() -> void:
	story_button.pressed.connect(_on_story_pressed)
	online_button.pressed.connect(_on_online_pressed)
	settings_button.pressed.connect(_on_settings_pressed)
	quit_button.pressed.connect(_on_quit_pressed)
	close_settings_button.pressed.connect(_on_close_settings)
	settings_panel.visible = false
	info_label.text = "Найдено сохранение сюжета" if SaveManager.has_save("story") else ""

func _on_story_pressed() -> void:
	if SaveManager.has_save("story"):
		SaveManager.load_game("story")
	else:
		GameManager.reset()
		TimeManager.from_dict({})
		MissionManager.reset()
	SceneManager.start_story()

func _on_online_pressed() -> void: SceneManager.goto_online_menu()
func _on_settings_pressed() -> void: settings_panel.visible = true
func _on_close_settings() -> void: settings_panel.visible = false
func _on_quit_pressed() -> void: get_tree().quit()
