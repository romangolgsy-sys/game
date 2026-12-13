extends Interactable

@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var static_body: StaticBody3D = $StaticBody3D
@export var is_open: bool = false

func _ready() -> void:
	_apply_collision_state()

func interact(player: Node3D) -> void:
	super.interact(player)
	is_open = not is_open
	_apply_collision_state()
	if animation_player.has_animation("open") and is_open:
		animation_player.play("open")
	elif animation_player.has_animation("close") and not is_open:
		animation_player.play("close")

func _apply_collision_state() -> void:
	if is_open:
		static_body.collision_layer = 0
		prompt_text = "Закрыть дверь"
	else:
		static_body.collision_layer = 1
		prompt_text = "Открыть дверь"
