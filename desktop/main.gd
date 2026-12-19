extends Control

const Plant = preload("res://plant.gd")
const Station = preload("res://station.gd")
const Pixels = preload("res://pixels.gd")
const Menu = preload("res://main_menu.gd")
const PlantControls = preload("res://plant_controls.gd")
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
var home_button: Button
var station_button: Button
var motion_enabled := true
var selecting := true
var order: Button
var outage_button: Button
var follower: Button
var efficiency: Button
var equipment_tab: Button
var equipment_view := false
var personnel_view := false
var personnel_tab: Button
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
	station.position = Vector2(0,68)
	station.scale = Vector2(2,2)
	station.plant = plant
	add_child(station)
	play = button("Start campaign",1072,14,180,MINT,toggle)
	home_button = button("Home",584,14,78,GOLD,return_home)
	station_button = button("",327,14,247,MINT,show_rename)
	station_button.add_theme_font_size_override("font_size",15)
	emergency = button("SCRAM",1134,660,108,RED,func():
		plant.trip("Manual SCRAM")
		save_campaign()
		refresh())
	order = button("", 406, 631, 244, GOLD, func():
		if plant.outage:
			plant.refuel()
		else:
			plant.order_fuel()
		save_campaign()
		refresh())
	outage_button = button("Planned outage", 1072,14,180,GOLD,func():
		plant.open_outage()
		save_campaign()
		refresh())
	follower = button("", 696, 631, 244, MINT, func():
		plant.buy_follower()
		save_campaign()
		refresh())
	efficiency = button("", 986, 631, 244, MINT, func():
		plant.buy_efficiency()
		save_campaign()
		refresh())
	equipment_tab = button("Equipment", 755,397,190,MINT,func():
		equipment_view = not equipment_view
		personnel_view = false
		refresh())
	personnel_tab = button("Personnel", 555,397,190,GOLD,func():
		personnel_view = not personnel_view
		equipment_view = false
		refresh())
	for index in Plant.Crew.ROLES.size():
		var role = Plant.Crew.ROLES[index]
		var x = 20 + index*210
		var action = button("",x+10,620,180,MINT,func():
			if plant.crew.roster.has(role):
				plant.promote(role)
			else:
				plant.hire(role)
			save_campaign()
			refresh())
		staff_actions.append(action)
		var mode = button("",x+10,666,180,GOLD,func():
			plant.set_role_auto(role,not plant.crew.autonomous(role))
			save_campaign()
			refresh())
		staff_modes.append(mode)
	for index in EQUIPMENT_KEYS.size():
		var upgrade = button("", 38+index*310,631,270,MINT,func():
			if EQUIPMENT_KEYS[index] == "efficient":
				plant.buy_efficiency()
			else:
				plant.install_equipment(EQUIPMENT_KEYS[index])
			save_campaign()
			refresh())
		upgrade_buttons.append(upgrade)
	plant_controls = PlantControls.new()
	plant_controls.size = Vector2(1280,720)
	plant_controls.changed.connect(func(persist):
		if persist:
			save_campaign()
		refresh())
	add_child(plant_controls)
	menu = Menu.new()
	menu.position = Vector2(0,380)
	menu.size = Vector2(1280,340)
	menu.start_requested.connect(start_game)
	menu.training_requested.connect(start_training)
	menu.motion_changed.connect(func(enabled): motion_enabled = enabled)
	add_child(menu)
	motion_enabled = menu.motion
	refresh()

func start_game(game_mode: String, scenario: String, name_value: String, resume: bool):
	var next = Plant.new()
	next.mode = game_mode
	if resume:
		if not next.load_campaign():
			menu.message = "This save could not be opened."
			menu.queue_redraw()
			return
	elif not next.setup_new(game_mode,scenario,name_value):
		return
	selecting = false
	plant = next
	station.plant = plant
	save_campaign()
	refresh()

func start_training():
	selecting = false
	plant = Plant.new()
	station.plant = plant
	plant.start_training()
	refresh()

func return_home():
	if selecting:
		return
	if plant.phase == Plant.Phase.RUNNING:
		plant.toggle()
	save_campaign()
	selecting = true
	equipment_view = false
	personnel_view = false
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
		save_campaign()
		refresh()
		dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()
	field.grab_focus()
	field.select_all()

func toggle():
	equipment_view = false
	personnel_view = false
	if selecting:
		return
	elif plant.training and plant.phase in [Plant.Phase.TRIPPED,Plant.Phase.HANDOVER,Plant.Phase.EMPTY]:
		return_home()
		return
	else:
		plant.toggle()
		save_campaign()
	refresh()

