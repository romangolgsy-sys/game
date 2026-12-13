extends CanvasLayer

@onready var slots_list: ItemList = $Panel/Slots
@onready var parts_list: ItemList = $Panel/Parts
@onready var install_btn: Button = $Panel/InstallButton
@onready var close_btn: Button = $Panel/CloseButton
@onready var info_label: Label = $Panel/Info

var _vehicle: Node = null
var _current_slot: String = ""
var _selected_part_id: String = ""

func _ready() -> void:
	close_btn.pressed.connect(queue_free)
	install_btn.pressed.connect(_on_install)
	slots_list.item_selected.connect(_on_slot_selected)
	parts_list.item_selected.connect(_on_part_selected)
	for slot in TuningShop.get_all_slots():
		slots_list.add_item(slot)

func set_vehicle(v: Node) -> void:
	_vehicle = v

func _on_slot_selected(index: int) -> void:
	_current_slot = slots_list.get_item_text(index)
	parts_list.clear()
	for part in TuningShop.get_parts_for_slot(_current_slot):
		parts_list.add_item("%s — $%d" % [part.display_name, part.price])
		parts_list.set_item_metadata(parts_list.item_count - 1, part.id)

func _on_part_selected(index: int) -> void:
	_selected_part_id = parts_list.get_item_metadata(index)
	info_label.text = "Выбрано: %s" % _selected_part_id

func _on_install() -> void:
	if _vehicle == null or _selected_part_id == "":
		return
	if TuningShop.install_part(_vehicle, _selected_part_id):
		info_label.text = "Установлено"
	else:
		info_label.text = "Не хватает денег или уже стоит"
