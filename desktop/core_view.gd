extends Control

signal changed
signal closed

const VESSEL = preload("res://refuelling-vessel.png")
const FRESH = Color("2ca02c")
const USED = Color("ff7f0e")
const OLD = Color("d62728")
const EMPTY = Color("4d7084")
const WHITE = Color("f5f2e7")
const MUTED = Color("acbcd3")
var plant
var selected := -1
var cells: Array[Button] = []
var status: Label
var detail: Label
var close_button: Button
var outage_button: Button
var buy_button: Button
var install_button: Button
var storage_button: Button

class FuelButton extends Button:
	var view
	var index := 0
	func _get_drag_data(_position):
		if not view.plant.outage:
			return null
		var preview = Label.new()
		preview.text = text
		set_drag_preview(preview)
		return index
	func _can_drop_data(_position, data):
		return view.plant.outage and data is int and data != index
	func _drop_data(_position, data):
		view.plant.swap_bundles(data, index)
		view.selected = -1
		view.update_view()
		view.changed.emit()

func make_button(title: String, rect: Rect2, action: Callable) -> Button:
	var button = Button.new()
	button.text = title
	button.position = rect.position
	button.size = rect.size
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 17)
	button.pressed.connect(action)
	add_child(button)
	return button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	close_button = make_button("Close", Rect2(1110, 20, 140, 45), func(): visible = false; closed.emit())
	outage_button = make_button("", Rect2(680, 432, 380, 44), func():
		plant.open_outage()
		update_view()
		changed.emit())
	buy_button = make_button("", Rect2(680, 488, 380, 44), func():
		plant.order_fuel()
		update_view()
		changed.emit())
	install_button = make_button("Install fresh at selected position", Rect2(680, 544, 380, 44), func():
		plant.install_bundle(selected)
		selected = -1
		update_view()
		changed.emit())
	storage_button = make_button("", Rect2(680, 600, 380, 44), func():
		plant.upgrade_fresh_storage()
		update_view()
		changed.emit())
	status = Label.new()
	status.position = Vector2(680, 100)
	status.size = Vector2(550, 210)
	status.add_theme_font_size_override("font_size", 19)
	add_child(status)
	detail = Label.new()
	detail.position = Vector2(680, 322)
	detail.size = Vector2(530, 90)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail.add_theme_font_size_override("font_size", 17)
	add_child(detail)

