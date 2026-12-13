extends Node

const SAVE_DIR = "user://saves/"

func _ready():
	DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func save_room(room_code: String, data: Dictionary):
	var path = SAVE_DIR + "room_" + room_code + ".json"
	var file = FileAccess.open(path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))
		file.close()
		print("[Save] Прогресс комнаты ", room_code, " сохранен.")

func load_room(room_code: String) -> Dictionary:
	var path = SAVE_DIR + "room_" + room_code + ".json"
	if FileAccess.file_exists(path):
		var file = FileAccess.open(path, FileAccess.READ)
		var data = JSON.parse_string(file.get_as_text())
		file.close()
		return data
	return {}

func delete_room_save(room_code: String):
	var path = SAVE_DIR + "room_" + room_code + ".json"
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)
		print("[Save] Сейв комнаты ", room_code, " удален.")
