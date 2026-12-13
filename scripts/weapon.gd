extends Node3D

signal fired
signal reloaded

@export var data: WeaponData
@export var muzzle: Node3D

var ammo: int = 0
var _cooldown: float = 0.0
var _reloading: bool = false

func _ready() -> void:
	if data:
		ammo = data.ammo_max

func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown -= delta

func try_fire(from: Vector3, dir: Vector3) -> bool:
	if _reloading or _cooldown > 0.0 or ammo <= 0:
		return false
	ammo -= 1
	_cooldown = data.fire_rate
	var spread_dir := dir + Vector3(
		randf_range(-data.spread, data.spread),
		randf_range(-data.spread, data.spread),
		randf_range(-data.spread, data.spread)
	).normalized()
	_cast_shot(from, spread_dir)
	fired.emit()
	return true

func reload() -> void:
	if _reloading or ammo == data.ammo_max:
		return
	_reloading = true
	await get_tree().create_timer(data.reload_time).timeout
	ammo = data.ammo_max
	_reloading = false
	reloaded.emit()

func _cast_shot(from: Vector3, dir: Vector3) -> void:
	var space := get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(from, from + dir * data.range_meters)
	query.collision_mask = 4
	var hit := space.intersect_ray(query)
	if hit.is_empty():
		return
	var target = hit.collider
	if target and target.has_method("take_hit"):
		target.take_hit(data.damage, hit.position, dir)
