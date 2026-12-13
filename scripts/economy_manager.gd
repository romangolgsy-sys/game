extends Node

signal money_changed(amount: int)

const START_MONEY := 50

var money: int = START_MONEY

func add_money(amount: int) -> void:
	money += amount
	money_changed.emit(money)
	GameManager.money = money

func spend_money(amount: int) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		GameManager.money = money
		return true
	return false

func get_money() -> int:
	return money
