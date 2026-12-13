extends Node3D

signal body_part_hit(part: String, damage: float)

@export var part: String = "torso"  # head / torso / arm_l / arm_r / leg_l / leg_r

var damage_multiplier: Dictionary = {
	"head": 3.0,
	"torso": 1.0,
	"arm_l": 0.5,
	"arm_r": 0.5,
	"leg_l": 0.6,
	"leg_r": 0.6
}

func take_hit(damage: float, pos: Vector3, dir: Vector3) -> void:
	var mult: float = damage_multiplier.get(part, 1.0)
	var final_dmg := damage * mult
	body_part_hit.emit(part, final_dmg)
	var owner_npc = get_parent()
	if owner_npc and owner_npc.has_method("apply_damage"):
		owner_npc.apply_damage(final_dmg, part, pos)
