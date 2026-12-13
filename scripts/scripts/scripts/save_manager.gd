extends Node
## SaveManager — сохранение/загрузка в JSON. Отдельный файл на комнату.

signal save_completed(room_code: String)
signal load_completed(room_code: String, success: bool)

const SAVE_DIR: String = "user://saves"
const SAVE_VERSION: int = 1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_dir()

func _ensure_dir() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func _path_for(room_code: String) -> String:
	var safe: String = room_code.strip_edges()
	if safe.is_empty():
		safe = "story"
	safe = safe.replace("/", "_").replace("\\", "_").replace("..", "_")
	return "%s/%s.json" % [SAVE_DIR, safe]

func has_save(room_code: String) -> bool:
	return FileAccess.file_exists(_path_for(room_code))

func save_game(room_code: String = "") -> bool:
	_ensure_dir()
	var code: String = room_code if not room_code.is_empty() else GameManager.current_room_code
	var data: Dictionary = {
		"version": SAVE_VERSION,
		"saved_at_unix": int(Time.get_unix_time_from_system()),
		"game": GameManager.to_dict(),
		"time": TimeManager.to_dict(),
		"missions": MissionManager.to_dict(),
	}
	var path: String = _path_for(code)
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_error("SaveManager: не удалось открыть %s" % path)
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	save_completed.emit(code)
	return true

func load_game(room_code: String = "") -> bool:
	var code: String = room_code if not room_code.is_empty() else GameManager.current_room_code
	var path: String = _path_for(code)
	if not FileAccess.file_exists(path):
		load_completed.emit(code, false)
		return false
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		load_completed.emit(code, false)
		return false
	var text: String = f.get_as_text()
	f.close()
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		load_completed.emit(code, false)
		return false
	var data: Dictionary = parsed
	if data.has("game"): GameManager.from_dict(data["game"])
	if data.has("time"): TimeManager.from_dict(data["time"])
	if data.has("missions"): MissionManager.from_dict(data["missions"])
	load_completed.emit(code, true)
	return true

func delete_save(room_code: String) -> void:
	var path: String = _path_for(room_code)
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)

func list_saves() -> PackedStringArray:
	var result: PackedStringArray = []
	if not DirAccess.dir_exists_absolute(SAVE_DIR): return result
	var dir: DirAccess = DirAccess.open(SAVE_DIR)
	if dir == null: return result
	dir.list_dir_begin()
	var name: String = dir.get_next()
	while name != "":
		if not dir.current_is_dir() and name.ends_with(".json"):
			result.append(name.get_basename())
		name = dir.get_next()
	dir.list_dir_end()
	return result
