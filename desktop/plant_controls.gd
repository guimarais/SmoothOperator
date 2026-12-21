extends Control

signal changed(persist: bool)

const Pixels = preload("res://pixels.gd")
const Crew = preload("res://crew.gd")
const BG = Color("101629")
const PANEL = Color("202e48")
const WHITE = Color("f5f2e7")
const MUTED = Color("acbcd3")
const MINT = Color("67e4c4")
const GOLD = Color("ffbe70")
const RED = Color("ff8379")
const KEYS = ["dispatch_target","rods","load","flow","export_setting","repair"]
const LABELS = ["Crew target","Control rods","Turbine load","Coolant flow","Grid export","Pump repair"]
const ICONS = ["heart","rods","load","flow","bolt","heat"]
const SHORTCUTS = [[KEY_T,KEY_Y],[KEY_Q,KEY_W],[KEY_Z,KEY_X],[KEY_A,KEY_S],[KEY_C,KEY_V]]
const KEY_LABELS = ["T / Y","Q / W","Z / X","A / S","C / V"]
const BENEFITS = ["Completion bonus","Power response","Fuel economy","Cooling efficiency","Electrical losses","Repair time"]

var plant
var selected := -1
var headers: Array[Button] = []
var modes: Array[Button] = []
var minus: Array[Button] = []
var plus: Array[Button] = []
var pump: Button
var follower: Button
var equipment_hotspots: Array[Button] = []
var alerts: Array[Button] = []
var challenge_choices: Array[Button] = []
var challenge_selected := -1
var selected_challenge_kind := -1
var balance_slider: HSlider
var tilt_enabled := false

func bounds(index: int) -> Rect2:
	match index:
		0: return Rect2(752,604,270,104)
		1: return Rect2(128,388,280,202)
		3: return Rect2(418,388,280,202)
		2: return Rect2(708,388,280,202)
		4: return Rect2(998,388,262,100)
		_: return Rect2(998,494,262,96)

# The plant drawing occupies the area to the right of the station rail.
func plant_rect(rect: Rect2) -> Rect2:
	return Rect2(128 + rect.position.x * 0.9, rect.position.y, rect.size.x * 0.9, rect.size.y)

func role_visible(index: int) -> bool:
	if index < 4 or plant.phase == plant.Phase.READY or selected == index:
		return true
	if index == 5:
		return plant.fault
	for event in plant.challenges:
		if plant.CHALLENGE_ROLES[event.kind] == "Electrician":
			return true
	return false

func make_button(title: String, rect: Rect2, action: Callable, color := MINT, transparent := false) -> Button:
	var item = Button.new()
	item.text = title
	item.position = rect.position
	item.size = rect.size
	item.add_theme_font_size_override("font_size",15)
	item.add_theme_color_override("font_color",BG)
	item.add_theme_color_override("font_hover_color",BG)
	item.add_theme_color_override("font_pressed_color",BG)
	item.add_theme_color_override("font_disabled_color",MUTED)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style = StyleBoxFlat.new()
		style.set_corner_radius_all(5)
		style.bg_color = color if state == "normal" else color.lightened(0.13)
		if state == "disabled":
			style.bg_color = Color("29334a")
		if transparent:
			style.bg_color = Color.TRANSPARENT if state in ["normal","disabled"] else Color("ffffff13")
		if state == "focus":
			style.bg_color = Color.TRANSPARENT
			style.set_border_width_all(2)
			style.border_color = WHITE
		item.add_theme_stylebox_override(state,style)
	item.pressed.connect(action)
	add_child(item)
	return item

func inspect(index: int):
	selected = -1 if selected == index else index
	changed.emit(false)

