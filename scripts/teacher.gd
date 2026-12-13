extends NPC
class_name Teacher
## Учитель. Наследует NPC, но смотрит по сторонам и реагирует на нарушения.

signal violation_caught(player: Node3D)

## Дополнительный поворот головы (в градусах) для сканирования взглядом.
@export var scan_angle_deg: float = 40.0
@export var scan_period: float = 4.0

var _scan_dir: float = 1.0
var _scan_timer: float = 0.0

func _ready() -> void:
	super._ready()
	add_to_group("teachers")
	# Подписываемся на нарушения в кабинете
	await get_tree().process_frame
	for lp in get_tree().get_nodes_in_group("lesson_points"):
		if lp.has_signal("smoking_violation"):
			lp.smoking_violation.connect(_on_smoking_violation)

func _physics_process(delta: float) -> void:
	super._physics_process(delta)
	# Сканирование взглядом (только когда не ходит по маршруту или на месте)
	_scan_timer += delta
	if _scan_timer >= scan_period:
		_scan_timer = 0.0
		_scan_dir = -_scan_dir
	if state == State.IDLE or state == State.TALKING:
		rotation.y += _scan_dir * deg_to_rad(scan_angle_deg) * delta

func _on_smoking_violation(player: Node3D) -> void:
	# Реагируем — сообщаем директору
	violation_caught.emit(player)
	var director := get_tree().get_first_node_in_group("director") as Node
	if director != null and director.has_method("report_violation"):
		director.report_violation(player, "smoking_in_class")
