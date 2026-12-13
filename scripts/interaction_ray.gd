extends RayCast3D
class_name InteractionRay

signal target_changed(target: Interactable)
signal target_lost()

const MAX_DISTANCE: float = 2.5
var current_target: Interactable = null
var prompt_ui: Node = null

func _ready() -> void:
	target_position = Vector3(0, 0, -MAX_DISTANCE)
	collide_with_areas = true
	collide_with_bodies = false
	enabled = true

func _physics_process(_delta: float) -> void:
	var new_target: Interactable = null
	if is_colliding():
		var collider: Object = get_collider()
		if collider is Interactable:
			new_target = collider as Interactable

	if new_target != current_target:
		current_target = new_target
		if current_target != null:
			target_changed.emit(current_target)
			if prompt_ui != null and prompt_ui.has_method("show_prompt"):
				prompt_ui.show_prompt(current_target.prompt_text)
		else:
			target_lost.emit()
			if prompt_ui != null and prompt_ui.has_method("hide_prompt"):
				prompt_ui.hide_prompt()

func try_interact(player: Node3D) -> bool:
	if current_target == null or not current_target.can_interact():
		return false
	current_target.interact(player)
	return true