func _input(event):
	if event.is_action_pressed("ui_cancel"):
		if selecting and menu.page != "home":
			menu.show_home()
		elif plant.phase in [Plant.Phase.RUNNING,Plant.Phase.PAUSED] and not selecting:
			toggle()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and plant.phase == Plant.Phase.RUNNING:
		toggle()

func _physics_process(delta):
	if selecting:
		if motion_enabled:
			station.time += delta
			station.queue_redraw()
		return
	if plant.phase == Plant.Phase.RUNNING:
		plant.tick()
		if plant.at_report():
			save_campaign()
		if plant.ticks % 4 == 0 or plant.phase != Plant.Phase.RUNNING:
			if motion_enabled:
				station.time = plant.ticks / 60.0
			refresh()

func refresh():
	var live = plant.phase == Plant.Phase.RUNNING
	play.text = ["Start shift","Pause   Esc","Resume   Esc","Next shift","Retry shift","Retry shift"][plant.phase]
	menu.visible = selecting
	home_button.visible = not selecting
	station_button.visible = not selecting
	station_button.text = plant.station_name
	station_button.tooltip_text = plant.station_name + (" · Click to rename" if plant.at_report() else "")
	station_button.disabled = not plant.at_report()
	station_button.clip_text = true
	if plant.training and plant.phase in [Plant.Phase.TRIPPED,Plant.Phase.HANDOVER,Plant.Phase.EMPTY]:
		play.text = "Campaigns"
	var report = plant.at_report()
	if not report:
		equipment_view = false
		personnel_view = false
	personnel_tab.visible = report
	personnel_tab.text = "Shift report" if personnel_view else "Personnel"
	equipment_tab.visible = report
	equipment_tab.text = "Shift report" if equipment_view else "Equipment"
	outage_button.visible = report and not plant.outage and (plant.unlocked or plant.reload_required)
	play.visible = not selecting and (not outage_button.visible or not plant.reload_required)
	outage_button.position = Vector2(1072,14) if plant.reload_required else Vector2(365,397)
	play.disabled = report and plant.reload_required
	if plant.outage:
		play.text = "Resume plant"
	order.visible = report and not equipment_view and not personnel_view
	follower.visible = report and not equipment_view and not personnel_view
	efficiency.visible = report and not equipment_view and not personnel_view
	for index in upgrade_buttons.size():
		var upgrade = upgrade_buttons[index]
		upgrade.visible = report and equipment_view and not personnel_view
		var key = EQUIPMENT_KEYS[index]
		var owned = plant.equipment_owned(key)
		var is_turbine = key == "efficient"
		upgrade.disabled = owned or not (plant.can_upgrade() if is_turbine else plant.can_install_equipment(key))
		upgrade.text = "Installed" if owned else "Install  ·  %d cr" % (Plant.Campaign.UPGRADE_PRICE if is_turbine else Plant.Campaign.EQUIPMENT_PRICE)
		if not owned and upgrade.disabled:
			if not is_turbine and not plant.outage:
				upgrade.text = "Install during outage"
			elif is_turbine and not plant.unlocked:
				upgrade.text = "Earn a shift profit"
			elif is_turbine and plant.installed_this_stop:
				upgrade.text = "Next handover"
			else:
				upgrade.text = "Unavailable"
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
	Pixels.draw(self,"cat",23,14,2)
	label("Smooth Operator",72,44,26)
	if selecting:
		label("REACTOR MANAGEMENT",347,41,16,MUTED)
		return
	var remain = ceili((Plant.DURATION-plant.ticks)/60.0)
	if plant.training:
		remain = floori(plant.ticks/60.0)
	label("TRAINING" if plant.training else ("FREE  %02d" if plant.mode == "free-play" else "SHIFT  %02d") % plant.shift,670,41,17,MUTED)
	label("%02d:%02d" % [remain/60,remain%60],820,45,29)
	if not outage_button.visible or not plant.reload_required:
		label("OFFLINE" if plant.outage else ["READY","ONLINE","PAUSED","FINISHED","TRIPPED","OFFLINE"][plant.phase],945,41,16,RED if plant.phase>=4 or plant.outage else MINT)
	if plant.at_report():
		if personnel_view:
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
	if Rect2(20,540,236,80).has_point(at_position):
		return "Core heat %.1f · Warning at 75, trip at 95" % plant.heat
	if Rect2(20,620,236,80).has_point(at_position):
		return "Pressure %.1f · Warning at 75, trip at 95" % plant.pressure
	if Rect2(1000,540,260,70).has_point(at_position):
		return "Estimated %.1f shifts to reload" % plant.estimated_shifts()
	if Rect2(1000,610,260,48).has_point(at_position):
		return "Delivered %.1f%% · Bonus target 90%%" % plant.coverage()
	return ""

