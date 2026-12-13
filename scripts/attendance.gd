extends Node
## AttendanceManager — посещаемость и оценки.

signal attendance_updated(cabinet_id: String, status: String)
signal grade_updated(subject: String, grade: int)
signal expelled()

const SKIP_LIMIT: int = 3   # 3 прогула подряд → отчисление

## cabinet_id -> Array["arrived"|"late"|"skipped", ...]
var records: Dictionary = {}
var consecutive_skips: int = 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	ScheduleManager.lesson_started.connect(_on_lesson_started)
	ScheduleManager.lesson_ended.connect(_on_lesson_ended)

func register_arrival(cabinet_id: String) -> void:
	if not records.has(cabinet_id):
		records[cabinet_id] = []
	var lesson_index: int = ScheduleManager.current_lesson_index
	if lesson_index == -1: return
	# Опоздал, если в кабинете ещё нет отметки о приходе на этот урок
	var arr: Array = records[cabinet_id]
	if arr.size() <= lesson_index:
		arr.resize(lesson_index + 1)
	if arr[lesson_index] == null or String(arr[lesson_index]) == "":
		# Определяем статус: если прошло > половины урока — "late", иначе "arrived"
		var lesson: Dictionary = ScheduleManager.LESSONS[lesson_index]
		var elapsed_min: int = (TimeManager.get_hour() * 60 + TimeManager.get_minute()) - int(lesson["start_hour"]) * 60
		var status: String = "late" if elapsed_min > 90 else "arrived"   # > 1.5 игрового часа = опоздание
		arr[lesson_index] = status
		attendance_updated.emit(cabinet_id, status)
		if status != "skipped":
			consecutive_skips = 0

func _on_lesson_started(index: int, lesson_data: Dictionary) -> void:
	var cab: String = String(lesson_data["cabinet_id"])
	if not records.has(cab): records[cab] = []
	var arr: Array = records[cab]
	if arr.size() <= index: arr.resize(index + 1)
	if arr[index] == null or String(arr[index]) == "":
		# Пока никто не пришёл — статус unknown; при конце урока поставим skipped
		arr[index] = ""

func _on_lesson_ended(index: int) -> void:
	var lesson: Dictionary = ScheduleManager.LESSONS[index]
	var cab: String = String(lesson["cabinet_id"])
	var arr: Array = records.get(cab, [])
	var status: String = String(arr[index]) if index < arr.size() else ""
	if status.is_empty():
		# Никто не пришёл — прогул
		status = "skipped"
		arr[index] = "skipped"
		consecutive_skips += 1
		# Оценка 2 за прогул
		var subject: String = String(lesson["subject"])
		GameManager.school_grades[subject] = 2
		grade_updated.emit(subject, 2)
		if consecutive_skips >= SKIP_LIMIT:
			GameManager.set_flag("expelled", true)
			expelled.emit()
	else:
		# Оценка от 3 (опоздал) до 5 (пришёл)
		var grade: int = 4 if status == "arrived" else 3
		var subject: String = String(lesson["subject"])
		GameManager.school_grades[subject] = grade
		grade_updated.emit(subject, grade)
		if status == "arrived":
			consecutive_skips = 0

func get_status(cabinet_id: String, lesson_index: int) -> String:
	var arr: Array = records.get(cabinet_id, [])
	if lesson_index < 0 or lesson_index >= arr.size(): return ""
	return String(arr[lesson_index])

func to_dict() -> Dictionary:
	return {"records": records.duplicate(true), "consecutive_skips": consecutive_skips}

func from_dict(data: Dictionary) -> void:
	records = (data.get("records", {}) as Dictionary).duplicate(true)
	consecutive_skips = int(data.get("consecutive_skips", 0))
