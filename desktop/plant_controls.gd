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
const KEYS = ["dispatch_target","rods","load","flow","","repair"]
const ICONS = ["heart","rods","load","flow","bolt","heat"]
const SHORTCUTS = [[KEY_T,KEY_Y],[KEY_Q,KEY_W],[KEY_Z,KEY_X],[KEY_A,KEY_S]]
const KEY_LABELS = ["T / Y","Q / W","Z / X","A / S"]
const BENEFITS = ["Completion bonus","Power response","Fuel economy","Cooling efficiency","Electrical losses","Repair time"]

var plant
var selected := -1
var headers: Array[Button] = []
var modes: Array[Button] = []
var minus: Array[Button] = []
var plus: Array[Button] = []
var pump: Button
var manager_status: Button
var grid_sync: Button
var equipment_hotspots: Array[Button] = []
var alerts: Array[Button] = []
var challenge_choices: Array[Button] = []
var challenge_selected := -1
var selected_challenge_kind := -1
var balance_slider: HSlider
var tilt_enabled := false
var target_conditions := []
var operating_targets := {}
var tutorial_key_index := -1
var tutorial_key_direction := 0

func bounds(index: int) -> Rect2:
	match index:
		0: return Rect2(580,60,160,100)
		1: return Rect2(128,572,370,140)
		3: return Rect2(508,572,370,140)
		2: return Rect2(888,572,372,140)
		4: return Rect2(746,60,160,100)
		_: return Rect2(912,60,160,100)

# Map original plant hit regions onto the enlarged station image.
func plant_rect(rect: Rect2) -> Rect2:
	return Rect2(128 + rect.position.x * 0.9, 164 + (rect.position.y - 68) * 1.31, rect.size.x * 0.9, rect.size.y * 1.31)

func role_visible(_index: int) -> bool:
	return true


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
		var primary = index in [1,2,3]
		var header = make_button("",Rect2(rect.position+Vector2(4,4),Vector2(rect.size.x-8 if not primary else 150,22 if not primary else 34)),func():
			inspect(index),MINT,true)
		headers.append(header)
		var mode = make_button("",Rect2(rect.position+Vector2(rect.size.x-76,22 if not primary else 10),Vector2(68,28)),func():
			plant.set_role_auto(role,not plant.crew.autonomous(role))
			changed.emit(true),GOLD)
		mode.add_theme_font_size_override("font_size",12)
		modes.append(mode)
		if index == 0:
			manager_status = make_button("Staff focused",Rect2(rect.position+Vector2(12,65),Vector2(rect.size.x-24,28)),func():
				for i in plant.challenges.size():
					if plant.challenges[i].kind in [5,6]:
						challenge_selected = i
						selected_challenge_kind = plant.challenges[i].kind
						changed.emit(false)
						return,GOLD)
		if index == 4:
			grid_sync = make_button("Grid Synced",Rect2(rect.position+Vector2(12,65),Vector2(rect.size.x-24,28)),func():
				for i in plant.challenges.size():
					if plant.challenges[i].kind == 4:
						challenge_selected = i
						selected_challenge_kind = 4
						changed.emit(false)
						return,GOLD)
			continue
		if index == 5:
			pump = make_button("Repair",Rect2(rect.position+Vector2(6,58),Vector2(rect.size.x-12,36)),func():
				for i in plant.challenges.size():
					if plant.challenges[i].kind == 3:
						challenge_selected = i
						selected_challenge_kind = 3
						changed.emit(false)
						return
				plant.start_repair()
				changed.emit(false),GOLD)
			pump.add_theme_font_size_override("font_size",12)
			continue
		var button_y = 69 if primary else 58
		var button_width = rect.size.x / 2 - 8
		var button_height = 64 if primary else 36
		var left = make_button("−",Rect2(rect.position+Vector2(6,button_y),Vector2(button_width,button_height)),func(): change_value(index,-5),MINT,true)
		var right = make_button("+",Rect2(rect.position+Vector2(rect.size.x-button_width-6,button_y),Vector2(button_width,button_height)),func(): change_value(index,5),MINT,true)
		for button in [left,right]:
			button.add_theme_font_size_override("font_size",24 if primary else 19)
			for state in ["normal","hover","pressed","disabled"]:
				var style = button.get_theme_stylebox(state).duplicate()
				style.set_border_width_all(2)
				style.border_color = Color("52617d") if state == "disabled" else MINT
				button.add_theme_stylebox_override(state,style)
				button.add_theme_color_override("font_"+state+"_color",MUTED if state == "disabled" else MINT)
			button.add_theme_color_override("font_color",MINT)
		minus.append(left)
		plus.append(right)

	for kind in range(plant.CHALLENGE_TYPES.size() if plant else 10):
		var position = Vector2(140 + (kind % 5) * 225, 175 + (kind / 5) * 50)
		var color = Color("69b4ff") if kind in [2,4,7] else (GOLD if kind in [3,8,9] else MINT)
		var alert = make_button("", Rect2(position,Vector2(210,46)), func():

			for i in plant.challenges.size():
				if plant.challenges[i].kind == kind:
					challenge_selected = i
					selected_challenge_kind = kind
					break
			changed.emit(false), color)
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
			if tutorial_key_index >= 0 and (index != tutorial_key_index or (tutorial_key_direction != 0 and (-1 if direction == 0 else 1) != tutorial_key_direction)):
				return
			change_value(index, -5 if direction == 0 else 5)
			get_viewport().set_input_as_handled()
			return

