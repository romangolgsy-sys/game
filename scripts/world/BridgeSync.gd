extends Node3D

# Состояние моста (синхронизируется)
var current_state = 0 # 0 - Закрыт, 1 - Открывается, 2 - Открыт, 3 - Закрывается

@onready var animation_player = $AnimationPlayer

func _ready():
	# Если мы не хост, мы не управляем мостом, а только принимаем данные
	if not NetworkManager.is_host:
		set_process(false)

func _process(delta):
	# Логика хоста (таймеры)
	if NetworkManager.is_host:
		# Тут таймер для открытия (как в BridgeManager)
		pass

# Хост вызывает это, когда мост меняет состояние
func set_bridge_state(new_state: int):
	if not NetworkManager.is_host: return
	current_state = new_state
	_apply_state.rpc(current_state)

# Все клиенты применяют состояние
@rpc("authority", "call_local", "reliable")
func _apply_state(state: int):
	current_state = state
	match state:
		1: # Открывается
			if animation_player: animation_player.play("open_bridge")
		2: # Открыт
			pass # Анимация на паузе
		3: # Закрывается
			if animation_player: animation_player.play_backwards("open_bridge")
		0: # Закрыт
			pass