func _ready():
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var equipment_rects = [
		Rect2(264,116,94,44), Rect2(110,187,115,148),
		Rect2(520,228,138,88), Rect2(239,280,65,58),
		Rect2(879,295,352,57), Rect2(698,223,125,110)
	]
	for index in Crew.ROLES.size():
		var hotspot = make_button("",plant_rect(equipment_rects[index]),func():
			inspect(5 if index == 3 and plant.fault else index),MINT,true)
		equipment_hotspots.append(hotspot)
	for index in Crew.ROLES.size():
		var rect = bounds(index)
		var role = Crew.ROLES[index]
		var header = make_button("",Rect2(rect.position+Vector2(4,4),Vector2(150,49)),func():
			inspect(index),MINT,true)
		headers.append(header)
		var mode = make_button("",Rect2(rect.position+Vector2(rect.size.x-82,10),Vector2(70,30)),func():
			plant.set_role_auto(role,not plant.crew.autonomous(role))
			changed.emit(true),GOLD)
		mode.add_theme_font_size_override("font_size",13)
		modes.append(mode)
		if index == 5:
			pump = make_button("Backup pump",Rect2(rect.position+Vector2(12,65),Vector2(rect.size.x-24,28)),func():
				for i in plant.challenges.size():
					if plant.challenges[i].kind == 3:
						challenge_selected = i
						selected_challenge_kind = 3
						changed.emit(false)
						return
				plant.start_repair()
				changed.emit(false),GOLD)
			continue
		var button_y = 63 if index in [0,4] else 85
		var button_height = 44 if OS.has_feature("mobile") else 34
		if index in [0,4]:
			button_height = mini(button_height, 34)
		minus.append(make_button("",Rect2(rect.position+Vector2(4,button_y),Vector2(rect.size.x/2-4,button_height)),func(): change_value(index,-5),MINT,true))
		plus.append(make_button("",Rect2(rect.position+Vector2(rect.size.x/2,button_y),Vector2(rect.size.x/2-4,button_height)),func(): change_value(index,5),MINT,true))
	var alert_positions = [Vector2(140,76), Vector2(365,76), Vector2(590,76), Vector2(815,76), Vector2(1040,76)]
	for kind in range(5):
		var alert = make_button("", Rect2(alert_positions[kind],Vector2(210,46)), func():
			for i in plant.challenges.size():
				if plant.challenges[i].kind == kind:
					challenge_selected = i
					selected_challenge_kind = kind
					break
			changed.emit(false), [GOLD, MINT, Color("69b4ff"), GOLD, Color("69b4ff")][kind])
		alerts.append(alert)
	for choice in range(3):
		var option = make_button("", Rect2(394+choice*165,305,155,38), func():
			if valid_challenge_selection():
				plant.challenge_action(challenge_selected,choice)
			if not valid_challenge_selection():
				challenge_selected = -1
			changed.emit(true), MINT)
		challenge_choices.append(option)
	balance_slider = HSlider.new()
	balance_slider.position = Vector2(560,280)
	balance_slider.size = Vector2(220,16)
	balance_slider.max_value = 100
	balance_slider.step = 0.1
	balance_slider.modulate = Color(1,1,1,0.65)
	balance_slider.value_changed.connect(func(value):
		if valid_challenge_selection() and selected_challenge_kind == 4:
			plant.adjust_balance(challenge_selected, value-plant.challenges[challenge_selected].dial)
			changed.emit(false))
	add_child(balance_slider)
	balance_slider.hide()
	var turbine = bounds(2)
	follower = make_button("",Rect2(turbine.position+Vector2(144,156),Vector2(124,32)),func():
		plant.set_link(not plant.linked)
		changed.emit(true),GOLD)
	follower.add_theme_font_size_override("font_size",12)

func valid_challenge_selection() -> bool:
	return plant != null and challenge_selected >= 0 and challenge_selected < plant.challenges.size() and plant.challenges[challenge_selected].kind == selected_challenge_kind

func _process(delta: float):
	if not tilt_enabled or not OS.has_feature("mobile") or not is_visible_in_tree() or challenge_selected < 0 or selected_challenge_kind != 4:
		return
	if not valid_challenge_selection() or plant.phase != plant.Phase.RUNNING:
		return
	var tilt = Input.get_accelerometer().x
	if absf(tilt) > 0.2:
		plant.adjust_balance(challenge_selected, clampf(tilt, -4.0, 4.0)*delta*8.0)