func can_adjust(index: int) -> bool:
	if plant.phase not in [plant.Phase.READY,plant.Phase.RUNNING]:
		return false
	if plant.crew.autonomous(Crew.ROLES[index]) and not plant.training:
		return false
	if index == 0:
		return false
	return true

func change_value(index: int, delta: int):
	if not can_adjust(index):
		return
	var key = KEYS[index]
	var current = int(plant.get(key))
	var value = clampi((ceili(current / 5.0) if delta > 0 else floori(current / 5.0)) * 5 if current % 5 != 0 else current + delta, 0, 100)
	match index:
		0: plant.adjust_dispatch(value)
		_: plant.adjust(key,value)
	changed.emit(false)

func refresh(current):
	var plant_changed = plant != current
	plant = current
	var conditions: Array = plant.operating_target_conditions() if plant.phase == plant.Phase.READY else [plant.period()]
	if plant_changed or conditions != target_conditions:
		target_conditions = conditions
		operating_targets = plant.operating_targets()
	var controllable = plant.phase in [plant.Phase.READY,plant.Phase.RUNNING,plant.Phase.PAUSED]
	for i in Crew.ROLES.size():
		var role = Crew.ROLES[i]
		var member = plant.crew.roster.get(role,{})
		headers[i].visible = role_visible(i)
		modes[i].visible = role_visible(i)
		headers[i].tooltip_text = details(i)
		if i in [1,2,3] and not operating_targets.is_empty():
			headers[i].tooltip_text += " · Ideal %d%%" % operating_targets[KEYS[i]]
		equipment_hotspots[i].tooltip_text = details(5 if i==3 and plant.fault else i)
		modes[i].text = "Player" if member.is_empty() else ("Course" if member.training else ("Auto" if plant.crew.autonomous(role) else "Assist"))
		var order = plant.crew_orders.get(role,{})
		if plant.crew.autonomous(role) and not order.is_empty() and order.due >= plant.ticks:
			modes[i].text = "Auto %ds" % ceili(float(order.due-plant.ticks)/plant.HZ)
		modes[i].disabled = not controllable or plant.training or not plant.crew.available(role) or (plant.phase != plant.Phase.READY and not plant.crew.autonomous(role))
		modes[i].tooltip_text = "Choose Assist or Auto before starting; take over Auto at any time."
		if i < 4:
			minus[i].visible = role_visible(i) and i != 0
			plus[i].visible = role_visible(i) and i != 0
			var enabled = can_adjust(i)
			minus[i].disabled = not enabled or plant.get(KEYS[i]) <= 0
			plus[i].disabled = not enabled or plant.get(KEYS[i]) >= 100
	manager_status.visible = role_visible(0)
	manager_status.disabled = plant.phase != plant.Phase.RUNNING or not plant.challenges.any(func(event): return event.kind in [5,6])
	manager_status.text = "Staff focused" if manager_status.disabled else "Crew event"
	grid_sync.visible = role_visible(4)
	grid_sync.disabled = plant.phase != plant.Phase.RUNNING or not plant.grid_fault()
	grid_sync.text = "Sync Grid" if plant.grid_fault() else "Grid Synced"
	pump.visible = role_visible(5)
	pump.disabled = not (plant.phase == plant.Phase.RUNNING and plant.fault and plant.repair_ticks == 0)
	pump.text = "Repairing" if plant.repair_ticks > 0 else ("Repair pump" if plant.fault else "Pump healthy")
	if not valid_challenge_selection():
		challenge_selected = -1
	for kind in alerts.size():
		var active = false
		for event in plant.challenges:
			if event.kind == kind:
				active = true
				var remaining = ceili(float(plant.challenge_window(kind)-event.age)/plant.HZ)
				alerts[kind].text = "%s · %s" % [["Reactor timing","Turbine pattern","Electrical diagnosis","⚒ Pump repair","⚡ Grid resync","Crew priorities","Dispatch forecast","Circuit routing","Valve sequence","Parts inspection"][kind], "%ds" % remaining if remaining > 0 else "Overdue"]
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
			var choices = [["", "Stop", ""], ["Blue", "Gold", "Mint"], ["Reduce load", "Check sensor", "Increase flow"], ["Raise power","Restore pump","Reduce coolant"], ["− Dial","Hold","+ Dial"], ["2 · Medium", "3 · Low", "1 · Urgent"], ["Falling", "Steady", "Rising"], ["Route A", "Route B", "Route C"], ["Valve A", "Valve B", "Valve C"], ["Part A", "Part B", "Part C"]]
			button.text = choices[kind][choice]
	queue_redraw()

