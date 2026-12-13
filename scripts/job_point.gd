extends Area3D

@export var job_id: String = "courier"
@export var prompt: String = "Работать"

func interact(player: Node) -> void:
	if EconomyManager.can_do_job(job_id):
		EconomyManager.do_job(job_id)
	else:
		var left := EconomyManager.get_cooldown_left(job_id)
		print("Подожди ещё %.0f сек" % left)
