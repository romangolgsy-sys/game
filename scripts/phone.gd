extends CanvasLayer
class_name Phone
## Телефон — главный UI-хаб игрока. Открывается по P.
## НЕ ставит игру на полную паузу (в коопе важно видеть окружение).
## Вместо этого: TimeManager.set_paused(true) + блокировка управления игроком.

signal phone_opened()
signal phone_closed()

const SLIDE_TIME: float = 0.25

@onready var panel: Control = $Root/Panel
@onready var tabs: TabContainer = $Root/Panel/Tabs
@onready var close_btn: Button = $Root/Panel/CloseButton

# Вкладки
@onready var calls_list: VBoxContainer = $Root/Panel/Tabs/Calls/List
@onready var sms_list: VBoxContainer = $Root/Panel/Tabs/Sms/List
@onready var money_label: Label = $Root/Panel/Tabs/Bank/MoneyLabel
@onready var missions_list: VBoxContainer = $Root/Panel/Tabs/Missions/List

var _is_open: bool = false
var _player: Node3D = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	_is_open = false
	panel.modulate.a = 0.0
	close_btn.pressed.connect(close)

	CallManager.call_received.connect(_on_call_received)
	SmsManager.sms_received.connect(_on_sms_received)
	GameManager.money_changed.connect(_on_money_changed)
	GameManager.inventory_changed.connect(func(_id, _add): _refresh_bank())
	MissionManager.mission_added.connect(func(_id): _refresh_missions())
	MissionManager.mission_state_changed.connect(func(_id, _s): _refresh_missions())

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("phone"):
		toggle()

func toggle() -> void:
	if _is_open: close()
	else: open()

func open() -> void:
	if _is_open: return
	_is_open = true
	visible = true
	TimeManager.set_paused(true)
	_player = get_tree().get_first_node_in_group("player") as Node3D
	if _player != null and _player.has_method("set_movement_enabled"):
		_player.set_movement_enabled(false)
	_refresh_all()
	var tw: Tween = create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, SLIDE_TIME)
	phone_opened.emit()

func close() -> void:
	if not _is_open: return
	_is_open = false
	var tw: Tween = create_tween()
	tw.tween_property(panel, "modulate:a", 0.0, SLIDE_TIME)
	await tw.finished
	visible = false
	TimeManager.set_paused(false)
	if _player != null and _player.has_method("set_movement_enabled"):
		_player.set_movement_enabled(true)
	phone_closed.emit()

func _refresh_all() -> void:
	_refresh_calls()
	_refresh_sms()
	_refresh_bank()
	_refresh_missions()

func _refresh_calls() -> void:
	for c in calls_list.get_children(): c.queue_free()
	for entry in CallManager.history:
		var lbl: Label = Label.new()
		lbl.text = "%s — %s (%s)" % [String(entry.get("contact", "?")), String(entry.get("type", "in")), String(entry.get("time", ""))]
		calls_list.add_child(lbl)
	if CallManager.history.is_empty():
		var lbl: Label = Label.new()
		lbl.text = "Пусто"
		calls_list.add_child(lbl)

func _on_call_received(caller_name: String) -> void:
	_refresh_calls()
	_show_badge(caller_name)

func _refresh_sms() -> void:
	for c in sms_list.get_children(): c.queue_free()
	for entry in SmsManager.messages:
		var lbl: Label = Label.new()
		lbl.text = "%s: %s" % [String(entry.get("from", "?")), String(entry.get("text", ""))]
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		sms_list.add_child(lbl)
	if SmsManager.messages.is_empty():
		var lbl: Label = Label.new()
		lbl.text = "Нет сообщений"
		sms_list.add_child(lbl)

func _on_sms_received(from_name: String) -> void:
	_refresh_sms()
	_show_badge(from_name)

func _refresh_bank() -> void:
	money_label.text = "Баланс: $%d" % GameManager.money

func _on_money_changed(_val: int) -> void:
	_refresh_bank()

func _refresh_missions() -> void:
	for c in missions_list.get_children(): c.queue_free()
	if MissionManager.missions.is_empty():
		var lbl: Label = Label.new()
		lbl.text = "Нет миссий"
		missions_list.add_child(lbl)
		return
	for id in MissionManager.missions.keys():
		var m: Dictionary = MissionManager.missions[id]
		var lbl: Label = Label.new()
		lbl.text = "%s — %s" % [String(m.get("title", id)), String(m.get("state", ""))]
		missions_list.add_child(lbl)

func _show_badge(text: String) -> void:
	var popup: Label = $Root/Badge
	popup.text = "📱 %s" % text
	popup.visible = true
	popup.modulate.a = 1.0
	var tw: Tween = create_tween()
	tw.tween_interval(2.0)
	tw.tween_property(popup, "modulate:a", 0.0, 0.5)
	tw.tween_callback(func(): popup.visible = false)
