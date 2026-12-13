extends CanvasLayer
## UI расписания и звонков.

@onready var schedule_label: Label = $Top/InfoLabel
@onready var bell_popup: Label = $BellPopup

func _ready() -> void:
	ScheduleManager.bell_rung.connect(_on_bell)
	ScheduleManager.schedule_state_changed.connect(_refresh)
	TimeManager.time_updated.connect(_on_time)
	_refresh()

func _on_time(_h: int, _m: int) -> void:
	_refresh()

func _refresh() -> void:
	var phase: String = ScheduleManager.get_phase_name()
	var lesson: Dictionary = ScheduleManager.get_current_lesson()
	var subject: String = String(lesson.get("subject", ""))
	var info: String = "%s | %s" % [TimeManager.get_time_string(), phase]
	if not subject.is_empty() and ScheduleManager.is_lesson_time():
		info += " | %s (до %02d:00)" % [subject, int(lesson["end_hour"])]
	schedule_label.text = info

func _on_bell(kind: String) -> void:
	bell_popup.text = "🔔 Звонок: %s" % ("на урок" if kind == "start" else "с урока")
	bell_popup.modulate.a = 1.0
	var tw: Tween = create_tween()
	tw.tween_interval(1.5)
	tw.tween_property(bell_popup, "modulate:a", 0.0, 0.5)
