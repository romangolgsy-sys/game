[gd_scene load_steps=7 format=3 uid="uid://bplayer123456"]

[ext_resource type="Script" path="res://scripts/player.gd" id="1_player"]
[ext_resource type="Script" path="res://scripts/player_model.gd" id="2_model"]
[ext_resource type="PackedScene" path="res://assets/models/player/player.fbx" id="3_model"]

[sub_resource type="CapsuleShape3D" id="CapsuleShape3D_1"]
radius = 0.4
height = 1.7

[node name="Player" type="CharacterBody3D"]
collision_layer = 1
collision_mask = 1
script = ExtResource("1_player")

[node name="CollisionShape3D" type="CollisionShape3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0.85, 0)
shape = SubResource("CapsuleShape3D_1")

[node name="Model" type="Node3D" parent="."]
script = ExtResource("2_model")

[node name="PlayerModel" parent="Model" instance=ExtResource("3_model")]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0)

[node name="CameraRig" type="Node3D" parent="."]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0, 1.6, 0)

[node name="SpringArm3D" type="SpringArm3D" parent="CameraRig"]
transform = Transform3D(1, 0, 0, 0, 1, 0, 0, 0, 1, 0.5, 0, 0)
spring_length = 3.5
collision_mask = 1
margin = 0.2

[node name="Camera3D" type="Camera3D" parent="CameraRig/SpringArm3D"]
current = true
fov = 75.0

[node name="InteractionRay" type="RayCast3D" parent="CameraRig/SpringArm3D/Camera3D"]
target_position = Vector3(0, 0, -2.5)
collision_mask = 2
collide_with_areas = true
collide_with_bodies = false
extends Node3D
## Временный скрипт: просто ищет AnimationPlayer и запускает idle.

func _ready() -> void:
 # Ищем AnimationPlayer во вложенных узлах (внутри модели)
 var anim_player := find_child("AnimationPlayer", true, false) as AnimationPlayer
 if anim_player != null:
  # Пытаемся запустить анимацию Idle
  if anim_player.has_animation("idle"):
   anim_player.play("idle")
  elif anim_player.has_animation("Idle"):
   anim_player.play("Idle")
  elif anim_player.has_animation("mixamo.com"):
   anim_player.play("mixamo.com") 
  else:
   print("Доступные анимации: ", anim_player.get_animation_list())
