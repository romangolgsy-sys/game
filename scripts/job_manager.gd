extends Node

signal job_started(id: String)
signal job_finished(id: String, pay: int)

const JOBS := {
	"courier": {"name": "Курьер", "pay": 15, "time": 120.0},
	"loader": {"name": "Грузчик", "pay": 25, "time": 180.0},
	"cashier": {"name": "Кассир", "pay": 20, "time": 150.0}
}

var active_job: String = ""
var _timer: float = 0.0

func start_job(id: String) -> bool:
	if not JOBS.has(id) or active_job != "":
		return false
	active_job = id
	_timer = JOBS[id]["time"]
	job_started.emit(id)
	return true

func _process(delta: float) -> void:
	if active_job == "":
		return
	_timer -= delta
	if _timer <= 0.0:
		_finish_job()

func _finish_job() -> void:
	var pay: int = JOBS[active_job]["pay"]
	EconomyManager.add_money(pay)
	job_finished.emit(active_job, pay)
	active_job = ""
	_timer = 0.0

func cancel_job() -> void:
	active_job = ""
	_timer = 0.0
