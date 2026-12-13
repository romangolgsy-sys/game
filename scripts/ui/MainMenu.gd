extends Control

@onready var ip_input = $VBoxContainer/IPInput
@onready var room_code_input = $VBoxContainer/RoomCodeInput
@onready var status_label = $VBoxContainer/StatusLabel

func _on_host_pressed():
	NetworkManager.host_game()
	status_label.text = "Комната создана. Код: " + NetworkManager.current_room_code
	# get_tree().change_scene_to_file("res://scenes/world/GameWorld.tscn")

func _on_join_pressed():
	# В реальной игре тут нужно превращать 6-символьный код в IP 
	# (через сервер лобби). Пока вводим IP напрямую.
	var ip = ip_input.text
	if ip == "": ip = "127.0.0.1"
	NetworkManager.join_game(ip)
	status_label.text = "Подключение к " + ip + "..."
	# get_tree().change_scene_to_file("res://scenes/world/GameWorld.tscn")
