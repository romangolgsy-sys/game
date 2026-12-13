extends Node
## GameManager — глобальное состояние игрока и мира.

signal money_changed(new_value: int)
signal reputation_changed(new_value: int)
signal world_flag_changed(flag_name: String, value: Variant)
signal inventory_changed(item_id: String, added: bool)

const START_MONEY: int = 100
const START_REPUTATION: int = 0
const MIN_MONEY: int = 0
const MAX_REPUTATION: int = 100
const MIN_REPUTATION: int = -100

var money: int = START_MONEY
var reputation: int = START_REPUTATION
var world_flags: Dictionary = {}

# --- ИНВЕНТАРЬ ---
var inventory: Array[String] = []

# --- ШКОЛА (ШАГ 5) ---
var school_grades: Dictionary = {}

var current_room_code: String = "story"
var current_mode: String = "story"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

# --- Деньги ---
func add_money(amount: int) -> void:
	money = max(MIN_MONEY, money + amount)
	money_changed.emit(money)

func spend_money(amount: int) -> bool:
	if amount <= 0 or money < amount:
		return false
	money -= amount
	money_changed.emit(money)
	return true

func set_money(value: int) -> void:
	money = max(MIN_MONEY, value)
	money_changed.emit(money)

# --- Репутация ---
func add_reputation(amount: int) -> void:
	reputation = clampi(reputation + amount, MIN_REPUTATION, MAX_REPUTATION)
	reputation_changed.emit(reputation)

func set_reputation(value: int) -> void:
	reputation = clampi(value, MIN_REPUTATION, MAX_REPUTATION)
	reputation_changed.emit(reputation)

# --- Флаги мира ---
func set_flag(flag_name: String, value: Variant = true) -> void:
	world_flags[flag_name] = value
	world_flag_changed.emit(flag_name, value)

func get_flag(flag_name: String, default: Variant = false) -> Variant:
	return world_flags.get(flag_name, default)

func has_flag(flag_name: String) -> bool:
	return world_flags.has(flag_name)

# --- ИНВЕНТАРЬ ---
func add_item(id: String) -> void:
	if id.is_empty():
		return
	if not inventory.has(id):
		inventory.append(id)
		inventory_changed.emit(id, true)

func has_item(id: String) -> bool:
	return inventory.has(id)

func remove_item(id: String) -> bool:
	var idx: int = inventory.find(id)
	if idx != -1:
		inventory.remove_at(idx)
		inventory_changed.emit(id, false)
		return true
	return false

# --- Сериализация ---
func to_dict() -> Dictionary:
	return {
		"money": money,
		"reputation": reputation,
		"world_flags": world_flags.duplicate(true),
		"inventory": inventory.duplicate(),
		"school_grades": school_grades.duplicate(true), # Оценки для Шага 5
		"current_room_code": current_room_code,
		"current_mode": current_mode,
	}

func from_dict(data: Dictionary) -> void:
	set_money(int(data.get("money", START_MONEY)))
	set_reputation(int(data.get("reputation", START_REPUTATION)))
	world_flags = (data.get("world_flags", {}) as Dictionary).duplicate(true)
	
	# Загрузка оценок (Шаг 5)
	school_grades = (data.get("school_grades", {}) as Dictionary).duplicate(true)
	
	# Загрузка инвентаря
	inventory.clear()
	var loaded_inv: Array = data.get("inventory", [])
	for item in loaded_inv:
		inventory.append(String(item))
		
	current_room_code = String(data.get("current_room_code", "story"))
	current_mode = String(data.get("current_mode", "story"))

func reset() -> void:
	money = START_MONEY
	reputation = START_REPUTATION
	world_flags.clear()
	inventory.clear()
	school_grades.clear() # Очистка оценок при новой игре
	current_room_code = "story"
	current_mode = "story"
	money_changed.emit(money)
	reputation_changed.emit(reputation)
