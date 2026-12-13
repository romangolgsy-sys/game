extends Node3D

@export var weapon: Node3D
@export var camera: Camera3D

var current_ammo_ui_label: Label

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("fire"):
		_fire()
	if event.is_action_pressed("reload"):
		if weapon:
			weapon.reload()

func _fire() -> void:
	if not weapon or not camera:
		return
	var from := camera.global_position
	var dir := -camera.global_transform.basis.z
	weapon.try_fire(from, dir)
