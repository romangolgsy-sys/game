extends Node3D

@export var ground_scene: PackedScene
@export var building_scene: PackedScene

# 10 районов (вшиты прямо в код)
var districts = [
	{"name": "Даунтаун", "type": "business", "pos": Vector3(0, 0, 0)},
	{"name": "Промзона", "type": "industrial", "pos": Vector3(200, 0, 0)},
	{"name": "Спальник", "type": "residential", "pos": Vector3(-200, 0, 0)},
	{"name": "Портовый", "type": "port", "pos": Vector3(0, 0, 200)},
	{"name": "Аэропорт", "type": "airport", "pos": Vector3(0, 0, -300)},
	{"name": "Красный квартал", "type": "club", "pos": Vector3(150, 0, 150)},
	{"name": "Казино", "type": "casino", "pos": Vector3(-150, 0, 150)},
	{"name": "Парк", "type": "nature", "pos": Vector3(300, 0, -150)},
	{"name": "Трущобы", "type": "slums", "pos": Vector3(-300, 0, -150)},
	{"name": "Набережная", "type": "waterfront", "pos": Vector3(0, 0, 400)}
]

func _ready():
	print("[IslandGenerator] Генерация Второго острова...")
	_spawn_districts()

func _spawn_districts():
	for d in districts:
		var district_node = Node3D.new()
		district_node.name = d["name"]
		district_node.position = d["pos"]
		add_child(district_node)
		
		# Спавним землю под район
		if ground_scene:
			var ground = ground_scene.instantiate()
			district_node.add_child(ground)
		
		# Спавним 10 зданий на район
		if building_scene:
			for i in range(10):
				var b = building_scene.instantiate()
				b.position = Vector3(randf_range(-50, 50), 0, randf_range(-50, 50))
				district_node.add_child(b)
				
		# Спавним спец-объекты
		_spawn_special_objects(district_node, d["type"])

func _spawn_special_objects(parent_node: Node3D, type: String):
	match type:
		"airport":
			var airport = preload("res://scenes/locations/Airport.tscn").instantiate()
			parent_node.add_child(airport)
		"casino":
			var casino = preload("res://scenes/locations/Casino.tscn").instantiate()
			parent_node.add_child(casino)
		"club":
			var club = preload("res://scenes/locations/Club.tscn").instantiate()
			parent_node.add_child(club)