func _unhandled_key_input(event: InputEvent):
	if not is_visible_in_tree() or not plant or not event is InputEventKey or not event.pressed:
		return
	if valid_challenge_selection() and selected_challenge_kind == 4 and event.keycode in [KEY_LEFT,KEY_RIGHT]:
		plant.adjust_balance(challenge_selected, -5 if event.keycode == KEY_LEFT else 5)
		changed.emit(false)
		get_viewport().set_input_as_handled()
		return
	for index in SHORTCUTS.size():
		var direction = SHORTCUTS[index].find(event.keycode)
		if direction >= 0:
			change_value(index, -5 if direction == 0 else 5)
			get_viewport().set_input_as_handled()
			return

func can_adjust(index: int) -> bool:
	if plant.phase not in [plant.Phase.READY,plant.Phase.RUNNING]:
		return false
	if plant.crew.autonomous(Crew.ROLES[index]) and not plant.training:
		return false
	if index == 0:
		if plant.training:
			return false
		if not (plant.crew.autonomous("Operator") or plant.crew.autonomous("Turbineer") or plant.crew.autonomous("AuxOp") or plant.crew.autonomous("Electrician")):
			return false
	return not (index == 2 and plant.linked)

func change_value(index: int, delta: int):
	if not can_adjust(index):
		return
	var key = KEYS[index]
	var value = clampi(int(plant.get(key))+delta,0,100)
	match index:
		0: plant.adjust_dispatch(value)
		4: plant.adjust_export(value)
		_: plant.adjust(key,value)
	changed.emit(false)

func refresh(current):
	plant = current
	var controllable = plant.phase in [plant.Phase.READY,plant.Phase.RUNNING,plant.Phase.PAUSED]
	for i in Crew.ROLES.size():
		var role = Crew.ROLES[i]
		var member = plant.crew.roster.get(role,{})
		headers[i].visible = role_visible(i)
		modes[i].visible = role_visible(i)
		headers[i].tooltip_text = details(i)
		equipment_hotspots[i].tooltip_text = details(5 if i==3 and plant.fault else i)
		modes[i].text = "Player" if member.is_empty() else ("Course" if member.training else ("Auto" if plant.crew.autonomous(role) else "Assist"))
		var order = plant.crew_orders.get(role,{})
		if plant.crew.autonomous(role) and not order.is_empty() and order.due >= plant.ticks:
			modes[i].text = "Auto %ds" % ceili(float(order.due-plant.ticks)/plant.HZ)
		modes[i].disabled = not controllable or plant.training or not plant.crew.available(role) or (plant.phase != plant.Phase.READY and not plant.crew.autonomous(role))
		modes[i].tooltip_text = "Choose Assist or Auto before starting; take over Auto at any time."
		if i < 5:
			minus[i].visible = role_visible(i)
			plus[i].visible = role_visible(i)
			var enabled = can_adjust(i)
			minus[i].disabled = not enabled or plant.get(KEYS[i]) <= 0
			plus[i].disabled = not enabled or plant.get(KEYS[i]) >= 100
	pump.visible = role_visible(5)
	pump.disabled = not (plant.phase == plant.Phase.RUNNING and plant.fault and plant.repair_ticks == 0)
	pump.text = "Repairing..." if plant.repair_ticks > 0 else ("Backup pump" if plant.fault else "Pump healthy")
	follower.visible = plant.follower and not plant.crew.autonomous("Turbineer")
	follower.text = "Linked" if plant.linked else "Link turbine"
	follower.disabled = plant.phase not in [plant.Phase.READY,plant.Phase.RUNNING]
	if not valid_challenge_selection():
		challenge_selected = -1
	for kind in alerts.size():
		var active = false
		for event in plant.challenges:
			if event.kind == kind:
				active = true
				var remaining = ceili(float(plant.challenge_window(kind)-event.age)/plant.HZ)
				alerts[kind].text = "%s · %s" % [["Reactor timing","Turbine pattern","Electrical diagnosis","⚒ Pump repair","⚡ Grid resync"][kind], "%ds" % remaining if remaining > 0 else "Overdue"]
		alerts[kind].visible = active and controllable
		alerts[kind].modulate = Color(1,1,1, 0.85 + 0.15 * absf(sin(float(plant.ticks) / 18.0)))
	balance_slider.visible = challenge_selected >= 0 and selected_challenge_kind == 4 and controllable
	if balance_slider.visible:
		balance_slider.editable = plant.phase == plant.Phase.RUNNING
		balance_slider.set_value_no_signal(plant.challenges[challenge_selected].dial)
	for choice in challenge_choices.size():
		var button = challenge_choices[choice]
		button.visible = challenge_selected >= 0 and controllable
		button.disabled = plant.phase != plant.Phase.RUNNING
		if button.visible:
			var kind = plant.challenges[challenge_selected].kind
			button.visible = kind != 0 or choice == 1
			button.text = [["", "Stop", ""], ["Blue", "Gold", "Mint"], ["Reduce load", "Check sensor", "Increase flow"], ["Raise power","Restore pump","Reduce coolant"], ["− Dial","Hold","+ Dial"]][kind][choice]
	queue_redraw()

