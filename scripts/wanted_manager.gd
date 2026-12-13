extends Node

signal wanted_changed(stars: int)

const MAX_STARS := 5
const DECAY_TIME := 15.0  # секунд на спад одной звезды без свидетелей

var wanted: int = 0
var _decay_timer: float = 0.0
var _has_witness: bool = false

func add_wanted(amount: int = 1) -> void:
	wanted = clamp(wanted + amount, 0, MAX_STARS)
	_has_witness = true
	_decay_timer = 0.0
	wanted_changed.emit(wanted)

func clear_wanted() -> void:
	wanted = 0
	_has_witness = false
	wanted_changed.emit(wanted)

func set_witness(active: bool) -> void:
	_has_witness = active

func _process(delta: float) -> void:
	if wanted == 0 or _has_witness:
		return
	_decay_timer += delta
	if _decay_timer >= DECAY_TIME:
		_decay_timer = 0.0
		wanted = max(0, wanted - 1)
		wanted_changed.emit(wanted)
