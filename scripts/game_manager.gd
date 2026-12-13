extends Node
## GameManager — глобальное состояние игрока и мира.

signal money_changed(new_value: int)
signal reputation_changed(new_value: int)
signal world_flag_changed(flag_name: String, value: Variant)

const START_MONEY: int = 100
const START_REPUTATION: int = 0
const MIN_MONEY: int = 0
const MAX_REPUTATION: int = 100
const MIN_REPUTATION: int = -100

var money: int = START_MONEY
var reputation: int = START_REPUTATION
var world_flags: Dictionary = {}
var current_room_code: String = "story"
var current_mode: String = "story"

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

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

func add_reputation(amount: int) -> void:
	reputation = clampi(reputation + amount, MIN_REPUTATION, MAX_REPUTATION)
	reputation_changed.emit(reputation)

func set_reputation(value: int) -> void:
	reputation = clampi(value, MIN_REPUTATION, MAX_REPUTATION)
	reputation_changed.emit(reputation)

func set_flag(flag_name: String, value: Variant = true) -> void:
	world_flags[flag_name] = value
	world_flag_changed.emit(flag_name, value)

func get_flag(flag_name: String, default: Variant = false) -> Variant:
	return world_flags.get(flag_name, default)

func has_flag(flag_name: String) -> bool:
	return world_flags.has(flag_name)

func to_dict() -> Dictionary:
	return {
		"money": money,
		"reputation": reputation,
		"world_flags": world_flags.duplicate(true),
		"current_room_code": current_room_code,
		"current_mode": current_mode,
	}

func from_dict(data: Dictionary) -> void:
	set_money(int(data.get("money", START_MONEY)))
	set_reputation(int(data.get("reputation", START_REPUTATION)))
	world_flags = (data.get("world_flags", {}) as Dictionary).duplicate(true)
	current_room_code = String(data.get("current_room_code", "story"))
	current_mode = String(data.get("current_mode", "story"))

func reset() -> void:
	money = START_MONEY
	reputation = START_REPUTATION
	world_flags.clear()
	current_room_code = "story"
	current_mode = "story"
	money_changed.emit(money)
	reputation_changed.emit(reputation)