func update_view() -> void:
	if not is_node_ready() or plant == null:
		return
	for cell in cells:
		cell.queue_free()
	cells.clear()
	var grid_size = 320.0
	var cell_size = grid_size / plant.core_size
	for i in plant.core_bundles.size():
		var age: float = plant.core_bundles[i]
		var cell = FuelButton.new()
		cell.view = self
		cell.index = i
		cell.position = Vector2(174 + (i % plant.core_size) * cell_size, 193 + (i / plant.core_size) * cell_size)
		cell.size = Vector2(cell_size - 4, cell_size - 4)
		cell.focus_mode = Control.FOCUS_ALL
		cell.add_theme_font_size_override("font_size", 14 if plant.core_size < 5 else 11)
		var tint = EMPTY if age < 0 else (FRESH if age < 1.0/3 else (USED if age < 2.0/3 else OLD))
		var style = StyleBoxFlat.new()
		style.bg_color = Color("45565c") if age >= 0 else Color("123244")
		style.border_color = Color("ffe57d") if selected == i else tint
		style.set_border_width_all(4)
		for state in ["normal", "hover", "pressed", "focus"]:
			cell.add_theme_stylebox_override(state, style)
		cell.text = "Empty" if age < 0 else ("Fresh" if age < 1.0/3 else ("Used" if age < 2.0/3 else "Old")) + "\n%d%% used" % roundi(age*100)
		cell.tooltip_text = "Position %d · %s" % [i+1, cell.text.replace("\n", " · ")]
		cell.pressed.connect(func(): choose(i))
		add_child(cell)
		if age >= 0:
			for corner in [Vector2(7,7), Vector2(cell.size.x-12,7), Vector2(7,cell.size.y-16), Vector2(cell.size.x-12,cell.size.y-16)]:
				var bolt = ColorRect.new()
				bolt.color = Color("9da9a9")
				bolt.position = corner
				bolt.size = Vector2(5,5)
				bolt.mouse_filter = Control.MOUSE_FILTER_IGNORE
				cell.add_child(bolt)
			var bar = ColorRect.new()
			bar.color = tint
			bar.position = Vector2(7, cell.size.y - 9)
			bar.size = Vector2((cell.size.x - 14) * age, 4)
			bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
			cell.add_child(bar)
		cells.append(cell)
	var count: int = plant.filled_bundles()
	var total: int = plant.core_bundles.size()
	var loans := 0.0
	for loan in plant.emergency_loans:
		loans += loan
	status.text = "CORE INSPECTION   ·   " + ("OUTAGE" if plant.outage else "BETWEEN SHIFTS") + "\n"
	status.text += "Fuel positions: %d / %d\n" % [count, total]
	status.text += "Maximum power: %.0f%%   ·   Usage: %s\n" % [100.0*plant.core_fraction(), "%.2f×" % (1.0/plant.core_fraction()) if count else "—"]
	status.text += "Burnup Bonus! +%.1f%%\n" % (100*plant.burnup_bonus())
	status.text += "Est. life: %.1f shifts · Next retirement: %.1f\n" % [plant.estimated_shifts(), plant.next_retirement_shifts()]
	status.text += "Fresh: %d / %d   ·   Spent: %d\n" % [plant.fresh_bundles, plant.fuel_capacity(), plant.spent_bundles]
	status.text += "Funds: %d Ƒ   ·   Loans: %d Ƒ (%d/3)" % [roundi(plant.cash), roundi(loans), plant.emergency_loans.size()]
	detail.text = "Select a bundle to inspect it. During an outage, select two positions or drag to swap."
	if selected >= 0:
		var age: float = plant.core_bundles[selected]
		detail.text = "Position %d: %s" % [selected+1, "empty" if age < 0 else "%.0f%% used · %.0f%% remaining" % [100*age, 100*(1-age)]]
	outage_button.visible = not plant.outage
	var due = plant.OUTAGE_BASE_FEE*(1-plant.outage_discount()) + plant.crew.payroll()
	outage_button.text = "Start outage · %d Ƒ + %d Ƒ payroll" % [roundi(plant.OUTAGE_BASE_FEE*(1-plant.outage_discount())), plant.crew.payroll()]
	if plant.reload_required and plant.cash < due:
		outage_button.text += " · Loan %d Ƒ" % roundi(due-plant.cash)
	outage_button.tooltip_text = "The outage takes one shift. Training advances; no electricity revenue is earned."
	outage_button.disabled = plant.career_over or (plant.cash < plant.OUTAGE_BASE_FEE*(1-plant.outage_discount()) + plant.crew.payroll() and (not plant.reload_required or plant.emergency_loans.size() >= 3))
	buy_button.text = "Buy fresh bundle · %d Ƒ" % plant.fuel_bundle_price()
	if plant.outage and plant.reload_required and plant.fresh_bundles == 0 and plant.cash < plant.fuel_bundle_price():
		buy_button.text += " · Loan %d Ƒ" % roundi(plant.fuel_bundle_price()-plant.cash)
	buy_button.disabled = not plant.can_order()
	install_button.visible = plant.outage
	install_button.disabled = selected < 0 or plant.fresh_bundles <= 0
	storage_button.text = "Fresh storage upgraded" if plant.fresh_storage_upgraded else "Upgrade storage to 10 · %d Ƒ" % plant.FRESH_STORAGE_UPGRADE_PRICE
	storage_button.disabled = not plant.can_upgrade_fresh_storage()
	queue_redraw()

func choose(index: int) -> void:
	if plant.outage and selected >= 0 and selected != index:
		plant.swap_bundles(selected, index)
		selected = -1
		changed.emit()
	else:
		selected = index
	update_view()
	if index < cells.size():
		cells[index].grab_focus()

func _draw() -> void:
	draw_rect(Rect2(0,0,1280,720), Color("101629"))
	draw_texture_rect(VESSEL, Rect2(35,55,600,600), false)
	draw_string(ThemeDB.fallback_font, Vector2(680,65), "REFUELLING & CORE", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, WHITE)
