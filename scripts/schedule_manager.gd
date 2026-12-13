extends Node
## ScheduleManager — расписание школьных уроков и перемен.
## Синхронизирован с TimeManager. Вешается в Autoload.
##
## КАК РАБОТАЕТ ВРЕМЯ:
## - 1 игровой день (24 ч) = 1.5 ч реала (TimeManager.REAL_SECONDS_PER_DAY = 5400).
## - 1 игровой час ≈ 3.75 мин реала.
## - Урок = 3 игровых часа (≈ 11 мин 15 сек реала).
## - Перемена между уроками = 1 игровой час (≈ 3 мин 45 сек реала).
## - Всего 3 урока в день: 08:00–11:00, 12:00–15:00, 16:00–19:00.

signal bell_rung(kind: String)          # "start" | "end"
signal lesson_started(lesson_index: int, lesson_data: Dictionary)
signal lesson_ended(lesson_index: int)
signal break_started(next_lesson_index: int)
signal schedule_state_changed()

## Расписание — массив словарей. Cabinet_id — ID кабинета (см. lesson.gd).
const LESSONS: Array = [
	{"start_hour": 8,  "end_hour": 11, "cabinet_id": "math",    "subject": "Математика"},
	{"start_hour": 12, "end_hour": 15, "cabinet_id": "russian", "subject": "Русский язык"},
	{"start_hour": 16, "end_hour": 19, "cabinet_id": "physics", "subject": "Физика"},
]

## Состояние
enum Phase { NONE, LESSON, BREAK, AFTER_SCHOOL }
var current_phase: Phase = Phase.NONE
var current_lesson_index: int = -1   # -1 = ещё не было / закончилось
var _last_seen_hour: int = -1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# Подписываемся на смену часа в TimeManager
	TimeManager.hour_passed.connect(_on_hour_passed)
	# Первичная инициализация по текущему часу
	_refresh_state(true)

func _on_hour_passed(hour: int) -> void:
	_refresh_state(false)

func _refresh_state(silent: bool) -> void:
	var hour: int = TimeManager.get_hour()
	if hour == _last_seen_hour and not silent:
		return
	_last_seen_hour = hour

	# Ищем, что происходит в этот час
	var new_phase: Phase = Phase.AFTER_SCHOOL
	var new_index: int = -1
	for i in LESSONS.size():
		var lesson: Dictionary = LESSONS[i]
		var sh: int = int(lesson["start_hour"])
		var eh: int = int(lesson["end_hour"])
		if hour >= sh and hour < eh:
			new_phase = Phase.LESSON
			new_index = i
			break

	# Если не урок — определяем перемену
	if new_phase == Phase.AFTER_SCHOOL:
		# Перемена между уроками: если текущий час меньше начала следующего
		for i in LESSONS.size() - 1:
			var cur: Dictionary = LESSONS[i]
			var nxt: Dictionary = LESSONS[i + 1]
			if hour >= int(cur["end_hour"]) and hour < int(nxt["start_hour"]):
				new_phase = Phase.BREAK
				new_index = i
				break

	# Звонки и сигналы при переходе
	if new_phase != current_phase or new_index != current_lesson_index:
		# Урок закончился
		if current_phase == Phase.LESSON and current_lesson_index != -1:
			lesson_ended.emit(current_lesson_index)
			if not silent: bell_rung.emit("end")

		# Урок начался
		if new_phase == Phase.LESSON:
			lesson_started.emit(new_index, LESSONS[new_index])
			if not silent: bell_rung.emit("start")

		# Перемена началась
		if new_phase == Phase.BREAK:
			break_started.emit(new_index + 1)

		current_phase = new_phase
		current_lesson_index = new_index
		schedule_state_changed.emit()

# --- Утилиты для других систем ---
func get_current_lesson() -> Dictionary:
	if current_lesson_index == -1: return {}
	return LESSONS[current_lesson_index]

func is_lesson_time() -> bool:
	return current_phase == Phase.LESSON

func is_break() -> bool:
	return current_phase == Phase.BREAK

func get_phase_name() -> String:
	match current_phase:
		Phase.LESSON: return "Урок"
		Phase.BREAK: return "Перемена"
		Phase.AFTER_SCHOOL: return "После уроков"
		_: return "—"

func get_remaining_minutes() -> int:
	# Сколько игровых минут до конца текущего урока
	if current_phase != Phase.LESSON: return 0
	var lesson: Dictionary = LESSONS[current_lesson_index]
	var end_hour: int = int(lesson["end_hour"])
	return max(0, end_hour * 60 - (TimeManager.get_hour() * 60 + TimeManager.get_minute()))

# --- Сериализация ---
func to_dict() -> Dictionary:
	return {
		"current_phase": current_phase,
		"current_lesson_index": current_lesson_index,
		"last_seen_hour": _last_seen_hour,
	}

func from_dict(data: Dictionary) -> void:
	current_phase = int(data.get("current_phase", Phase.NONE))
	current_lesson_index = int(data.get("current_lesson_index", -1))
	_last_seen_hour = int(data.get("last_seen_hour", -1))
