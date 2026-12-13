extends Node
## TimeManager — игровое время (1 день = 1.5 часа реала).

signal minute_passed(hour: int, minute: int)
signal hour_passed(hour: int)
signal day_passed(day: int)
signal time_updated(hour: int, minute: int)

const REAL_SECONDS_PER_DAY: float = 1.5 * 60.0 * 60.0
const MINUTES_PER_DAY: int = 24 * 60
const REAL_SECONDS_PER_GAME_MINUTE: float = REAL_SECONDS_PER_DAY / float(MINUTES_PER_DAY)
const START_HOUR: int = 8
const START_MINUTE: int = 0

var _minute_of_day: int = START_HOUR * 60 + START_MINUTE
var day: int = 1
var _accum: float = 0.0
var paused: bool = false
var speed_multiplier: float = 1.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta: float) -> void:
	if paused:
		return
	_accum += delta * speed_multiplier
	while _accum >= REAL_SECONDS_PER_GAME_MINUTE:
		_accum -= REAL_SECONDS_PER_GAME_MINUTE
		_advance_minute()

func _advance_minute() -> void:
	_minute_of_day += 1
	if _minute_of_day >= MINUTES_PER_DAY:
		_minute_of_day = 0
		day += 1
		day_passed.emit(day)

	var h: int = _minute_of_day / 60
	var m: int = _minute_of_day % 60
	minute_passed.emit(h, m)
	if m == 0:
		hour_passed.emit(h)
	time_updated.emit(h, m)

func get_hour() -> int:
	return _minute_of_day / 60

func get_minute() -> int:
	return _minute_of_day % 60

func get_time_string() -> String:
	return "%02d:%02d" % [get_hour(), get_minute()]

func get_day_progress() -> float:
	return float(_minute_of_day) / float(MINUTES_PER_DAY)

func set_time(hour: int, minute: int) -> void:
	_minute_of_day = clampi(hour, 0, 23) * 60 + clampi(minute, 0, 59)
	_accum = 0.0
	time_updated.emit(get_hour(), get_minute())

func skip_to_next_morning() -> void:
	if _minute_of_day < 23 * 60:
		while _minute_of_day != 0:
			_advance_minute()
	set_time(7, 0)

func set_paused(value: bool) -> void:
	paused = value

func to_dict() -> Dictionary:
	return {
		"minute_of_day": _minute_of_day,
		"day": day,
		"accum": _accum,
	}

func from_dict(data: Dictionary) -> void:
	_minute_of_day = clampi(int(data.get("minute_of_day", START_HOUR * 60)), 0, MINUTES_PER_DAY - 1)
	day = max(1, int(data.get("day", 1)))
	_accum = float(data.get("accum", 0.0))
	time_updated.emit(get_hour(), get_minute())
