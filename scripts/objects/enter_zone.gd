extends Interactable
@export_file("*.tscn") var target_scene: String = ""

func _ready() -> void:
	prompt_text = "Войти"

func can_interact() -> bool:
	return not target_scene.is_empty()

func interact(player: Node3D) -> void:
	super.interact(player)
	if target_scene.is_empty(): return
	if GameManager.current_mode == "story":
		SaveManager.save_game("story")
	SceneManager.goto(target_scene)