func details(index: int) -> String:
	var role = Crew.ROLES[index]
	var member = plant.crew.roster.get(role,{})
	if member.is_empty():
		return role + " · Player-operated · Hire staff at handover"
	if member.training:
		return role + " · Course in progress"
	var expertise = "%d / 3 stars" % (member.rank + 1)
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
		var prompt = ["Stop the marker in the gold zone", "Repeat the color pattern", "Sensor reading disagrees with stable output. What should you check?", "Coolant pump failed. Choose the corrective action.", "Keep the dial inside the blue range for 3 seconds.", "Select requests in order: urgent, medium, low.", "Compare current and next demand: falling, steady or rising?", "Choose the continuous route that avoids the fault.", "Repeat the valve sequence: A, C, B.", "Select the part with the worn marking."][event.kind]
		text_at("Maintenance recommends restoring the pump." if event.kind == 3 and plant.crew.assist("Maintenance") > 0 else prompt,394,249,15,WHITE)
		text_at("Time left: %ds" % maxi(0, ceili(float(plant.challenge_window(event.kind)-event.age)/plant.HZ)),394,272,13,MUTED)
		if event.has("last_failure") and event.age - event.last_failure < 3 * plant.HZ:
			text_at("Incorrect · retry",735,272,13,RED)
		if event.kind == 0:
			draw_rect(Rect2(555,267,200,9),PANEL)
			draw_rect(Rect2(640,265,30,13),GOLD)
			draw_rect(Rect2(555+200*(event.age % (2*plant.HZ))/float(2*plant.HZ),263,3,17),WHITE)
		elif event.kind == 4:
			draw_rect(Rect2(560,281,220,12),PANEL)
			draw_rect(Rect2(670-2.2*plant.balance_width(),281,4.4*plant.balance_width(),12),Color("69b4ff"))
			draw_rect(Rect2(560+2.2*event.dial,278,3,18),WHITE)
			text_at("%.1f / 3s" % (event.held / float(plant.HZ)),790,292,13,MINT)
		elif event.kind == 6:
			var period = plant.period()
			text_at("Demand: %d → %d" % [plant.profile()[period],plant.profile()[mini(period+1,plant.profile().size()-1)]],570,294,15,MINT)
		elif event.kind == 7:
			for route in range(3):
				var y = 274 + route * 9
				var safe = route == event.get("answer", 0)
				draw_line(Vector2(570,y),Vector2(760,y),MINT if safe else RED,2)
				text_at("ABC"[route],550,y+4,11,WHITE)
				if not safe:
					text_at("×",660,y+4,11,RED)
		elif event.kind == 9:
			for part in range(3):
				var x = 570 + part * 70
				draw_rect(Rect2(x,272,40,22),PANEL)
				text_at("ABC"[part],x+4,288,12,WHITE)
				if part == event.get("answer",0):
					draw_line(Vector2(x+20,275),Vector2(x+35,291),GOLD,3)
		elif event.kind in [5,8]:
			text_at("Step %d of 3" % (event.step+1),650,294,13,MINT)
		elif event.kind == 1:
			text_at("Step %d of 3" % (event.step+1),650,272,13,MINT)
			for i in range(3):
				var color = [Color("569bff"), MINT, GOLD][i]
				draw_rect(Rect2(570+i*25,280,18,14),color)
	if not plant.challenge_results.is_empty():
		var result = plant.challenge_results.back()
		if plant.ticks - result.tick < 5 * plant.HZ:
			var effect = {"Perfect": "+3% output", "Successful": "resolved", "Failed": "−5% output"}[result.outcome]
			if result.kind in [5, 6]:
				effect = "No reward" if result.outcome == "Failed" else "Crew response +10%"
			elif result.kind == 9:
				effect = "No reward" if result.outcome == "Failed" else "Upkeep −2%"
			var feedback = "%s · %s · %s" % [plant.CHALLENGE_TYPES[result.kind].capitalize(), result.outcome, effect]
			text_at(feedback,490,205,17,RED if result.outcome == "Failed" else MINT)
	if selected >= 0:
		draw_rect(Rect2(128,535,860,25),BG)
		text_at(details(selected),138,553,13,WHITE)
	for index in Crew.ROLES.size():
		var rect = bounds(index)
		var x = rect.position.x
		var y = rect.position.y
		var role = Crew.ROLES[index]
		var member = plant.crew.roster.get(role,{})
		var tint = GOLD if selected == index else (RED if index == 5 and plant.fault else Color("52617d"))
		draw_rect(rect,PANEL)
		draw_rect(Rect2(rect.position,Vector2(rect.size.x,2)),tint)
		if index in [0,4,5]:
			if member.is_empty():
				Pixels.draw(self,ICONS[index],int(x+8),int(y+3),2)
			else:
				Pixels.portrait(self,index,int(x+8),int(y+3),1,member.training>0,member.rank)
			text_at(role,x+28,y+18,14)
			if member.is_empty():
				text_at("Player",x+8,y+38,11,MUTED)
			else:
				for j in range(3):
					Pixels.rank_star(self,x+8+j*15,y+29,1,j<=member.rank)
			if index == 5:
				text_at("Pump fault" if plant.fault else "No fault",x+8,y+54,12,RED if plant.fault else MUTED)
			continue
		if member.is_empty():
			Pixels.draw(self,ICONS[index],int(x+13),int(y+12),3)
		else:
			Pixels.portrait(self,index,int(x+8),int(y+4),2,member.training>0,member.rank)
		text_at(role,x+46,y+22,16)
		if not member.is_empty():
			for j in range(3):
				Pixels.rank_star(self,x+46+j*15,y+25,1,j<=member.rank)
		if not OS.has_feature("mobile"):
			text_at(KEY_LABELS[index],x+rect.size.x-128,y+29,12,MUTED)
		var value = int(plant.get(KEYS[index]))
		var bar = Rect2(x+6,y+41,rect.size.x-12,22)
		draw_rect(bar,BG)
		draw_rect(Rect2(bar.position,Vector2(bar.size.x*value/100.0,bar.size.y)),Color("346e68"))
		if not operating_targets.is_empty():
			var goal: int = operating_targets[KEYS[index]]
			var marker_x = clampf(bar.position.x + bar.size.x * goal / 100.0, bar.position.x + 2, bar.end.x - 2)
			draw_rect(Rect2(marker_x-2,bar.position.y,4,bar.size.y),GOLD)
			text_at("Ideal %d%%" % goal,bar.end.x-75,bar.position.y+16,12,GOLD)
		draw_string(ThemeDB.fallback_font,Vector2(bar.position.x,bar.position.y+16),"%d%%" % value,HORIZONTAL_ALIGNMENT_CENTER,bar.size.x,14,WHITE)