func draw_sidebars():
	card(20,540,236,160,Color("302e52"))
	card(1000,540,260,160,Color("23394a"))
	for i in range(2):
		var y = 552+i*68
		var level = [plant.heat,plant.pressure][i]
		Pixels.draw(self,["heat","pressure"][i],32,y,2)
		label(["Heat","Pressure"][i],57,y+15,15)
		meter(36,y+25,level,RED if level>=75 else [GOLD,Color("b5a2ff")][i],true)
	Pixels.draw(self,"fuel",1016,552,2)
	label("Core life",1041,567,15)
	meter(1018,576,100*plant.fuel/Plant.Campaign.CYCLE_BUDGET,RED if plant.estimated_shifts()<1 else GOLD)
	Pixels.draw(self,"heart",1016,607,2)
	label("Delivery",1041,622,15)
	meter(1018,632,plant.coverage(),MINT)
	panel(1161,628,2,22,WHITE)
	Pixels.draw(self,"coin",1016,669,2)
	label("%d cr" % floori(plant.sales),1040,686,17,GOLD)

func draw_dispatch():
	card(266,540,724,160,PANEL)
	var message = "Use + and − beside the equipment to follow demand."
	var tint = WHITE
	if plant.crew.full_auto():
		if plant.fully_automated():
			var share = plant.crew_delivery if plant.crew_delivery >= 0 else plant.crew.mean_delivery()
			message = "Crew target %.0f%% of grid demand. Take over any role." % (100*share)
		else:
			message = plant.automation_blocker()
			tint = GOLD
	elif plant.linked:
		message = "The turbine follows the rods."
	if plant.phase == Plant.Phase.PAUSED:
		message = plant.reason if not plant.reason.is_empty() else "Paused · Press Esc to resume"
	elif plant.phase == Plant.Phase.HANDOVER and plant.training:
		message = "Training complete! Return to the main screen."
		tint = MINT
	elif plant.phase >= Plant.Phase.TRIPPED:
		message = plant.reason + " · Shift ended"
		tint = RED
	elif plant.fault:
		message = "Backup pump restoring flow." if plant.repair_ticks > 0 else "Pump fault · Select Backup pump on the Maintenance card."
		tint = RED
	elif maxf(plant.heat,plant.pressure) >= 75:
		message = "Plant warning · Check heat and pressure."
		tint = GOLD
	elif plant.training:
		message = "Lower rods and load to zero to cool down." if plant.cooling else "Raise rods and turbine load to start up."
	elif plant.target() > plant.export_capacity() and plant.phase == Plant.Phase.RUNNING:
		message = "Demand exceeds switchyard capacity."
		tint = GOLD
	elif plant.target()+plant.pump_draw > minf(plant.thermal_capacity(),plant.steam_capacity()) and plant.phase == Plant.Phase.RUNNING:
		message = "Demand exceeds reactor or steam capacity."
		tint = GOLD

	elif not plant.crew.full_auto() and absf(plant.output-plant.target()) < 2 and plant.phase == Plant.Phase.RUNNING:
		message = "On target! Watch the forecast for the next change."
	Pixels.draw(self,"bolt",280,550,2)
	label(message,304,565,16,tint)
	panel(282,576,692,2,BG)
	for i in range(2):
		var value = [plant.output,plant.target()][i]
		var y = 597+i*43
		var color = [MINT,GOLD][i]
		label(["Output","Demand"][i],282,y+13,15,color)
		panel(355,y,280,14,BG)
		panel(355,y,2.8*value,14,color)
		for tick in range(1,10):
			panel(355+tick*28,y,2,14,PANEL)
		label("%d%%" % roundi(value),646,y+13,16,color)
	panel(704,590,2,87,BG)
	var next = plant.period()+1
	var title = "End of shift"
	if plant.training:
		title = "Cooldown" if plant.cooling else "Startup"
	elif next < plant.profile().size():
		var seconds = ceili((next*Plant.INTERVAL-plant.ticks)/60.0)
		title = "Next %d%% in %ds" % [plant.profile()[next],seconds]
	label(title,720,608,15,MUTED)
	for i in plant.profile().size():
		var h = 0.53 * plant.profile()[i]
		var color = GOLD if i == plant.period() else (MINT if i < plant.period() else Color("697b9a"))
		if plant.training:
			h = 0.5*plant.power
			color = MINT
		panel(720+i*27,678-h,23,h,color)
	if plant_controls.selected >= 0:
		draw_string(ThemeDB.fallback_font,Vector2(282,691),plant_controls.details(plant_controls.selected),HORIZONTAL_ALIGNMENT_LEFT,692,12,MUTED)

