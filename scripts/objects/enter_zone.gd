extends Interactable
## Вход в здание. Сохраняет позицию игрока и грузит интерьер.

@export_file("*.tscn") var interior_scene: String = ""
@export_file("*.tscn") var return_scene: String = "res://scenes/district_01.tscn"

func _ready() -> void:
	prompt_text = "Войти"
	action_type = ActionType.ENTER

func can_interact() -> bool:
	return not interior_scene.is_empty()

func interact(player: Node3D) -> void:
	super.interact(player)
	if interior_scene.is_empty(): return
	
	# Сохраняем позицию игрока перед входом
	GameManager.set_flag("player_return_pos", [global_position.x, global_position.y, global_position.z])
	if GameManager.current_mode == "story":
		SaveManager.save_game("story")
	SceneManager.goto(interior_scene)
