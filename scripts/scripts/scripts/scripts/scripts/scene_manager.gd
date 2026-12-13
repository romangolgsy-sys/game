extends Node
## SceneManager — переходы между сценами с затемнением.

signal scene_changed(scene_path: String)

const SPLASH_SCENE: String = "res://scenes/splash.tscn"
const MAIN_MENU_SCENE: String = "res://scenes/main_menu.tscn"
const ONLINE_MENU_SCENE: String = "res://scenes/online_menu.tscn"
const GAME_SCENE: String = "res://scenes/game.tscn"
const FADE_TIME: float = 0.25

var _overlay: ColorRect
var _is_transitioning: bool = false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_overlay()

func _setup_overlay() -> void:
	var layer: CanvasLayer = CanvasLayer.new()
	layer.layer = 128
	add_child(layer)
	_overlay = ColorRect.new()
	_overlay.color = Color(0, 0, 0, 0)
	_overlay.anchor_right = 1.0
	_overlay.anchor_bottom = 1.0
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_overlay)

func goto(scene_path: String) -> void:
	if _is_transitioning: return
	_is_transitioning = true
	await _fade_to(1.0)
	var err: int = get_tree().change_scene_to_file(scene_path)
	if err != OK:
		push_error("SceneManager: не удалось загрузить %s" % scene_path)
	await get_tree().process_frame
	await _fade_to(0.0)
	_is_transitioning = false
	scene_changed.emit(scene_path)

func goto_main_menu() -> void: goto(MAIN_MENU_SCENE)
func goto_splash() -> void: goto(SPLASH_SCENE)
func goto_online_menu() -> void: goto(ONLINE_MENU_SCENE)

func start_story() -> void:
	GameManager.current_mode = "story"
	GameManager.current_room_code = "story"
	goto(GAME_SCENE)

func start_online(room_code: String) -> void:
	GameManager.current_mode = "online"
	GameManager.current_room_code = room_code.to_upper()
	goto(GAME_SCENE)

func _fade_to(target_alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(_overlay, "color:a", target_alpha, FADE_TIME)
	await tween.finished
