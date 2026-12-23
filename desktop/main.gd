extends Control

const Plant = preload("res://plant.gd")
const CareerSaves = preload("res://career_saves.gd")
const Station = preload("res://station.gd")
const Pixels = preload("res://pixels.gd")
const Menu = preload("res://main_menu.gd")
const Education = preload("res://education.gd")
const Tutorial = preload("res://tutorial.gd")
const Soundtrack = preload("res://soundtrack.gd")
const PlantControls = preload("res://plant_controls.gd")
const CoreView = preload("res://core_view.gd")
const BG = Color("101629")
const PANEL = Color("1c263f")
const MUTED = Color("acbcd3")
const WHITE = Color("f5f2e7")
const MINT = Color("67e4c4")
const GOLD = Color("ffbe70")
const RED = Color("ff8379")
var plant = Plant.new()
var station = Station.new()
var plant_controls: Control
var play: Button
var emergency: Button
var menu: Control
var education: Control
var tutorial: Control
var soundtrack = Soundtrack.new()
var home_button: Button
var station_button: Button
var motion_enabled := true
var selecting := true
var save_store
var career_slot := -1
var saved_state := {}
var save_button: Button
var leave_dialog: ConfirmationDialog
var web_leave_warning := false
var order: Button
var reload_button: Button
var outage_button: Button
var core_button: Button
var core_view: Control
var fuel_alert: Label
var review_buttons: Array[Button] = []
var review_takeover: Button
var review_panel: ColorRect
var review_detail: Label
var review_timer: Label
var app_paused := false
var equipment_tab: Button
var equipment_view := false
var personnel_view := false
var personnel_tab: Button
var infrastructure_tab: Button
var infrastructure_view := false
var fleet_view := false
var fleet_toggle: Button
var infrastructure_actions: Array[Button] = []
var staff_actions: Array[Button] = []
var staff_modes: Array[Button] = []
const ROLE_BENEFITS = ["Bonus", "Power response", "Fuel economy", "Cooling", "Electrical loss", "Repair time"]
var upgrade_buttons: Array[Button] = []
const EQUIPMENT_KEYS = ["upgraded_rpv", "upgraded_steam", "efficient", "upgraded_grid"]
const EQUIPMENT_NAMES = ["Reactor vessel", "Steam generator", "Turbine", "Switchyard"]
const EQUIPMENT_ICONS = ["rods", "flow", "load", "bolt"]

func button(title, x, y, w, color, action):
	var b = Button.new()
	b.text = title
	b.position = Vector2(x,y)
	b.size = Vector2(w,40)
	b.focus_mode = Control.FOCUS_CLICK
	b.add_theme_font_size_override("font_size",16)
	for state in ["normal","hover","pressed","disabled"]:
		var style = StyleBoxFlat.new()
		style.set_corner_radius_all(8)
		style.bg_color = color.lightened(.13) if state == "hover" else color
		if state == "pressed":
			style.bg_color = color.darkened(.2)
		if state == "disabled":
			style.bg_color = MUTED.darkened(.4)
		b.add_theme_stylebox_override(state,style)
		b.add_theme_color_override("font_"+state+"_color",BG)
	b.add_theme_color_override("font_color",BG)
	b.add_theme_color_override("font_focus_color",BG)
	b.pressed.connect(action)
	add_child(b)
	return b

