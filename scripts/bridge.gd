extends Node3D

signal state_changed(new_state: int)

enum State { CLOSED, OPENING, OPEN, CLOSING }

@export var open_duration: float = 300.0
@export var anim_duration: float = 30.0
@export var schedule_interval: float = 600.0
@export var leaf_left: Node3D
@export var leaf_right: Node3D
@export var closed_angle: float = 0.0
@export var open_angle: float = 75.0

var state: State = State.CLOSED
var timer: float = 0.0
var _anim_t: float = 0.0

func _ready() -> void:
	_set_leaves_angle(closed_angle)

func _process(delta: float) -> void:
	timer += delta
	match state:
		State.CLOSED:
			if timer >= schedule_interval:
				_start_opening()
		State.OPENING:
			_anim_t += delta
			var t := clamp(_anim_t / anim_duration, 0.0, 1.0)
			_set_leaves_angle(lerp(closed_angle, open_angle, t))
			if t >= 1.0:
				state = State.OPEN
				timer = 0.0
				state_changed.emit(state)
		State.OPEN:
			if timer >= open_duration:
				_start_closing()
		State.CLOSING:
			_anim_t += delta
			var t := clamp(_anim_t / anim_duration, 0.0, 1.0)
			_set_leaves_angle(lerp(open_angle, closed_angle, t))
			if t >= 1.0:
				state = State.CLOSED
				timer = 0.0
				state_changed.emit(state)

func _start_opening() -> void:
	state = State.OPENING
	_anim_t = 0.0
	timer = 0.0
	state_changed.emit(state)
	_sync_state(state)

func _start_closing() -> void:
	state = State.CLOSING
	_anim_t = 0.0
	timer = 0.0
	state_changed.emit(state)
	_sync_state(state)

func _set_leaves_angle(deg: float) -> void:
	var rad := deg_to_rad(deg)
	if leaf_left:
		leaf_left.rotation.z = rad
	if leaf_right:
		leaf_right.rotation.z = -rad

func _sync_state(s: int) -> void:
	if multiplayer.has_multiplayer_peer() and multiplayer.is_server():
		rpc("_remote_state", s)

@rpc("authority", "call_local", "reliable")
func _remote_state(s: int) -> void:
	if s == State.OPENING:
		_start_opening()
	elif s == State.CLOSING:
		_start_closing()

func is_passable() -> bool:
	return state == State.CLOSED

func get_eta() -> float:
	match state:
		State.OPENING: return anim_duration - _anim_t
		State.OPEN: return open_duration + anim_duration
		State.CLOSING: return anim_duration - _anim_t
	return 0.0
