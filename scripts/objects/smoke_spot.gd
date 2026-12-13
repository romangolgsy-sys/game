extends Interactable
const SMOKE_DURATION: float = 30.0
var _occupant: Node3D = null
var _timer: float = 0.0
var _smoking: bool = false

func _ready() -> void:
	prompt_text = "Покурить"

func _process(delta: float) -> void:
	if not _smoking: return
	_timer -= delta
	if _timer <= 0.0: _finish_smoking()

func interact(player: Node3D) -> void:
	super.interact(player)
	if _smoking:
		_finish_smoking()
		return
	if player == null or not player.has_method("set_movement_enabled"): return
	_occupant = player
	_smoking = true
	_timer = SMOKE_DURATION
	prompt_text = "Прекратить курить"
	player.set_movement_enabled(false)
	if player.has_method("play_smoke_animation"): player.play_smoke_animation()

func _finish_smoking() -> void:
	_smoking = false
	_timer = 0.0
	if _occupant != null:
		if _occupant.has_method("set_movement_enabled"): _occupant.set_movement_enabled(true)
		if _occupant.has_method("stop_smoke_animation"): _occupant.stop_smoke_animation()
	_occupant = null
	prompt_text = "Покурить"
