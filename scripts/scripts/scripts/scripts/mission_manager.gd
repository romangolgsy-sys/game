extends Node
## MissionManager — реестр миссий и их состояние.

signal mission_added(mission_id: String)
signal mission_state_changed(mission_id: String, state: String)
signal mission_progress(mission_id: String, current: int, total: int)
signal mission_completed(mission_id: String)

const STATE_LOCKED: String = "locked"
const STATE_AVAILABLE: String = "available"
const STATE_ACTIVE: String = "active"
const STATE_COMPLETED: String = "completed"
const STATE_FAILED: String = "failed"

var missions: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

func add_mission(mission_id: String, title: String, total_progress: int = 0, state: String = STATE_AVAILABLE) -> void:
	missions[mission_id] = {
		"title": title,
		"state": state,
		"progress": 0,
		"total": max(0, total_progress),
	}
	mission_added.emit(mission_id)

func has_mission(mission_id: String) -> bool:
	return missions.has(mission_id)

func get_mission(mission_id: String) -> Dictionary:
	return missions.get(mission_id, {}).duplicate(true)

func get_state(mission_id: String) -> String:
	if not missions.has(mission_id): return STATE_LOCKED
	return String(missions[mission_id]["state"])

func set_mission_state(mission_id: String, state: String) -> void:
	if not missions.has(mission_id): return
	missions[mission_id]["state"] = state
	mission_state_changed.emit(mission_id, state)
	if state == STATE_COMPLETED:
		mission_completed.emit(mission_id)

func advance_progress(mission_id: String, amount: int = 1) -> void:
	if not missions.has(mission_id): return
	var m: Dictionary = missions[mission_id]
	if String(m["state"]) != STATE_ACTIVE: return
	var total: int = int(m["total"])
	var progress: int = int(m["progress"]) + amount
	if total > 0: progress = mini(progress, total)
	m["progress"] = progress
	mission_progress.emit(mission_id, progress, total)
	if total > 0 and progress >= total:
		set_mission_state(mission_id, STATE_COMPLETED)

func to_dict() -> Dictionary:
	return {"missions": missions.duplicate(true)}

func from_dict(data: Dictionary) -> void:
	missions = (data.get("missions", {}) as Dictionary).duplicate(true)

func reset() -> void:
	missions.clear()
