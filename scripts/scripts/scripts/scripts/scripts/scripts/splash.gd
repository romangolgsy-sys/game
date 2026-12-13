extends Control
## Splash — заставка с картинками и кнопкой «Пропустить».

const IMAGE_PATHS: Array[String] = [
	"res://assets/splash/1.png",
	"res://assets/splash/2.png",
	"res://assets/splash/3.png",
	"res://assets/splash/4.png",
]
const TIME_PER_IMAGE: float = 1.5
const FADE_TIME: float = 0.5

var IMAGES: Array[Texture2D] = []
var _current: int = 0
var _busy: bool = false
var _skipped: bool = false

@onready var image_rect: TextureRect = $ImageRect
@onready var skip_button: Button = $SkipButton
@onready var progress: ProgressBar = $ProgressBar

func _ready() -> void:
	for p in IMAGE_PATHS:
		if ResourceLoader.exists(p):
			var tex: Texture2D = load(p)
			if tex != null: IMAGES.append(tex)

	skip_button.pressed.connect(_on_skip_pressed)
	progress.max_value = IMAGES.size() if IMAGES.size() > 0 else 1
	progress.value = 0

	if IMAGES.is_empty():
		await get_tree().process_frame
		_go_to_menu()
		return
	_show_image(0)

func _show_image(index: int) -> void:
	if _skipped: return
	if index >= IMAGES.size():
		_go_to_menu()
		return
	_current = index
	image_rect.texture = IMAGES[index]
	image_rect.modulate.a = 0.0

	var tween: Tween = create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.tween_property(image_rect, "modulate:a", 1.0, FADE_TIME)
	await tween.finished

	await _wait_with_skip(TIME_PER_IMAGE)
	if _skipped: return
	
	var tween_out: Tween = create_tween()
	tween_out.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween_out.tween_property(image_rect, "modulate:a", 0.0, FADE_TIME)
	await tween_out.finished
	progress.value = index + 1
	_show_image(index + 1)

func _wait_with_skip(seconds: float) -> void:
	var t: float = 0.0
	while t < seconds and not _skipped:
		t += get_process_delta_time()
		await get_tree().process_frame

func _on_skip_pressed() -> void:
	if _busy: return
	_busy = true
	_skipped = true
	_go_to_menu()

func _go_to_menu() -> void:
	if _busy and not _skipped: return
	_busy = true
	SceneManager.goto_main_menu()
