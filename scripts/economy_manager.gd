extends Node

signal money_changed(amount: int)
signal job_completed(job_id: String, payout: int)
signal business_income(business_id: String, amount: int)

var jobs: Dictionary = {}
var businesses: Dictionary = {}

const BUSINESS_TICK := 300.0

func _ready() -> void:
	_register_jobs()
	_register_businesses()
	set_process(true)

func _register_jobs() -> void:
	jobs["courier"] = {"name": "Курьер", "payout": 50, "cooldown": 60.0, "last_done": -999.0}
	jobs["loader"] = {"name": "Грузчик", "payout": 80, "cooldown": 90.0, "last_done": -999.0}
	jobs["cashier"] = {"name": "Кассир", "payout": 60, "cooldown": 60.0, "last_done": -999.0}

func _register_businesses() -> void:
	businesses["it_company"] = {"name": "IT-компания", "income": 200, "interval": 300.0, "last_tick": 0.0}
	businesses["shop"] = {"name": "Магазин", "income": 100, "interval": 300.0, "last_tick": 0.0}

func _process(delta: float) -> void:
	for id in businesses:
		var b: Dictionary = businesses[id]
		b["last_tick"] += delta
		if b["last_tick"] >= b["interval"]:
			b["last_tick"] = 0.0
			GameManager.add_money(b["income"])
			business_income.emit(id, b["income"])
			money_changed.emit(GameManager.money)

func do_job(job_id: String) -> bool:
	if not jobs.has(job_id):
		return false
	var job: Dictionary = jobs[job_id]
	var now := Time.get_ticks_msec() / 1000.0
	if now - job["last_done"] < job["cooldown"]:
		return false
	job["last_done"] = now
	GameManager.add_money(job["payout"])
	job_completed.emit(job_id, job["payout"])
	money_changed.emit(GameManager.money)
	return true

func can_do_job(job_id: String) -> bool:
	if not jobs.has(job_id):
		return false
	var now := Time.get_ticks_msec() / 1000.0
	return now - jobs[job_id]["last_done"] >= jobs[job_id]["cooldown"]

func get_cooldown_left(job_id: String) -> float:
	if not jobs.has(job_id):
		return 0.0
	var now := Time.get_ticks_msec() / 1000.0
	var left: float = jobs[job_id]["cooldown"] - (now - jobs[job_id]["last_done"])
	return max(0.0, left)

func buy_business(business_id: String, price: int) -> bool:
	if businesses.has(business_id):
		return false
	if not GameManager.spend_money(price):
		return false
	businesses[business_id] = {"name": business_id, "income": 200, "interval": 300.0, "last_tick": 0.0}
	return true
