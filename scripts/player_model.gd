extends Node3D

# Привязывается к узлу Model в player.tscn.
# Подключает модель школьника и анимации.

@onready var anim: AnimationPlayer = $AnimationPlayer
@onready var body: CharacterBody3D = get_parent()

const ANIM_IDLE := "idle"
const ANIM_WALK := "walk"
const ANIM_RUN := "run"
const ANIM_JUMP := "jump"

var _current: String = ANIM_IDLE

func _ready() -> void:
	if anim and anim.has_animation(ANIM_IDLE):
		anim.play(ANIM_IDLE)

func _process(_delta: float) -> void:
	if not anim:
		return
	var speed := Vector2(body.velocity.x, body.velocity.z).length()
	var target := ANIM_IDLE
	if not body.is_on_floor():
		target = ANIM_JUMP
	elif speed > 0.1:
		target = ANIM_RUN if body.is_running() else ANIM_WALK
	_play(target)

func _play(name: String) -> void:
	if name == _current:
		return
	if anim.has_animation(name):
		anim.play(name)
		_current = name