func refresh_shop():
	order.disabled = not (plant.can_refuel() if plant.outage else plant.can_order())
	if plant.outage:
		if plant.reloaded:
			order.text = "Reload complete"
		elif not plant.reload_required and plant.estimated_shifts() > 1.01:
			order.text = "Core still has fuel"
		elif plant.order_ready:
			order.text = "Replace oldest batch"
		else:
			order.text = "Emergency  ·  %d cr" % Plant.Campaign.EMERGENCY_PRICE
	elif plant.order_ready:
		order.text = "Reload batch ready"
	elif plant.ordered:
		order.text = "Order in transit"
	else:
		order.text = "Order batch  ·  %d cr" % Plant.Campaign.RELOAD_PRICE
	for item in [follower,efficiency]:
		var owned = plant.follower if item == follower else plant.efficient
		item.disabled = owned or not plant.can_upgrade()
		item.text = "Install  ·  %d cr" % Plant.Campaign.UPGRADE_PRICE
		if owned:
			item.text = "Installed"
		elif plant.installed_this_stop or plant.phase != Plant.Phase.HANDOVER:
			item.text = "Next handover"
		elif not plant.unlocked:
			item.text = "Earn a shift profit"
		elif item.disabled:
			item.text = "Save up  ·  %d cr" % Plant.Campaign.UPGRADE_PRICE

func draw_report():
	var complete = plant.phase == Plant.Phase.HANDOVER
	var title = "Refuelling outage" if plant.outage else ("Shift complete" if complete else plant.reason)
	Pixels.draw(self,"cat",26,392,3,not complete)
	label(title,100,418,23,WHITE if complete else RED)
	var summary = "%.1f%% delivered" % plant.coverage()
	if plant.outage:
		summary = "Offline   •   No grid revenue"
		if plant.reload_required:
			summary += "   •   Reload required"
	elif plant.reload_required:
		summary += "   •   Refuelling due"
	elif not complete:
		summary += "   •   Sales retained"
	elif plant.bonus:
		summary += "   •   Bonus earned"
	if complete and not plant.outage and plant.unlocked and not (plant.efficient and plant.follower):
		summary += "   •   One installation per handover"
	label(summary,100,444,16,MUTED)
	Pixels.draw(self,"coin",965,405,4)
	label("Cash   %.2f cr" % plant.cash,1010,432,22,GOLD)
	card(20,464,344,236,PANEL)
	label("Shift statement",40,497,20)
	var entries = [
		["Grid sales",plant.sales],
		["Completion bonus",plant.bonus],
		["Upkeep",-plant.upkeep()],
		["Payroll",-plant.wages - plant.outage_wages],
		["Fuel used  ·  %.1f units" % plant.burned,-plant.burned * Plant.Campaign.FUEL_PRICE],
		["Profit",plant.profit()]]
	for i in entries.size():
		var y = 524 + i*27
		var color = MUTED
		if i == entries.size()-1:
			y += 8
			panel(40,y-29,304,2,BG)
			color = MINT if plant.profit() >= 0 else RED
		label(entries[i][0],40,y,16,color)
		draw_string(ThemeDB.fallback_font,Vector2(235,y),"%.2f cr" % entries[i][1],HORIZONTAL_ALIGNMENT_RIGHT,108,16,color)
	for i in range(3):
		var x = 386+i*290
		card(x,464,284,236,[Color("353048"),Color("223c47"),Color("283551")][i])
		Pixels.draw(self,["fuel","load","bolt"][i],x+20,485,4)
		label(["Core & reload","Turbine follower","Efficiency"][i],x+63,509,19)
	for i in range(3):
		var age = plant.batch_age[i]
		var tint = MINT if age < 0.5 else GOLD if age < 1.5 else RED
		for j in range(5):
			panel(408+i*76+j*9,543,6,26,tint)
		if plant.outage and not plant.reloaded and i == plant.batch_age.find(plant.batch_age.max()):
			panel(408+i*76,574,42,3,WHITE)
	label("Est. %.1f shifts to reload" % plant.estimated_shifts(),406,608,15,MUTED)
	label("Link turbine load to the",696,551,17)
	label("rod setting you choose.",696,576,17)
	label("Switch to manual anytime.",696,607,15,MUTED)
	label("Use 20% less fuel for",986,551,17)
	label("the same power output.",986,576,17)
	label("Applies to future shifts.",986,607,15,MUTED)