func _ready():
	get_tree().auto_accept_quit = false
	station.position = Vector2(0,68)
	station.scale = Vector2(2,2)
	station.plant = plant
	add_child(station)
	play = button("Start campaign",1072,8,180,MINT,toggle)
	home_button = button("Home",584,8,78,GOLD,return_home)
	save_button = button("Save game",674,8,120,MINT,func(): save_campaign(); refresh())
	review_panel = ColorRect.new()
	review_panel.color = BG
	review_panel.position = Vector2(350,230)
	review_panel.size = Vector2(750,80)
	add_child(review_panel)
	var review_title = Label.new()
	review_title.position = Vector2(15,5)
	review_title.text = "Handover review: which report item differs from the statement?"
	review_title.add_theme_font_size_override("font_size",16)
	review_panel.add_child(review_title)
	review_detail = Label.new()
	review_detail.position = Vector2(15,29)
	review_detail.add_theme_font_size_override("font_size",15)
	review_panel.add_child(review_detail)
	review_timer = Label.new()
	review_timer.position = Vector2(15,52)
	review_timer.add_theme_font_size_override("font_size",14)
	review_panel.add_child(review_timer)
	for choice in range(3):
		var option = button(["Upkeep discrepancy", "Output matches", "Payroll matches"][choice], 360 + choice * 190, 320, 180, GOLD, func():
			if plant.review_state == "pending":
				plant.complete_review(choice == 0)
				save_shift_end()
				refresh())
		option.focus_mode = Control.FOCUS_ALL
		review_buttons.append(option)
	review_takeover = button("Take over", 940, 320, 140, MINT, func():
		plant.set_role_auto("Manager", false)
		plant.review_countdown = -1.0
		refresh())
	review_takeover.focus_mode = Control.FOCUS_ALL
	station_button = button("",72,8,270,MINT,show_rename)

	station_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	station_button.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	station_button.add_theme_font_size_override("font_size",22)
	for header_button in [play, home_button, save_button, station_button]:
		header_button.size.y = 36
	for state in ["normal", "hover", "pressed", "disabled"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color.TRANSPARENT
		station_button.add_theme_stylebox_override(state,style)
		station_button.add_theme_color_override("font_" + state + "_color", MINT if state == "hover" else WHITE)
	station_button.add_theme_color_override("font_color",WHITE)
	emergency = button("SCRAM",1134,660,108,RED,func():
		plant.trip("Manual SCRAM")
		if is_instance_valid(tutorial) and tutorial.level == 7:
			tutorial.show_practice_results()
		else:
			save_shift_end()
		refresh())
	order = button("", 900, 630, 300, GOLD, func():
		plant.order_fuel()
		refresh())
	reload_button = button("", 900, 672, 300, MINT, func():
		plant.refuel()
		refresh())
	outage_button = button("Refuel core", 1072,8,180,GOLD,func():
		core_view.plant = plant
		core_view.selected = -1
		core_view.visible = true
		core_view.update_view())
	outage_button.size.y = 36
	core_button = button("Inspect core", 360,397,185,MINT,func():
		core_view.plant = plant
		core_view.selected = -1
		core_view.visible = true
		core_view.update_view())
	equipment_tab = button("Equipment", 755,397,190,MINT,func():
		equipment_view = not equipment_view
		personnel_view = false
		infrastructure_view = false
		refresh())
	personnel_tab = button("Personnel", 555,397,190,GOLD,func():
		personnel_view = not personnel_view
		equipment_view = false
		infrastructure_view = false
		refresh())
	infrastructure_tab = button("Infrastructure",950,397,190,MINT,func():
		infrastructure_view = not infrastructure_view
		personnel_view = false
		equipment_view = false
		refresh())
	fleet_toggle = button("Fleet infrastructure",24,450,250,GOLD,func():
		fleet_view = not fleet_view
		refresh())
	for index in range(6):
		var action = button("",24+index*208,655,192,MINT,func():
			plant.buy_infrastructure(index,fleet_view)
			refresh())
		infrastructure_actions.append(action)
	for index in Plant.Crew.ROLES.size():
		var role = Plant.Crew.ROLES[index]
		var x = 20 + index*210
		var action = button("",x+10,620,180,MINT,func():
			if plant.crew.roster.has(role):
				plant.promote(role)
			else:
				plant.hire(role)
			refresh())
		staff_actions.append(action)
		var mode = button("",x+10,666,180,GOLD,func():
			plant.set_role_auto(role,not plant.crew.autonomous(role))
			refresh())
		staff_modes.append(mode)
	for family in EQUIPMENT_KEYS.size():
		for model in Plant.MODEL_NAMES.size():
			var choice = button("", 80+family*310, 505+model*60, 230, [MUTED, GOLD, MINT][model], func():
				plant.install_model(family, model)
				refresh())
			choice.add_theme_font_size_override("font_size", 11)
			upgrade_buttons.append(choice)
	plant_controls = PlantControls.new()
	plant_controls.size = Vector2(1280,720)
	plant_controls.changed.connect(func(_persist): refresh())
	add_child(plant_controls)
	menu = Menu.new()
	menu.position = Vector2(0,380)
	menu.size = Vector2(1280,340)
	menu.start_requested.connect(start_game)
	menu.continue_requested.connect(continue_career)
	menu.restore_requested.connect(restore_career)
	menu.training_requested.connect(start_training)
	menu.education_requested.connect(show_education)
	menu.motion_changed.connect(func(enabled): motion_enabled = enabled)
	menu.music_changed.connect(soundtrack.set_enabled)
	menu.skip_music_requested.connect(soundtrack.skip_normal_track)
	menu.tilt_changed.connect(func(enabled): plant_controls.tilt_enabled = enabled)
	plant_controls.tilt_enabled = menu.tilt
	add_child(menu)
	motion_enabled = menu.motion
	add_child(soundtrack)
	core_view = CoreView.new()
	core_view.size = Vector2(1280,720)
	core_view.visible = false
	core_view.changed.connect(func(): refresh())
	core_view.closed.connect(func(): refresh())
	add_child(core_view)
	fuel_alert = Label.new()
	fuel_alert.position = Vector2(365, 72)
	fuel_alert.size = Vector2(500, 35)
	fuel_alert.add_theme_font_size_override("font_size", 18)
	fuel_alert.add_theme_color_override("font_color", GOLD)
	fuel_alert.add_theme_color_override("font_shadow_color", BG)
	fuel_alert.add_theme_constant_override("shadow_offset_x", 2)
	fuel_alert.add_theme_constant_override("shadow_offset_y", 2)
	add_child(fuel_alert)
	soundtrack.set_enabled(menu.music)
	if OS.has_feature("mobile"):
		get_window().size_changed.connect(fit_mobile_safe_area)
		fit_mobile_safe_area.call_deferred()
	refresh()

func fit_mobile_safe_area():
	var frame = Rect2(Vector2.ZERO, Vector2(1280,720))
	var safe = get_viewport().get_screen_transform().affine_inverse() * Rect2(DisplayServer.get_display_safe_area())
	safe = safe.intersection(frame)
	if not safe.has_area():
		return
	var factor = minf(safe.size.x / frame.size.x, safe.size.y / frame.size.y)
	scale = Vector2.ONE * factor
	position = safe.get_center() - frame.size * factor / 2.0

func show_education():
	if education == null:
		education = Education.new()
		education.closed.connect(hide_education)
		add_child(education)
	education.show()
	menu.hide()
	soundtrack.set_context(false, false)

func hide_education():
	education.hide()
	menu.show()
	soundtrack.set_context(true, false)

func open_save_store(game_mode: String):
	return CareerSaves.for_mode(game_mode)

func save_error(message: String):
	menu.message = message
	menu.queue_redraw()
	push_warning(message)

func activate_career(store, slot: int, next):
	save_store = store
	career_slot = slot
	plant = next
	station.plant = plant
	saved_state = plant.make_snapshot()
	save_button.text = "Save game"
	selecting = false
	refresh()

func load_record(store, record, game_mode: String):
	if record == null:
		save_error("This save could not be opened.")
		return
	var next = Plant.new()
	next.mode = game_mode
	if not next.load_snapshot(record.snapshot):
		save_error("This save could not be opened.")
		return
	var marked = store.mark_played(record.slot)
	activate_career(store,record.slot,next)
	if not marked:
		show_save_failure()

func start_game(game_mode: String, scenario: String, name_value: String, resume: bool, slot := 0):
	var store = open_save_store(game_mode)
	if resume:
		load_record(store,store.slot_record(slot),game_mode)
		return
	var next = Plant.new()
	if not next.setup_new(game_mode,scenario,name_value):
		return
	if not store.create_career(slot,next):
		save_error("Could not create the career save.")
		return
	activate_career(store,slot,next)

func continue_career(game_mode: String):
	var store = open_save_store(game_mode)
	load_record(store,store.continue_record(),game_mode)

func restore_career(game_mode: String, index: int, slot: int):
	var store = open_save_store(game_mode)
	if not store.restore_auto(index,slot):
		save_error("Could not restore the autosave.")
		return
	load_record(store,store.slot_record(slot),game_mode)

func start_training():
	selecting = false
	plant = Plant.new()
	station.plant = plant
	tutorial = Tutorial.new()
	tutorial.game = self
	add_child(tutorial)
	plant_controls.set_process_unhandled_key_input(false)
	refresh()

func in_shift() -> bool:
	return plant.phase in [Plant.Phase.RUNNING,Plant.Phase.PAUSED]

func return_home():
	request_leave(false)

func request_leave(quit_game: bool):
	if selecting or is_instance_valid(tutorial) or plant.training:
		finish_leave(quit_game)
		return
	if is_instance_valid(leave_dialog):
		return
	var active = in_shift()
	if plant.phase == Plant.Phase.RUNNING:
		plant.toggle()
	if not active and plant.make_snapshot() == saved_state:
		finish_leave(quit_game)
		return
	leave_dialog = ConfirmationDialog.new()
	leave_dialog.title = "Leave current career?"
	leave_dialog.dialog_text = "The shift is unfinished. Unsaved progress will be lost." if active else "There are unsaved changes. Save them before leaving?"
	leave_dialog.ok_button_text = "Discard and leave"
	if not active:
		leave_dialog.add_button("Save and leave",true,"save")
	add_child(leave_dialog)
	leave_dialog.confirmed.connect(func(): close_leave_dialog(); finish_leave(quit_game))
	leave_dialog.canceled.connect(close_leave_dialog)
	leave_dialog.custom_action.connect(func(action):
		if action == "save":
			close_leave_dialog()
			if save_campaign():
				finish_leave(quit_game))
	leave_dialog.popup_centered()
	refresh()

func close_leave_dialog():
	if is_instance_valid(leave_dialog):
		leave_dialog.hide()
		leave_dialog.queue_free()
		leave_dialog = null

func finish_leave(quit_game: bool):
	if quit_game:
		get_tree().quit()
		return
	if is_instance_valid(tutorial):
		tutorial.clear_blockers()
		tutorial.hide()
		tutorial.queue_free()
		tutorial = null
		plant_controls.set_process_unhandled_key_input(true)
	selecting = true
	equipment_view = false
	personnel_view = false
	infrastructure_view = false
	save_store = null
	career_slot = -1
	saved_state = {}
	plant = Plant.new()
	station.plant = plant
	menu.show_home()
	refresh()

func show_rename():
	if not plant.at_report():
		return
	var dialog = ConfirmationDialog.new()
	dialog.title = "Rename station"
	var field = LineEdit.new()
	field.text = plant.station_name
	field.max_length = 28
	field.custom_minimum_size = Vector2(320,42)
	dialog.add_child(field)
	add_child(dialog)
	dialog.confirmed.connect(func():
		plant.rename_station(field.text)
		refresh()
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()
	field.grab_focus()
	field.select_all()

func toggle():
	equipment_view = false
	personnel_view = false
	infrastructure_view = false
	if selecting:
		return
	elif plant.training and plant.phase in [Plant.Phase.TRIPPED,Plant.Phase.HANDOVER,Plant.Phase.EMPTY]:
		return_home()
		return
	else:
		plant.toggle()
	refresh()

func _input(event):
	if event.is_action_pressed("ui_cancel") and not is_instance_valid(leave_dialog):
		cancel_navigation()

func cancel_navigation():
	if is_instance_valid(core_view) and core_view.visible:
		core_view.visible = false
		refresh()
	elif is_instance_valid(tutorial) and tutorial.visible:
		return_home()
	elif education != null and education.visible:
		hide_education()
	elif selecting and menu.page in ["history","slots","restore","create"]:
		menu.show_mode(menu.selected_mode)
	elif selecting and menu.page != "home":
		menu.show_home()
	elif not selecting and plant.phase in [Plant.Phase.RUNNING,Plant.Phase.PAUSED]:
		toggle()

func _notification(what):
	if not is_node_ready():
		return
	match what:
		NOTIFICATION_WM_CLOSE_REQUEST:
			request_leave(true)
		NOTIFICATION_WM_GO_BACK_REQUEST:
			if not selecting and plant.phase == Plant.Phase.PAUSED:
				return_home()
			else:
				cancel_navigation()
		NOTIFICATION_APPLICATION_FOCUS_OUT:
			if plant.phase == Plant.Phase.RUNNING:
				toggle()
		NOTIFICATION_APPLICATION_PAUSED:
			app_paused = true
			if plant.phase == Plant.Phase.RUNNING:
				toggle()
			soundtrack.stream_paused = true
		NOTIFICATION_APPLICATION_RESUMED:
			app_paused = false
			soundtrack.stream_paused = false
			if OS.has_feature("mobile"):
				fit_mobile_safe_area.call_deferred()

func _physics_process(delta):
	if selecting:
		if motion_enabled:
			station.time += delta
			station.queue_redraw()
		return
	if not app_paused and not is_instance_valid(leave_dialog) and not (equipment_view or personnel_view or infrastructure_view or core_view.visible) and plant.advance_review(delta):
		save_shift_end()
		refresh()
	elif plant.phase == Plant.Phase.HANDOVER and plant.review_state == "pending" and plant.review_countdown >= 0:
		review_timer.text = "Manager responds in %ds" % ceili(plant.review_countdown)
	if plant.phase == Plant.Phase.RUNNING and not (is_instance_valid(tutorial) and tutorial.freeze_simulation):
		plant.tick()
		if is_instance_valid(tutorial) and tutorial.level == 0:
			plant.ticks = 0
		if plant.at_report():
			if is_instance_valid(tutorial) and tutorial.level == 7:
				tutorial.show_practice_results()
			else:
				save_shift_end()
		if plant.ticks % 4 == 0 or plant.phase != Plant.Phase.RUNNING:
			if motion_enabled:
				station.time = plant.ticks / 60.0
			refresh()

func update_web_leave_warning():
	if not OS.has_feature("web"):
		return
	var needed = not selecting and save_store != null and not is_instance_valid(tutorial) and (in_shift() or plant.make_snapshot() != saved_state)
	if needed == web_leave_warning:
		return
	web_leave_warning = needed
	if needed:
		JavaScriptBridge.eval("window.smoothOperatorLeaveWarning = function(e) { e.preventDefault(); e.returnValue = ''; }; window.addEventListener('beforeunload', window.smoothOperatorLeaveWarning);", true)
	else:
		JavaScriptBridge.eval("window.removeEventListener('beforeunload', window.smoothOperatorLeaveWarning);", true)

func refresh():
	update_web_leave_warning()
	var alert = plant.alert_level() if not selecting else 0
	soundtrack.set_context(selecting and (education == null or not education.visible), alert == 2, alert == 1)
	var live = plant.phase == Plant.Phase.RUNNING
	play.text = ["Start shift","Pause","Resume","Plan next shift","Plan retry","Plan retry"][plant.phase]
	if not OS.has_feature("mobile") and plant.phase in [Plant.Phase.RUNNING,Plant.Phase.PAUSED]:
		play.text += "   Esc"
	menu.visible = selecting
	station.update_sky(selecting, motion_enabled)
	home_button.visible = not selecting
	save_button.visible = not selecting and save_store != null and not is_instance_valid(tutorial)
	save_button.disabled = in_shift()
	save_button.tooltip_text = "Manual save · Slot %d" % (career_slot+1) if not in_shift() else "Manual saving is only available between shifts."
	if save_button.visible and (in_shift() or plant.make_snapshot() != saved_state):
		save_button.text = "Save game"
	station_button.visible = not selecting
	station_button.text = plant.station_name
	station_button.tooltip_text = plant.station_name + (" · Select to rename" if plant.at_report() else "")
	station_button.disabled = not plant.at_report()
	station_button.clip_text = true
	if plant.training and plant.phase in [Plant.Phase.TRIPPED,Plant.Phase.HANDOVER,Plant.Phase.EMPTY]:
		play.text = "Campaigns"
	var report = plant.at_report()
	var reviewing = report and plant.phase == Plant.Phase.HANDOVER and plant.review_state == "pending" and not (selecting or equipment_view or personnel_view or infrastructure_view or plant.training)
	review_panel.visible = reviewing
	review_detail.text = "Report: upkeep %d Ƒ · Statement: upkeep %d Ƒ" % [roundi(plant.upkeep()) + 1, roundi(plant.upkeep())]
	review_timer.text = "Manager responds in %ds" % ceili(plant.review_countdown) if plant.review_countdown >= 0 else "Select the discrepancy, or continue to skip."
	review_buttons[0].text = "Upkeep · suggested" if plant.crew.assist("Manager") > 0 else "Upkeep discrepancy"
	for option in review_buttons:
		option.visible = reviewing
		option.disabled = plant.crew.autonomous("Manager")
	review_takeover.visible = reviewing and plant.crew.autonomous("Manager")
	fuel_alert.visible = not selecting and not report and plant.fuel_retirements > 0 and not core_view.visible
	fuel_alert.position = Vector2(365,164)
	fuel_alert.text = "FUEL RETIRED · Output limited to %.0f%%" % (100 * plant.core_fraction())
	station.position = Vector2(0,68) if selecting or report else Vector2(128,164)
	station.scale = Vector2(2,2) if selecting or report else Vector2(1.8,2.62)
	emergency.position = Vector2(10,660)
	if not report:
		equipment_view = false
		personnel_view = false
		infrastructure_view = false
	core_button.visible = report and not selecting and (not is_instance_valid(tutorial) or tutorial.level == 6)
	personnel_tab.visible = report
	personnel_tab.text = "Shift report" if personnel_view else "Personnel"
	equipment_tab.visible = report
	equipment_tab.text = "Shift report" if equipment_view else "Equipment"
	infrastructure_tab.visible = report
	infrastructure_tab.text = "Shift report" if infrastructure_view else "Infrastructure"
	fleet_toggle.visible = report and infrastructure_view
	fleet_toggle.text = "Show station infrastructure" if fleet_view else "Show fleet infrastructure"
	for index in range(6):
		var action = infrastructure_actions[index]
		var owned = (plant.fleet_infrastructure if fleet_view else plant.station_infrastructure)[index]
		action.visible = report and infrastructure_view
		action.disabled = not plant.can_buy_infrastructure(index,fleet_view)
		action.text = "Owned" if owned else "Buy · %d Ƒ" % plant.infrastructure_price(index,fleet_view)
		action.tooltip_text = (Plant.Infrastructure.FLEET_NAMES[index] + " · " + Plant.Infrastructure.FLEET_BENEFITS[index]) if fleet_view else (Plant.Infrastructure.PLANT_NAMES[index] + " · " + Plant.Infrastructure.PLANT_BENEFITS[index])
	outage_button.visible = report and not plant.outage and plant.reload_required
	play.visible = not selecting and (not outage_button.visible or not plant.reload_required)
	outage_button.position = Vector2(1072,8) if plant.reload_required else Vector2(365,397)
	play.disabled = report and (plant.reload_required or plant.career_over)
	if plant.career_over:
		play.text = "Game over"
	if plant.outage:
		play.text = "Resume plant"
	order.visible = report and not equipment_view and not personnel_view and not infrastructure_view
	reload_button.visible = order.visible and plant.outage
	for index in upgrade_buttons.size():
		var family = index / 3
		var model = index % 3
		var choice = upgrade_buttons[index]
		choice.visible = report and equipment_view and not personnel_view
		var installed = plant.equipment_models[family] == model
		choice.disabled = installed or not plant.can_install_model(family, model)
		choice.tooltip_text = ""
		choice.text = "%s  ·  %s  ·  %s" % [Plant.MODEL_NAMES[model], Plant.MODEL_EFFECTS[family][model], "Installed" if installed else "%d Ƒ" % plant.installation_price(family,model)]
	if report:
		refresh_shop()
	emergency.visible = not selecting and not report
	emergency.disabled = not live
	plant_controls.visible = not selecting and not report
	if plant_controls.visible:
		plant_controls.refresh(plant)
	else:
		plant_controls.selected = -1
	refresh_personnel(report)
	station.queue_redraw()
	queue_redraw()

func label(text, x, y, size = 17, color = WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),str(text),HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func panel(x,y,w,h,color = PANEL):
	draw_rect(Rect2(x,y,w,h),color)

func _draw():
	panel(0,0,1280,720,BG)
	Pixels.draw(self,"cat",23,14 if selecting else 8,2)
	if selecting:
		label("Smooth Operator",72,44,26)
		label("REACTOR MANAGEMENT",347,41,16,MUTED)
		return
	var remain = ceili((Plant.DURATION-plant.ticks)/60.0)
	if plant.training:
		remain = floori(plant.ticks/60.0)
	draw_string(ThemeDB.fallback_font,Vector2(352,33),"Funds  %d Ƒ" % roundi(plant.cash),HORIZONTAL_ALIGNMENT_RIGHT,215,16,GOLD)
	label("%02d:%02d" % [remain/60,remain%60],800,37,26)
	label("TRAINING" if plant.training else ("FREE  %02d" if plant.mode == "free-play" else "SHIFT  %02d") % plant.shift,885,34,13,MUTED)
	if not outage_button.visible or not plant.reload_required:
		label("OFFLINE" if plant.outage else ["READY","ONLINE","PAUSED","FINISHED","TRIPPED","OFFLINE"][plant.phase],973,33,16,RED if plant.phase>=4 or plant.outage else MINT)
	if plant.at_report():
		if infrastructure_view:
			draw_infrastructure()
		elif personnel_view:
			draw_personnel()
		elif equipment_view:
			draw_equipment()
		else:
			draw_report()
		return
	draw_sidebars()
	draw_dispatch()

func card(x, y, w, h, color):
	panel(x+8,y,w-16,h,color)
	panel(x+4,y+4,w-8,h-8,color)
	panel(x,y+8,w,h-16,color)

func meter(x, y, value, color, danger := false):
	for i in range(16):
		var tint = color
		if danger and i >= 12:
			tint = GOLD if i < 15 else RED
		var filled = value >= (i+1) * 6.25
		panel(x+i*10,y,8,14,tint if filled else BG)
		if not filled and value > i * 6.25:
			panel(x+i*10,y,ceil((value-i*6.25)*8/6.25),14,tint)
		if danger and i >= 12:
			panel(x+i*10,y+16,8,2,tint)

func _get_tooltip(at_position: Vector2) -> String:
	if selecting or plant.at_report():
		return ""
	for i in range(6):
		if at_position.distance_to(Vector2(24+i*16,134)) < 8:
			return Plant.Infrastructure.PLANT_NAMES[i] + (" · Owned" if plant.station_infrastructure[i] else " · Unowned")
	if Rect2(128,60,140,100).has_point(at_position):
		return "Core heat %.1f · Pressure %.1f · Warning at %.0f, trip at %.0f" % [plant.heat,plant.pressure,Plant.WARNING_LEVEL,Plant.TRIP_LEVEL]
	if Rect2(1078,60,182,100).has_point(at_position):
		return "Estimated %.1f shifts to reload · Objective: 90%% tracking" % plant.estimated_shifts()
	return ""

func draw_sidebars():
	card(8,60,112,590,PANEL)
	label("STATIONS",18,86,13,MUTED)
	var alert = plant.alert_level()
	var alert_color = RED if alert == 2 else GOLD
	var strength = (1.0 if int(plant.ticks / (Plant.HZ / 2)) % 2 == 0 else 0.25) if motion_enabled else 1.0
	panel(14,102,100,44,Color("23394a").lerp(alert_color, 0.38 * strength) if alert > 0 else Color("23394a"))
	if alert > 0:
		draw_rect(Rect2(14,102,100,44), Color(alert_color.r, alert_color.g, alert_color.b, strength), false, 2)
	draw_string(ThemeDB.fallback_font,Vector2(20,121),plant.station_name,HORIZONTAL_ALIGNMENT_LEFT,94,12,WHITE)
	for i in range(6):
		draw_circle(Vector2(24+i*16,134),5,Color(Plant.Infrastructure.COLORS[i]) if plant.station_infrastructure[i] else MUTED.darkened(0.6))
	var warning = ""
	if plant.fault:
		warning = "PUMP FAULT\nCheck\nMaintenance"
	elif plant.grid_fault():
		warning = "GRID FAULT\nOpen grid\nresync"
	elif maxf(plant.heat,plant.pressure) >= Plant.WARNING_LEVEL:
		warning = "WARNING\nCheck heat\nand pressure"
	elif plant.crew.full_auto() and not plant.fully_automated():
		warning = "SUPERVISION\nREQUIRED"
	elif plant.target() > plant.export_capacity():
		warning = "DEMAND ABOVE\nGRID CAPACITY"
	elif plant.operating_targets().output < plant.target() - 1.0:
		warning = "DEMAND ABOVE\nPLANT CAPACITY"
	if not warning.is_empty():
		draw_multiline_string(ThemeDB.fallback_font,Vector2(18,172),warning,HORIZONTAL_ALIGNMENT_LEFT,96,12,-1,GOLD)
	card(128,60,140,100,Color("302e52"))
	for i in range(2):
		var y = 79+i*38
		var level = [plant.heat,plant.pressure][i]
		label("%s  %.0f%%" % [["Heat","Pressure"][i], level],138,y,13)
		panel(138,y+7,120,10,BG)
		panel(138,y+7,1.2*clampf(level,0,100),10,[GOLD,Color("b5a2ff")][i])
		panel(138+1.2*Plant.WARNING_LEVEL,y+18,1.2*(Plant.TRIP_LEVEL-Plant.WARNING_LEVEL),3,GOLD)
		panel(138+1.2*Plant.TRIP_LEVEL,y+7,1.2*(100-Plant.TRIP_LEVEL),10,RED)
	card(1078,60,182,100,Color("23394a"))
	label("Core life",1088,80,14)
	panel(1088,88,160,11,BG)
	panel(1088,88,160*clampf(plant.fuel/Plant.Campaign.CYCLE_BUDGET,0,1),11,GOLD)
	label("Tracking %.0f%% / 90%%" % plant.coverage(),1088,120,13)
	panel(1088,128,160,11,BG)
	panel(1088,128,1.6*clampf(plant.coverage(),0,100),11,MINT)

func draw_dispatch():
	card(274,60,300,100,PANEL)
	label("DEMAND %d%%  ·  OUTPUT %d%%" % [roundi(plant.target()),roundi(plant.output)],284,80,14,WHITE)
	var next = plant.period()+1
	var title = "End of shift"
	if plant.training:
		title = "Cooldown" if plant.cooling else "Startup"
	elif next < plant.profile().size():
		var seconds = ceili((next*Plant.INTERVAL-plant.ticks)/60.0)
		title = "Next %d%% in %ds" % [plant.profile()[next],seconds]
	label(title,284,99,13,GOLD)
	label("Cooling capacity %.0f%% · Steam %.0f%%" % [plant.cooling_factor()*100,plant.steam_factor()*100],284,113,11,MUTED)
	var profile = plant.profile()
	var bar_width = 276.0 / profile.size()
	for i in profile.size():
		var h = maxf(2.0, 0.35 * profile[i])
		var color = GOLD if i == plant.period() else (MINT if i == next else MUTED)
		panel(284+i*bar_width,151-h,bar_width-3,h,color)
	var progress = clampf(float(plant.ticks)/Plant.DURATION,0.0,1.0)
	panel(284+progress*276,117,2,36,WHITE)

func refresh_shop():
	order.disabled = not plant.can_order()
	order.text = "Buy bundle · %d Ƒ" % plant.fuel_bundle_price() if plant.fresh_bundles < plant.fuel_capacity() else "Fresh storage full"
	reload_button.disabled = not plant.can_refuel()
	reload_button.text = "Install oldest bundle" if plant.fresh_bundles > 0 else "Buy & reload · %d Ƒ" % plant.fuel_bundle_price()

func draw_report():
	var complete = plant.phase == Plant.Phase.HANDOVER
	var title = "Game over · Loan unpaid" if plant.career_over else ("Refuelling outage" if plant.outage else ("Shift complete" if complete else plant.reason))
	Pixels.draw(self,"cat",26,392,3,not complete)
	label(title,100,418,23,WHITE if complete else RED)
	var summary = "%.1f%% demand tracking" % plant.coverage()
	if plant.outage:
		summary = "Offline   •   No grid revenue"
		if plant.reload_required:
			summary += "   •   Reload required"
	elif plant.reload_required:
		summary += "   •   Refuelling due"
	elif not complete:
		summary += "   •   Tracking pay retained"
	elif plant.bonus:
		summary += "   •   Bonus earned"
	if plant.review_state in ["complete", "failed"]:
		summary += "   •   Review: " + ("+10 Ƒ" if plant.review_state == "complete" else "no reward")
	draw_string(ThemeDB.fallback_font,Vector2(100,454),summary,HORIZONTAL_ALIGNMENT_LEFT,840,15,MUTED)
	card(20,464,600,236,PANEL)
	label("Shift statement",40,497,20)
	var entries = [
		["Tracking pay",plant.sales],
		["Completion bonus",plant.bonus],
		["Manager rewards",plant.manager_reward + plant.review_reward],
		["Upkeep",-plant.upkeep()],
		["Payroll",-plant.wages - plant.outage_wages],
		["Spent fuel storage",-plant.storage_expense]]
	if plant.outage:
		entries.append(["Outage fee", -plant.outage_fee])
	entries.append(["Profit",plant.profit()])
	entries.append(["Funds",plant.cash])
	for i in entries.size():
		var y = 520 + i*20
		var color = MUTED
		if i == entries.size()-2:
			panel(40,y-17,560,2,BG)
			color = MINT if plant.profit() >= 0 else RED
		elif i == entries.size()-1:
			color = GOLD
		label(entries[i][0],40,y,16,color)
		draw_string(ThemeDB.fallback_font,Vector2(492,y),"%d Ƒ" % roundi(entries[i][1]),HORIZONTAL_ALIGNMENT_RIGHT,108,16,color)
	card(640,464,620,236,Color("353048"))
	Pixels.draw(self,"fuel",660,485,4)
	label("Core & reload",703,509,19)
	var overview_size = 100.0 / plant.core_size
	for i in plant.core_bundles.size():
		var age: float = plant.core_bundles[i]
		var tint = MUTED.darkened(0.6) if age < 0 else (Color("2ca02c") if age < 1.0/3 else (Color("ff7f0e") if age < 2.0/3 else Color("d62728")))
		panel(660+(i%plant.core_size)*overview_size,525+(i/plant.core_size)*overview_size,overview_size-2,overview_size-2,tint)
	label("Est. %.1f shifts to reload" % plant.estimated_shifts(),790,550,17,MUTED)
	label("Fresh %d/%d · Spent %d" % [plant.fresh_bundles,plant.fuel_capacity(),plant.spent_bundles],790,580,17,MUTED)
	if plant.outage:
		label("Inspect the core to place fuel and review your plan.",790,610,15,MUTED)

func draw_infrastructure():
	var names = Plant.Infrastructure.FLEET_NAMES if fleet_view else Plant.Infrastructure.PLANT_NAMES
	var benefits = Plant.Infrastructure.FLEET_BENEFITS if fleet_view else Plant.Infrastructure.PLANT_BENEFITS
	var owned = plant.fleet_infrastructure if fleet_view else plant.station_infrastructure
	label("Fleet infrastructure" if fleet_view else "Station infrastructure",24,425,22)
	label("Funds %d Ƒ" % roundi(plant.cash),1010,453,20,GOLD)
	for i in range(6):
		var x = 20+i*208
		card(x,498,200,202,PANEL)
		var tint = Color(Plant.Infrastructure.COLORS[i]) if owned[i] else Color("697789")
		draw_building(x, 512, i, fleet_view, tint)
		var font_size = 13 if ThemeDB.fallback_font.get_string_size(names[i],HORIZONTAL_ALIGNMENT_LEFT,-1,14).x > 184 else 14
		draw_string(ThemeDB.fallback_font,Vector2(x+8,617),names[i],HORIZONTAL_ALIGNMENT_LEFT,184,font_size,WHITE)
		draw_string(ThemeDB.fallback_font,Vector2(x+8,640),benefits[i],HORIZONTAL_ALIGNMENT_LEFT,184,12,MUTED)

func draw_building(x: int, y: int, index: int, fleet: bool, tint: Color):
	var dark = tint.darkened(0.35)
	var light = tint.lightened(0.35)
	panel(x+36,y+80,128,6,dark)
	match index:
		0: # Workshop / enrichment bays
			panel(x+46,y+30,106,50,dark)
			for j in range(3):
				panel(x+48+j*34,y+19,30,18,tint)
				panel(x+52+j*34,y+48,24,32,light)
		1: # Electrical substation / repository entrance
			if fleet:
				panel(x+45,y+47,110,33,dark)
				panel(x+65,y+27,70,53,tint)
				panel(x+85,y+47,30,33,BG)
			else:
				panel(x+48,y+42,104,38,dark)
				for j in range(3):
					panel(x+60+j*31,y+16,12,52,tint)
					panel(x+55+j*31,y+22,22,6,light)
		2: # Teaching campus
			panel(x+48,y+25,104,55,tint)
			panel(x+80,y+9,40,16,dark)
			for j in range(4):
				panel(x+55+j*24,y+34,16,14,light)
			panel(x+88,y+56,24,24,dark)
		3: # Storage warehouse / freight terminal
			panel(x+38,y+36,124,44,dark)
			panel(x+45,y+25,110,13,tint)
			for j in range(3):
				panel(x+47+j*37,y+47,27,33,light)
				panel(x+48+j*37,y+53,25,2,dark)
		4: # Storage pool / office
			panel(x+43,y+27,114,53,tint)
			for j in range(3):
				panel(x+51+j*35,y+36,27,34,dark)
				panel(x+54+j*35,y+39,21,6,light)
		5: # Cooling reserve / service depot
			for j in range(2):
				panel(x+51+j*53,y+30,44,50,dark)
				panel(x+56+j*53,y+20,34,10,tint)
				panel(x+58+j*53,y+35,5,39,light)
			panel(x+90,y+52,20,8,tint)

func draw_equipment():
	Pixels.draw(self,"cat",26,392,3)
	label("Plant equipment",100,418,23)
	label("Major equipment requires an outage.",100,453,13,MUTED)
	label("Funds   %d Ƒ" % roundi(plant.cash),1010,453,22,GOLD)
	for i in EQUIPMENT_KEYS.size():
		var x = 20+i*310
		card(x,460,300,240,PANEL)
		Pixels.draw(self,EQUIPMENT_ICONS[i],x+12,469,2)
		label(EQUIPMENT_NAMES[i],x+43,488,18)
		for model in Plant.MODEL_NAMES.size():
			var y = 511+model*60
			Pixels.draw(self,EQUIPMENT_ICONS[i],x+14,y,2)
			if model == 1:
				panel(x+11,y+25,29,3,GOLD)
			elif model == 2:
				panel(x+9,y-3,33,3,MINT)
				panel(x+9,y-3,3,33,MINT)

func refresh_personnel(report: bool):
	var crew = plant.crew
	for i in Plant.Crew.ROLES.size():
		var role = Plant.Crew.ROLES[i]
		var member = crew.roster.get(role, {})
		var held = not member.is_empty()
		var action = staff_actions[i]
		var mode = staff_modes[i]
		action.visible = report and personnel_view
		mode.visible = report and personnel_view
		action.text = "Hire · %d Ƒ" % plant.hire_price()
		action.disabled = plant.cash < plant.hire_price()
		if held:
			if member.training:
				action.text = "Training · %d" % member.training
				action.disabled = true
			elif member.rank == 2:
				action.text = "Fully trained"
				action.disabled = true
			else:
				action.text = "Promote · %d Ƒ" % plant.training_price(member.rank)
				action.disabled = not crew.can_promote(role) or plant.cash < plant.training_price(member.rank)
		mode.disabled = not crew.available(role)
		mode.text = "Auto" if crew.autonomous(role) else "Manual"
		if held:
			mode.tooltip_text = "%s assistance: %.0f%%" % [ROLE_BENEFITS[i],100*Plant.Crew.BONUSES[member.rank]*crew.adaptation_factor(role)]
			if role == "Manager":
				mode.tooltip_text = "Assist: +%d%% positive profit; Auto: coordinate crew" % [1,2,5][member.rank]
			if member.training:
				mode.text = "Unavailable"

func draw_personnel():
	label("Personnel",28,417,26)
	var summary = "Payroll  %d Ƒ / shift" % plant.crew.payroll()
	if plant.crew.autonomous("Manager"):
		summary += "   •   Manager response bonus %.0f%%" % (100*plant.crew.manager_speed_bonus())
	label(summary,28,454,16,MUTED)
	Pixels.draw(self,"coin",965,440,3)
	label("Funds   %d Ƒ" % roundi(plant.cash),1010,453,22,GOLD)
	for i in Plant.Crew.ROLES.size():
		var role = Plant.Crew.ROLES[i]
		var member = plant.crew.roster.get(role,{})
		var x = 20+i*210
		card(x,464,200,248,PANEL)
		label(role + (" · Operating" if role in Plant.Crew.OPERATING_ROLES else " · Support"),x+12,489,15)
		if member.is_empty():
			Pixels.portrait(self,i,x+66,495,4,true)
			label("Vacant",x+12,578,17,MUTED)
			label(ROLE_BENEFITS[i],x+12,604,14,MUTED)
			continue
		Pixels.portrait(self,i,x+66,495,4,member.training>0,member.rank)
		for j in range(3):
			Pixels.rank_star(self,x+12+j*23,580,2,j<=member.rank)
		var caption = "%d Ƒ / shift" % Plant.Crew.WAGES[member.rank]
		if member.training:
			caption = "Course: %d shifts" % member.training
		elif member.adaptation:
			caption = "Adapting · −%d%%" % (member.adaptation*10)
		elif member.rank < 2:
			caption = "XP %d/%d  ·  %d Ƒ" % [member.experience,Plant.Crew.REQUIRED_SHIFTS[member.rank],Plant.Crew.WAGES[member.rank]]
		label(caption,x+12,614,14,MUTED)

func save_campaign() -> bool:
	if selecting or plant.training or is_instance_valid(tutorial) or in_shift() or save_store == null:
		return false
	if not save_store.save_manual(career_slot,plant):
		show_save_failure()
		return false
	saved_state = plant.make_snapshot()
	save_button.text = "Saved"
	update_web_leave_warning()
	return true

func save_shift_end():
	if selecting or is_instance_valid(tutorial) or save_store == null or not plant.at_report():
		return
	if save_store.save_shift_end(career_slot,plant):
		saved_state = plant.make_snapshot()
	else:
		show_save_failure()

func show_save_failure():
	var dialog = AcceptDialog.new()
	dialog.title = "Save failed"
	dialog.dialog_text = "The checkpoint could not be written. Your previous saved state is still available."
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()
