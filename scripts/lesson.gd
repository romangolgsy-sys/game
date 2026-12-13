extends Area3D
class_name LessonPoint
## Точка «сесть за парту» в кабинете. Активируется при посадке игрока.
## Регистрирует игрока на уроке, следит за нарушениями (курение),
## и сообщает AttendanceManager.

signal player_seated(player: Node3D)
signal player_stood_up(player: Node3D)
signal smoking_violation(player: Node3D)

## ID кабинета — должен совпадать с расписанием (ScheduleManager.LESSONS[i].cabinet_id).
@export var cabinet_id: String = "math"

var _occupant: Node3D = null
var _is_smoking: bool = false
var _smoke_timer: float = 0.0
const SMOKE_DURATION: float = 30.0

func _ready() -> void:
	add_to_group("lesson_points")

func can_activate(player: Node3D) -> bool:
	if _occupant != null: return false
	# Только на уроке по этому кабинету
	if not ScheduleManager.is_lesson_time(): return false
	var lesson: Dictionary = ScheduleManager.get_current_lesson()
	if String(lesson.get("cabinet_id", "")) != cabinet_id: return false
	return true

func seat(player: Node3D) -> void:
	if player == null or _occupant != null: return
	_occupant = player
	player_seated.emit(player)
	if player.has_method("set_movement_enabled"):
		player.set_movement_enabled(false)
	# Регистрируем посещение
	var att := get_node_or_null("/root/Attendance")
	if att != null and att.has_method("register_arrival"):
		att.register_arrival(cabinet_id)

func stand_up() -> void:
	if _occupant == null: return
	var p: Node3D = _occupant
	_occupant = null
	_is_smoking = false
	_smoke_timer = 0.0
	if p.has_method("set_movement_enabled"):
		p.set_movement_enabled(true)
	player_stood_up.emit(p)

func _process(delta: float) -> void:
	if not _is_smoking: return
	_smoke_timer -= delta
	if _smoke_timer <= 0.0:
		_is_smoking = false
		_check_teacher_violation()

# Вызывается игроком по кнопке interact (см. player.gd).
func start_smoking() -> void:
	if _occupant == null: return
	_is_smoking = true
	_smoke_timer = SMOKE_DURATION

## Проверка: есть ли учитель в радиусе 5 м и смотрит ли в сторону игрока.
func _check_teacher_violation() -> void:
	if _occupant == null: return
	var player_pos: Vector3 = _occupant.global_position
	for node in get_tree().get_nodes_in_group("teachers"):
		var t: Node3D = node as Node3D
		if t == null: continue
		if t.global_position.distance_to(player_pos) > 5.0: continue
		# Смотрит ли учитель в сторону игрока — dot product направления
		var to_player: Vector3 = (player_pos - t.global_position).normalized()
		var forward: Vector3 = -t.global_transform.basis.z
		if forward.dot(to_player) > 0.3:   # ~72° конус обзора
			smoking_violation.emit(_occupant)
			return