func details(index: int) -> String:
	var role = Crew.ROLES[index]
	var member = plant.crew.roster.get(role,{})
	if member.is_empty():
		return role + " · Player-operated · Hire staff at handover"
	if member.training:
		return role + " · Course in progress"
	var expertise = Crew.LEVELS[member.rank]
	if plant.crew.autonomous(role):
		var order = plant.crew_orders.get(role, {})
		var status = "Responding in %ds" % ceili(float(order.due-plant.ticks)/plant.HZ) if not order.is_empty() and order.due >= plant.ticks else "Autonomous"
		return "%s · %s · %s%s" % [role,expertise,status," · Crew speed +%.0f%%" % (100*plant.crew.manager_speed_bonus()) if role == "Manager" else ""]
	if role == "Manager":
		return "%s · %s · Shift profit +%d%% when planned in Assist" % [role, expertise, [1,2,5][member.rank]]
	return "%s · %s · %s +%.0f%%%s" % [role,expertise,BENEFITS[index],100*plant.crew.assist(role)," · Crew speed +%.0f%%" % (100*plant.crew.manager_speed_bonus()) if role == "Manager" else ""]

func text_at(text: String, x: float, y: float, size := 15, color := WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw():
	if not plant:
		return
	if valid_challenge_selection():
		var event = plant.challenges[challenge_selected]
		draw_rect(Rect2(380,225,520,125),BG)
		var prompt = ["Stop the marker in the gold zone", "Repeat the color pattern", "Sensor reading disagrees with stable output. What should you check?", "Coolant pump failed. Choose the corrective action.", "Keep the dial inside the blue range for 3 seconds."][event.kind]
		text_at("Maintenance recommends restoring the pump." if event.kind == 3 and plant.crew.assist("Maintenance") > 0 else prompt,394,249,15,WHITE)
		text_at("Time left: %ds" % maxi(0, ceili(float(plant.challenge_window(event.kind)-event.age)/plant.HZ)),394,272,13,MUTED)
		if event.kind == 0:
			draw_rect(Rect2(555,267,200,9),PANEL)
			draw_rect(Rect2(640,265,30,13),GOLD)
			draw_rect(Rect2(555+200*(event.age % (2*plant.HZ))/float(2*plant.HZ),263,3,17),WHITE)
		elif event.kind == 4:
			draw_rect(Rect2(560,281,220,12),PANEL)
			draw_rect(Rect2(670-2.2*plant.balance_width(),281,4.4*plant.balance_width(),12),Color("69b4ff"))
			draw_rect(Rect2(560+2.2*event.dial,278,3,18),WHITE)
			text_at("%.1f / 3s" % (event.held / float(plant.HZ)),790,292,13,MINT)
		elif event.kind == 1:
			text_at("Step %d of 3" % (event.step+1),650,272,13,MINT)
			for i in range(3):
				var color = [Color("569bff"), MINT, GOLD][i]
				draw_rect(Rect2(570+i*25,280,18,14),color)
	if not plant.challenge_results.is_empty():
		var result = plant.challenge_results.back()
		if plant.ticks - result.tick < 5 * plant.HZ:
			var effect = {"Perfect": "+3% output", "Successful": "normal output", "Failed": "−5% output"}[result.outcome]
			var feedback = "%s · %s · %s" % [plant.CHALLENGE_TYPES[result.kind].capitalize(), result.outcome, effect]
			text_at(feedback,490,205,17,RED if result.outcome == "Failed" else MINT)
	if selected >= 0:
		draw_rect(Rect2(128,359,860,25),BG)
		text_at(details(selected),138,377,13,WHITE)
	for index in Crew.ROLES.size():
		if not role_visible(index):
			var empty_rect = bounds(index)
			draw_rect(empty_rect,PANEL)
			Pixels.draw(self,ICONS[index],int(empty_rect.position.x+13),int(empty_rect.position.y+14),3)
			text_at(Crew.ROLES[index],empty_rect.position.x+46,empty_rect.position.y+26,15,MUTED)
			text_at("No active event",empty_rect.position.x+46,empty_rect.position.y+53,13,MUTED)
			continue
		var rect = bounds(index)
		var x = rect.position.x
		var y = rect.position.y
		var role = Crew.ROLES[index]
		var member = plant.crew.roster.get(role,{})
		var tint = GOLD if selected == index else (RED if index == 5 and plant.fault else Color("52617d"))
		draw_rect(rect,PANEL)
		draw_rect(Rect2(rect.position,Vector2(rect.size.x,2)),tint)
		var anchors = [180,168,594,270,1110,765]
		if index in [1,2,3]:
			var anchor = Vector2(128 + anchors[index]*0.9,366)
			draw_rect(Rect2(anchor-Vector2(3,3),Vector2(6,6)),tint)
			draw_line(anchor,Vector2(anchor.x,378),tint,2)
			draw_line(Vector2(anchor.x,378),Vector2(rect.get_center().x,y),tint,2)
		if member.is_empty():
			Pixels.draw(self,ICONS[index],int(x+13),int(y+14),3)
		else:
			Pixels.portrait(self,index,int(x+8),int(y+5),2,member.training>0,member.rank)
		text_at(role,x+46,y+22,16)
		text_at("Player-controlled" if member.is_empty() else Crew.LEVELS[member.rank],x+46,y+42,12,MUTED)
		if index == 5:
			text_at("Pump fault" if plant.fault else "Systems ready",x+12,y+60,14,RED if plant.fault else MINT)
			continue
		var value = int(plant.get(KEYS[index]))
		var title = LABELS[index]
		var compact = index in [0,4]
		var control_y = y+88 if compact else y+114
		text_at(title,x+12,y+60,13,MUTED)
		if not OS.has_feature("mobile"):
			text_at(KEY_LABELS[index],x+rect.size.x-60,y+60,12,MUTED)
		text_at("−",x+14,control_y,24,MINT)
		text_at("+",x+rect.size.x-30,control_y,24,MINT)
		draw_string(ThemeDB.fallback_font,Vector2(x+56,control_y),"%d%%" % value,HORIZONTAL_ALIGNMENT_CENTER,rect.size.x-112,22,WHITE)
		if compact:
			continue
		var goal = plant.target()
		match index:
			1,3: goal = mini(100,goal+5)
			4: goal = 100
		if plant.training and plant.cooling:
			goal = 55 if index==3 else (100 if index==4 else 0)
		var width = 120 if index==2 and follower.visible else rect.size.x-24
		draw_rect(Rect2(x+12,y+156,width,12),BG)
		draw_rect(Rect2(x+12,y+156,width*value/100.0,12),MINT)
		draw_rect(Rect2(x+12+width*goal/100.0-1,y+152,2,20),GOLD)

		if index in [1,2,3]:
			text_at("Target %d%%" % goal,x+12,y+190,13,MUTED)
