extends Control

@onready var play_btn = $VBoxContainer/PlayButton
@onready var result_label = $VBoxContainer/ResultLabel
@onready var bet_input = $VBoxContainer/SpinBox

var player_money: float = 1000.0 # Для теста. В игре берется из EconomyManager

func _ready():
	play_btn.pressed.connect(_on_play_pressed)

func _on_play_pressed():
	var bet = bet_input.value
	if bet > player_money:
		result_label.text = "Недостаточно денег!"
		return
		
	player_money -= bet
	var win_num = randi_range(1, 3)
	
	# Для теста игрок всегда угадывает 1 (в реальности нужен выбор)
	var player_guess = 1 
	
	if player_guess == win_num:
		var win = bet * 3.0
		player_money += win
		result_label.text = "Победа! +$%s. Баланс: $%s" % [win, player_money]
	else:
		result_label.text = "Проигрыш. Выпало: %s. Баланс: $%s" % [win_num, player_money]