func draw_equipment():
	Pixels.draw(self,"cat",26,392,3)
	label("Plant equipment",100,418,23)
	label("Offline installations" if plant.outage else "Open a planned outage to install major equipment.",100,444,16,MUTED)
	Pixels.draw(self,"coin",965,405,4)
	label("Cash   %.0f cr" % plant.cash,1010,432,22,GOLD)
	var descriptions = [
		["Thermal capacity", "88 → 100", "Supports higher power", "Needs steam and export capacity."],
		["Steam transfer", "90 → 102", "Reduces core heat", "Helps when heat transfer limits output."],
		["Fuel used", "−20%", "Same output, less fuel", "Extends the fuel cycle."],
		["Export capacity", "82 → 100", "Sell more electricity", "Useful during high demand."]
	]
	for i in EQUIPMENT_KEYS.size():
		var x = 20+i*310
		var owned = plant.equipment_owned(EQUIPMENT_KEYS[i])
		card(x,464,300,236,Color("22463f") if owned else PANEL)
		Pixels.draw(self,EQUIPMENT_ICONS[i],x+20,485,4)
		label(EQUIPMENT_NAMES[i],x+63,510,20)
		label(descriptions[i][0],x+20,548,15,MUTED)
		label(descriptions[i][1],x+20,577,27,MINT if owned else GOLD)
		label(descriptions[i][2],x+20,601,16)
		label(descriptions[i][3],x+20,621,13,MUTED)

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
		action.text = "Hire  ·  250 cr"
		action.disabled = plant.cash < Plant.Crew.HIRE_PRICE
		if held:
			if member.training:
				action.text = "Training · %d" % member.training
				action.disabled = true
			elif member.rank == 2:
				action.text = "Master"
				action.disabled = true
			else:
				action.text = "Promote · %d cr" % Plant.Crew.PROMOTION_PRICE[member.rank]
				action.disabled = not crew.can_promote(role) or plant.cash < Plant.Crew.PROMOTION_PRICE[member.rank]
		mode.disabled = not crew.available(role)
		mode.text = "Auto" if crew.autonomous(role) else "Manual"
		if held:
			mode.tooltip_text = "%s assistance: %.0f%%" % [ROLE_BENEFITS[i],100*Plant.Crew.BONUSES[member.rank]*crew.adaptation_factor(role)]
			if member.training:
				mode.text = "Unavailable"

func draw_personnel():
	label("Personnel",28,417,26)
	var summary = "Payroll  %d cr / shift" % plant.crew.payroll()
	if plant.crew.full_auto():
		summary += "   •   Expected delivery %.0f%%" % (100*plant.crew.mean_delivery())
	label(summary,28,445,16,MUTED)
	Pixels.draw(self,"coin",965,405,4)
	label("Cash   %.0f cr" % plant.cash,1010,432,22,GOLD)
	for i in Plant.Crew.ROLES.size():
		var role = Plant.Crew.ROLES[i]
		var member = plant.crew.roster.get(role,{})
		var x = 20+i*210
		card(x,464,200,248,PANEL)
		label(role,x+12,489,18)
		if member.is_empty():
			Pixels.portrait(self,i,x+66,495,4,true)
			label("Vacant",x+12,578,17,MUTED)
			label(ROLE_BENEFITS[i],x+12,604,14,MUTED)
			continue
		Pixels.portrait(self,i,x+66,495,4,member.training>0,member.rank)
		label(member.name + "  " + Plant.Crew.LEVELS[member.rank],x+12,573,15)
		for j in range(3):
			Pixels.rank_star(self,x+12+j*23,580,2,j<=member.rank)
		var caption = "%d cr / shift" % Plant.Crew.WAGES[member.rank]
		if member.training:
			caption = "Course: %d shifts" % member.training
		elif member.adaptation:
			caption = "Adapting · −%d%%" % (member.adaptation*10)
		elif member.rank < 2:
			caption = "XP %d/%d  ·  %d cr" % [member.experience,Plant.Crew.REQUIRED_SHIFTS[member.rank],Plant.Crew.WAGES[member.rank]]
		label(caption,x+12,614,14,MUTED)

func save_campaign():
	if selecting or plant.training:
		return
	if not plant.save_campaign():
		push_warning("Could not save campaign checkpoint")
