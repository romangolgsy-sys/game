extends Node
# Простой менеджер времени
var time_of_day: float = 12.0 # 12:00
func _process(delta):
	time_of_day += delta * 0.1
	if time_of_day >= 24.0:
		time_of_day = 0.0
