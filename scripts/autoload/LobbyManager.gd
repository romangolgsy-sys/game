extends Node

var active_rooms = {} # { "ABC123": {"host_ip": "127.0.0.1", "players": []} }

# Генерация случайного 6-значного кода (буквы + цифры)
func generate_code() -> String:
	var chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	var code = ""
	for i in range(6):
		code += chars[randi() % chars.length()]
	return code

# Создание комнаты
func create_room() -> String:
	var code = generate_code()
	while active_rooms.has(code): # Защита от совпадений
		code = generate_code()
		
	active_rooms[code] = {"host_ip": "127.0.0.1", "players": []}
	print("[Lobby] Комната создана: ", code)
	return code

# Проверка кода при входе
func join_room(code: String) -> bool:
	if active_rooms.has(code):
		print("[Lobby] Подключение к комнате: ", code)
		return true
	else:
		print("[Lobby] Комната не найдена!")
		return false
