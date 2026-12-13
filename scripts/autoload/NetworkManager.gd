extends Node

const PORT = 7777
const MAX_PLAYERS = 4

var is_host = false
var current_room_code = ""
var players_in_room = {}

signal player_connected(peer_id)
signal player_disconnected(peer_id)

func _ready():
	multiplayer.peer_connected.connect(_on_peer_connected)
	multiplayer.peer_disconnected.connect(_on_peer_disconnected)
	multiplayer.connected_to_server.connect(_on_connected_to_server)
	multiplayer.connection_failed.connect(_on_connection_failed)
	multiplayer.server_disconnected.connect(_on_server_disconnected)

# --- СОЗДАНИЕ КОМНАТЫ ---
func host_game():
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_server(PORT, MAX_PLAYERS)
	if error != OK:
		print("Ошибка создания сервера: ", error)
		return
		
	multiplayer.multiplayer_peer = peer
	is_host = true
	current_room_code = _generate_room_code()
	print("Комната создана. Код: ", current_room_code)
	
	# Загрузка сцены игры (или ожидание в лобби)
	# get_tree().change_scene_to_file("res://scenes/world/GameWorld.tscn")

# --- ПОДКЛЮЧЕНИЕ К КОМНАТЕ ---
func join_game(ip_address: String):
	var peer = ENetMultiplayerPeer.new()
	var error = peer.create_client(ip_address, PORT)
	if error != OK:
		print("Ошибка подключения: ", error)
		return
		
	multiplayer.multiplayer_peer = peer
	is_host = false
	print("Подключение к ", ip_address, "...")

func _generate_room_code() -> String:
	var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	var code = ""
	for i in range(6):
		code += chars[randi() % chars.length()]
	return code

# --- СИГНАЛЫ СЕТИ ---
func _on_peer_connected(id):
	print("Игрок подключился: ", id)
	player_connected.emit(id)

func _on_peer_disconnected(id):
	print("Игрок отключился: ", id)
	player_disconnected.emit(id)
	players_in_room.erase(id)

func _on_connected_to_server():
	print("Успешно подключено к серверу!")
	# Отправляем свой ник или данные на сервер
	_register_player.rpc_id(1, "Player_" + str(multiplayer.get_unique_id()))

func _on_connection_failed():
	print("Не удалось подключиться к серверу.")

func _on_server_disconnected():
	print("Сервер закрыт.")

# --- РЕГИСТРАЦИЯ ИГРОКА (RPC) ---
@rpc("any_peer", "reliable")
func _register_player(player_name: String):
	if not is_host: return
	var id = multiplayer.get_remote_sender_id()
	players_in_room[id] = player_name
	print("Игрок зарегистрирован: ", player_name, " (ID: ", id, ")")
