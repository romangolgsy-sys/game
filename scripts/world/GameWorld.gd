extends Node3D

const PLAYER_SCENE = preload("res://scenes/player/Player.tscn")
var players = {}

func _ready():
	if NetworkManager.is_host:
		# Хост спавнит себя
		_spawn_player(multiplayer.get_unique_id())
		
	# Подключаем сигналы
	NetworkManager.player_connected.connect(_on_player_connected)
	NetworkManager.player_disconnected.connect(_on_player_disconnected)

func _spawn_player(id: int):
	if players.has(id): return
	
	var player = PLAYER_SCENE.instantiate()
	player.name = str(id)
	player.set_multiplayer_authority(id)
	
	# Спавн в случайной точке или на точке спавна
	player.position = Vector3(randf_range(-5, 5), 2, randf_range(-5, 5))
	
	add_child(player)
	players[id] = player
	
	# Настраиваем камеру (чтобы каждый видел только себя)
	if id == multiplayer.get_unique_id():
		player.setup_camera()

func _on_player_connected(id):
	# Хост спавнит нового игрока у себя
	if NetworkManager.is_host:
		_spawn_player(id)
		# Отправляем новому игроку список всех, кто уже в игре
		_sync_existing_players.rpc_id(id, players.keys())

func _on_player_disconnected(id):
	if players.has(id):
		players[id].queue_free()
		players.erase(id)

@rpc("any_peer", "reliable")
func _sync_existing_players(existing_ids: Array):
	# Клиент получает список игроков и спавнит их у себя
	for id in existing_ids:
		if id != multiplayer.get_unique_id():
			_spawn_player(id)
