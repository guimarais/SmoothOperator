extends Control

const Pixels = preload("res://pixels.gd")
const Plant = preload("res://plant.gd")
const TITLES = ["Screen and objectives","Reactor operation","Coolant management","Turbine and electricity","Equipment events","Crew and planning","Fuel and refuelling","Practice shift","Startup","Shutdown"]
const BG = Color("101629")
const WHITE = Color("f5f2e7")
const MINT = Color("67e4c4")
const GOLD = Color("ffbe70")
var game
var level := -1
var step := 0
var prompt := ""
var buttons: Array[Button] = []
var highlight := Rect2()
var completed: Array[int] = []
var blockers: Array[Control] = []
var gated_focus := {}
var tour_value := 0
var freeze_simulation := false
var guided_period := 0
var guided_finished := false
const PROGRESS_PATH = "user://tutorial-progress.cfg"

func _ready():
	size = Vector2(1280,720)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var progress = ConfigFile.new()
	if progress.load(PROGRESS_PATH) == OK:
		for value in progress.get_value("tutorial", "completed", []):
			if value is int and value >= 0 and value < TITLES.size() and value not in completed:
				completed.append(value)
	for i in range(4):
		var blocker = Control.new()
		blocker.mouse_filter = Control.MOUSE_FILTER_STOP
		add_child(blocker)
		blockers.append(blocker)
	show_levels()

func save_progress():
	var progress = ConfigFile.new()
	progress.set_value("tutorial", "completed", completed)
	progress.save(PROGRESS_PATH)

func _exit_tree():
	restore_focus()

func block_except(area: Rect2):
	restore_focus()
	gate_focus(game, area)
	var rectangles = [Rect2(0,0,1280,area.position.y), Rect2(0,area.end.y,1280,720-area.end.y), Rect2(0,area.position.y,area.position.x,area.size.y), Rect2(area.end.x,area.position.y,1280-area.end.x,area.size.y)]
	for i in range(blockers.size()):
		blockers[i].position = rectangles[i].position
		blockers[i].size = rectangles[i].size
		blockers[i].show()

func clear_blockers():
	restore_focus()
	for blocker in blockers:
		blocker.hide()
	game.plant_controls.tutorial_key_index = -1
	game.plant_controls.set_process_unhandled_key_input(false)

func gate_focus(node: Node, area: Rect2):
	if node == self:
		return
	if node is Control and node.focus_mode != Control.FOCUS_NONE:
		gated_focus[node] = node.focus_mode
		var rect: Rect2 = game.get_global_transform_with_canvas().affine_inverse() * node.get_global_rect()
		node.focus_mode = Control.FOCUS_ALL if area.has_area() and area.intersects(rect) else Control.FOCUS_NONE
	for child in node.get_children():
		gate_focus(child, area)

func restore_focus():
	for node in gated_focus:
		if is_instance_valid(node):
			node.focus_mode = gated_focus[node]
	gated_focus.clear()

func clear_buttons():
	for item in buttons:
		item.hide()
		item.queue_free()
	buttons.clear()

func action(text: String, rect: Rect2, callback: Callable):
	var button = Button.new()
	button.text = text
	button.position = rect.position
	button.size = rect.size
	button.add_theme_font_size_override("font_size",14 if rect.size.x < 140 else 18)
	button.add_theme_color_override("font_color",BG)
	button.add_theme_color_override("font_hover_color",BG)
	for state in ["normal","hover","pressed"]:
		var style = StyleBoxFlat.new()
		style.bg_color = MINT if state == "normal" else MINT.lightened(0.15)
		style.set_corner_radius_all(7)
		button.add_theme_stylebox_override(state,style)
	button.pressed.connect(callback)
	add_child(button)
	buttons.append(button)

func show_levels():
	freeze_simulation = false
	game.core_view.visible = false
	game.personnel_view = false
	clear_blockers()
	block_except(Rect2())
	level = -1
	game.plant.phase = Plant.Phase.READY
	game.plant_controls.set_process_unhandled_key_input(false)
	game.refresh()
	clear_buttons()
	for i in range(TITLES.size()):
		action("%d · %s%s" % [i+1,TITLES[i]," ✓" if i in completed else ""],Rect2(230+i%2*420,175+(i/2)*94,394,70),func(): start_level(i))
	action("Exit tutorial",Rect2(24,640,180,48),game.return_home)
	queue_redraw()

func start_level(index: int):
	level = index
	step = 0
	freeze_simulation = false
	game.core_view.visible = false
	game.personnel_view = false
	game.plant = Plant.new()
	game.plant_controls.challenge_selected = -1
	game.plant.station_name = "Training station"
	game.station.plant = game.plant
	game.plant.cash = 1000
	if index == 0:
		freeze_simulation = true
		for role in Plant.Crew.ROLES:
			game.plant.crew.hire(role)
	elif index in [8, 9]:
		game.plant.start_training()
		game.plant.phase = Plant.Phase.READY
		if index == 8:
			game.plant.flow = 0
		else:
			game.plant.cooling = true
			game.plant.rods = 50
			game.plant.flow = 60
			game.plant.load = 45
			game.plant.power = 50
			game.plant.heat = 55
			game.plant.pressure = 50
	elif index in [5, 6]:
		game.plant.phase = Plant.Phase.HANDOVER
		if index == 6:
			game.plant.core_bundles[0] = 0.8
			game.plant.refresh_core_fuel()
	game.refresh()
	if index == 7:
		freeze_simulation = true
		guided_period = 0
		guided_finished = false
	show_step()

func show_practice_results():
	freeze_simulation = false
	guided_finished = true
	show()
	level = 7
	step = 1
	highlight = Rect2(20,464,600,236)
	if game.plant.phase == Plant.Phase.HANDOVER and 7 not in completed:
		completed.append(7)
		save_progress()
	prompt = "Review delivery, revenue and expenses in the shift statement. A completed shift with at least 90% delivery earns a bonus."
	game.plant_controls.set_process_unhandled_key_input(false)
	clear_buttons()
	clear_blockers()
	block_except(Rect2())
	action("Return to lessons",Rect2(940,106,300,48),show_levels)
	action("Retry shift",Rect2(620,106,300,48),func(): start_level(7))
	action("Exit tutorial",Rect2(1110,12,150,44),game.return_home)
	queue_redraw()

func show_step():
	clear_buttons()
	clear_blockers()
	block_except(Rect2())
	highlight = Rect2()
	action("Lessons",Rect2(10,565,110,44) if level in [0,4,5,6,7] else Rect2(20,12,140,44),show_levels)
	action("Exit tutorial",Rect2(10,615,110,44) if level in [0,4,5,6,7] else Rect2(1110,12,150,44),game.return_home)
	action("Retry",Rect2(10,515,110,44) if level in [0,4,5,6,7] else Rect2(20,60,140,44),func(): start_level(level))
	var p = game.plant
	match level:
		0:
			show_screen_tour()
		1,2,3:
			var roles = [1,3,2]
			var keys = ["rods","flow","load"]
			var key = keys[level-1]
			var bounds = game.plant_controls.bounds(roles[level-1])
			highlight = bounds
			if step == 0:
				prompt = ["Withdraw rods to raise reactor power.","Increase coolant flow to remove heat from the reactor.","Increase turbine load to deliver electricity to the grid."][level-1]
				var button = game.plant_controls.plus[roles[level-1]]
				highlight = Rect2(button.position,button.size)
				block_except(highlight)
				tour_value = int(p.get(key))
				game.plant_controls.tutorial_key_index = roles[level-1]
				game.plant_controls.tutorial_key_direction = 1
				game.plant_controls.set_process_unhandled_key_input(true)
			else:
				prompt = "The setting changed and the plant responded. Watch the gauge and use the demand forecast to plan your next adjustment."
				finish_button()
		4:
			if step == 0:
				p.spawn_challenge(3)
				p.phase = Plant.Phase.RUNNING
				freeze_simulation = true
				prompt = "The pump has failed. Select Repair pump to inspect the event."
				highlight = Rect2(game.plant_controls.pump.position,game.plant_controls.pump.size)
				block_except(highlight)
			elif step == 1:
				prompt = "Select Restore pump to start the repair."
				var button = game.plant_controls.challenge_choices[1]
				highlight = Rect2(button.position,button.size)
				block_except(highlight)
			elif step == 2:
				p.spawn_challenge(4)
				prompt = "Select Sync Grid to inspect the grid fault."
				highlight = Rect2(game.plant_controls.grid_sync.position,game.plant_controls.grid_sync.size)
				block_except(highlight)
			elif step == 3:
				prompt = "Move the dial into the blue zone and hold it for three seconds."
				highlight = Rect2(394,275,485,68)
				block_except(highlight)
				freeze_simulation = false
				game.plant_controls.set_process_unhandled_key_input(true)
			else:
				freeze_simulation = true
				prompt = "Both equipment events are resolved. Hired personnel can assist or handle them in Auto."
				finish_button()
		5:
			show_crew_lesson()
		6:
			show_fuel_lesson()
		7:
			show_guided_shift()
		8,9:
			show_transition_lesson()
	game.refresh()
	queue_redraw()

func show_screen_tour():
	var controls = game.plant_controls
	if step < 3:
		prompt = ["Grid demand is the output requested; compare it with delivered electricity.", "Heat and pressure show plant stress. High values can trip the reactor.", "Core life shows remaining fuel; the shift objective rewards reliable delivery."][step]
		highlight = [Rect2(274,60,300,100), Rect2(128,60,140,100), Rect2(1078,60,182,100)][step]
		next_button("Understood")
	elif step < 9:
		var index = step - 3
		controls.selected = -1
		var button = controls.headers[index]
		highlight = Rect2(button.position, button.size)
		block_except(highlight)
		prompt = "Select the %s role card to inspect its responsibilities." % Plant.Crew.ROLES[index]
	elif step < 15:
		var index = [1,1,3,3,2,2][step-9]
		var increase = (step - 9) % 2 == 0
		var button = controls.plus[index] if increase else controls.minus[index]
		tour_value = int(game.plant.get(controls.KEYS[index]))
		highlight = Rect2(button.position, button.size)
		block_except(highlight)
		controls.tutorial_key_index = index
		controls.tutorial_key_direction = 1 if increase else -1
		controls.set_process_unhandled_key_input(true)
		prompt = "%s %s using the real control. The gold marker shows the ideal setting." % ["Increase" if increase else "Decrease", Plant.Crew.ROLES[index]]
	elif step < 27:
		var index = (step - 15) / 2
		var button = controls.modes[index]
		highlight = Rect2(button.position, button.size)
		block_except(highlight)
		prompt = "Set %s to %s using its mode button." % [Plant.Crew.ROLES[index], "Auto" if (step - 15) % 2 == 0 else "Assist"]
	elif step < 33:
		var index = step - 27
		controls.selected = -1
		var button = controls.equipment_hotspots[index]
		highlight = Rect2(button.position, button.size)
		block_except(highlight)
		prompt = "Select the %s equipment in the plant view to inspect its role." % Plant.Crew.ROLES[index]
	elif step < 36:
		highlight = Rect2(game.play.position, game.play.size)
		block_except(highlight)
		prompt = ["Start a safe training shift with the real Start shift button.", "Pause the shift. The plant and clock stop while paused.", "Resume the shift before trying the emergency control."][step-33]
	elif step == 36:
		highlight = Rect2(game.emergency.position, game.emergency.size)
		block_except(highlight)
		prompt = "Try SCRAM. It rapidly inserts the rods and ends a real shift."
	elif step in [37,40]:
		var button = controls.modes[1]
		highlight = Rect2(button.position,button.size)
		block_except(highlight)
		prompt = "Set the Operator to Auto so the Manager can dispatch a target." if step == 37 else "Return the Operator to Assist."
	elif step in [38,39]:
		var button = controls.plus[0] if step == 38 else controls.minus[0]
		highlight = Rect2(button.position,button.size)
		block_except(highlight)
		tour_value = game.plant.dispatch_target
		controls.tutorial_key_index = 0
		controls.tutorial_key_direction = 1 if step == 38 else -1
		controls.set_process_unhandled_key_input(true)
		prompt = "%s the Manager's crew target." % ("Increase" if step == 38 else "Decrease")
	elif step == 41:
		game.plant.phase = Plant.Phase.RUNNING
		game.plant.spawn_challenge(3)
		freeze_simulation = true
		highlight = Rect2(controls.pump.position,controls.pump.size)
		block_except(highlight)
		prompt = "A pump fault reveals the Repair pump control. Select it."
	elif step == 42:
		var button = controls.challenge_choices[1]
		highlight = Rect2(button.position,button.size)
		block_except(highlight)
		prompt = "Select Restore pump to begin a repair."
	elif step == 43:
		game.plant.spawn_challenge(4)
		highlight = Rect2(controls.grid_sync.position,controls.grid_sync.size)
		block_except(highlight)
		prompt = "A grid fault reveals Sync Grid. Select it."
	elif step == 44:
		highlight = Rect2(394,275,485,68)
		block_except(highlight)
		controls.set_process_unhandled_key_input(true)
		freeze_simulation = false
		prompt = "Move the dial into the blue zone and hold it for three seconds."
	else:
		freeze_simulation = true
		prompt = "You have explored the operating roles. Other lessons explain their effects in detail."
		finish_button()

func show_transition_lesson():
	var controls = game.plant_controls
	var index: int
	var increase = level == 8
	if (level == 8 and step < 3) or (level == 9 and step < 2):
		index = [3,1,2][step] if level == 8 else [2,1][step]
		var button = controls.plus[index] if increase else controls.minus[index]
		highlight = Rect2(button.position, button.size)
		block_except(highlight)
		controls.tutorial_key_index = index
		controls.tutorial_key_direction = 1 if increase else -1
		controls.set_process_unhandled_key_input(true)
		var prompts = ["Establish coolant flow at 60% before raising power.", "Withdraw the rods to 50% to raise reactor power.", "Set turbine load to 45% and watch output rise."] if increase else ["Reduce turbine load to zero to stop generation.", "Insert the control rods fully to reduce reactor power."]
		prompt = prompts[step]
	elif (level == 8 and step == 3) or (level == 9 and step == 2):
		game.plant.phase = Plant.Phase.RUNNING
		prompt = "Watch the plant respond. This may take a few moments." if increase else "Keep coolant flowing while the reactor cools down."
	else:
		prompt = "The plant is online and delivering power." if increase else "The reactor has cooled down after shutdown."
		finish_button()

func show_crew_lesson():
	var button: Control
	match step:
		0:
			button = game.personnel_tab
			prompt = "Open Personnel at handover to manage the operating team."
		1:
			button = game.staff_actions[1]
			prompt = "Hire an Operator. An assigned employee can assist or operate autonomously."
		2:
			button = game.staff_modes[1]
			prompt = "Choose Auto to delegate reactor control to the Operator."
		3:
			button = game.personnel_tab
			prompt = "Return to the shift report before planning the next shift."
		4:
			button = game.play
			prompt = "Plan the next shift with your assigned Operator."
		5:
			button = game.plant_controls.modes[1]
			prompt = "Take control back from the Operator by selecting Auto."
		_:
			prompt = "During a shift you can take over Auto; assign Auto again during planning."
			finish_button()
			return
	highlight = Rect2(button.position,button.size)
	block_except(highlight)

func show_fuel_lesson():
	var button: Control
	match step:
		0:
			prompt = "The handover statement shows delivery, revenue and expenses."
			next_button("Understood")
			return
		1:
			button = game.order
			prompt = "Buy a fresh fuel bundle between shifts; it costs more during an outage."
		2:
			button = game.core_button
			prompt = "Open the core inspection to prepare for refuelling."
		3:
			button = game.core_view.outage_button
			prompt = "Start an outage to access fuel positions."
		4:
			button = game.core_view.cells[0]
			prompt = "Select a fuel position to replace its bundle."
		5:
			button = game.core_view.install_button
			prompt = "Install the fresh bundle. The old bundle moves to spent fuel storage."
		6:
			button = game.core_view.close_button
			prompt = "Close the core inspection to return to handover."
		_:
			prompt = "Spent bundles incur storage upkeep. Consuming purchased fuel has no further purchase charge."
			finish_button()
			return
	highlight = Rect2(button.position,button.size)
	block_except(highlight)

func show_guided_shift():
	var controls = game.plant_controls
	if step == 0:
		highlight = Rect2(game.play.position, game.play.size)
		block_except(highlight)
		prompt = "Start the shift. I will guide you through demand changes and equipment events."
	elif step in [1,2,3]:
		var index = [1,3,2][step-1]
		var left = controls.minus[index]
		var right = controls.plus[index]
		highlight = Rect2(left.position, Vector2(right.position.x + right.size.x - left.position.x, left.size.y))
		block_except(highlight)
		controls.tutorial_key_index = index
		controls.tutorial_key_direction = 0
		controls.set_process_unhandled_key_input(true)
		prompt = "Set %s to its gold ideal marker for the current demand." % Plant.Crew.ROLES[index]
	elif step == 4:
		clear_blockers()
		controls.set_process_unhandled_key_input(true)
		freeze_simulation = false
		prompt = "The shift is running. Watch delivery, the next demand and equipment alerts."
	elif step == 5:
		highlight = Rect2(controls.pump.position,controls.pump.size)
		block_except(highlight)
		prompt = "The coolant pump has failed. Select Repair pump to inspect the event."
	elif step == 6:
		var button = controls.challenge_choices[1]
		highlight = Rect2(button.position,button.size)
		block_except(highlight)
		prompt = "Select Restore pump. The repair will take a few seconds."
	elif step == 7:
		highlight = Rect2(controls.grid_sync.position,controls.grid_sync.size)
		block_except(highlight)
		prompt = "The grid needs resynchronization. Select Sync Grid."
	elif step == 8:
		highlight = Rect2(394,275,485,68)
		block_except(highlight)
		controls.set_process_unhandled_key_input(true)
		freeze_simulation = false
		prompt = "Move the dial into the blue zone and hold it there for three seconds."

func next_button(text: String):
	action(text,Rect2(940,478,300,48) if level == 0 else Rect2(940,106,300,48),advance)

func finish_button():
	action("Complete lesson",Rect2(940,478,300,48) if level == 0 else Rect2(940,106,300,48),func():
		if level not in completed:
			completed.append(level)
			save_progress()
		show_levels())

func advance():
	step += 1
	show_step()

func _process(_delta):
	if level == 0 and step >= 3:
		var controls = game.plant_controls
		if step < 9 and controls.selected == step - 3:
			advance()
		elif step >= 9 and step < 15:
			var index = [1,1,3,3,2,2][step-9]
			if int(game.plant.get(controls.KEYS[index])) != tour_value:
				advance()
		elif step >= 15 and step < 27:
			var index = (step - 15) / 2
			var desired = (step - 15) % 2 == 0
			if game.plant.crew.autonomous(Plant.Crew.ROLES[index]) == desired:
				advance()
		elif step >= 27 and step < 33 and controls.selected == step - 27:
			advance()
		elif (step == 33 and game.plant.phase == Plant.Phase.RUNNING) or (step == 34 and game.plant.phase == Plant.Phase.PAUSED) or (step == 35 and game.plant.phase == Plant.Phase.RUNNING):
			advance()
		elif step == 36 and game.plant.phase == Plant.Phase.TRIPPED:
			game.plant.phase = Plant.Phase.READY
			advance()
		elif (step == 37 and game.plant.crew.autonomous("Operator")) or (step in [38,39] and game.plant.dispatch_target != tour_value) or (step == 40 and not game.plant.crew.autonomous("Operator")) or (step == 41 and controls.valid_challenge_selection() and controls.selected_challenge_kind == 3) or (step == 42 and not game.plant.challenges.any(func(event): return event.kind == 3)) or (step == 43 and controls.valid_challenge_selection() and controls.selected_challenge_kind == 4) or (step == 44 and not game.plant.grid_fault()):
			advance()
	elif level in [1,2,3] and step == 0:
		var key = ["rods","flow","load"][level-1]
		if int(game.plant.get(key)) > tour_value:
			game.plant.phase = Plant.Phase.RUNNING
			for i in range(2 * Plant.HZ):
				game.plant.tick()
			game.plant.phase = Plant.Phase.READY
			advance()
	elif level == 4:
		var controls = game.plant_controls
		if (step == 0 and controls.valid_challenge_selection() and controls.selected_challenge_kind == 3) or (step == 1 and not game.plant.challenges.any(func(event): return event.kind == 3)) or (step == 2 and controls.valid_challenge_selection() and controls.selected_challenge_kind == 4) or (step == 3 and not game.plant.grid_fault()):
			advance()
	elif level == 5:
		if (step == 0 and game.personnel_view) or (step == 1 and game.plant.crew.available("Operator")) or (step == 2 and game.plant.crew.autonomous("Operator")) or (step == 3 and not game.personnel_view) or (step == 4 and game.plant.phase == Plant.Phase.READY) or (step == 5 and not game.plant.crew.autonomous("Operator")):
			advance()
	elif level == 6:
		if (step == 1 and game.plant.fresh_bundles > 0) or (step == 2 and game.core_view.visible) or (step == 3 and game.plant.outage) or (step == 4 and game.core_view.selected >= 0) or (step == 5 and game.plant.spent_bundles > 0) or (step == 6 and not game.core_view.visible):
			advance()
	elif level == 8:
		if (step == 0 and game.plant.flow >= 60) or (step == 1 and game.plant.rods >= 50) or (step == 2 and game.plant.load >= 45) or (step == 3 and game.plant.cooling):
			advance()
	elif level == 9:
		if (step == 0 and game.plant.load == 0) or (step == 1 and game.plant.rods == 0) or (step == 2 and game.plant.phase == Plant.Phase.HANDOVER):
			advance()
	elif level == 7 and visible and not guided_finished:
		var controls = game.plant_controls
		if step == 0 and game.plant.phase == Plant.Phase.RUNNING:
			game.plant.event_schedule = [{"tick": 25 * Plant.HZ, "kind": 3}, {"tick": 75 * Plant.HZ, "kind": 4}]
			step = 1
			show_step()
		elif step in [1,2,3]:
			var index = [1,3,2][step-1]
			if int(game.plant.get(controls.KEYS[index])) == controls.operating_targets.get(controls.KEYS[index], -1):
				advance()
		elif step == 4:
			if game.plant.challenges.any(func(event): return event.kind == 3):
				freeze_simulation = true
				step = 5
				show_step()
			elif game.plant.grid_fault():
				freeze_simulation = true
				step = 7
				show_step()
			elif game.plant.period() != guided_period:
				guided_period = game.plant.period()
				freeze_simulation = true
				step = 1
				show_step()
		elif step == 5 and controls.valid_challenge_selection() and controls.selected_challenge_kind == 3:
			advance()
		elif step == 6 and not game.plant.challenges.any(func(event): return event.kind == 3):
			step = 4
			show_step()
		elif step == 7 and controls.valid_challenge_selection() and controls.selected_challenge_kind == 4:
			advance()
		elif step == 8 and not game.plant.grid_fault():
			step = 4
			show_step()

func _draw():
	if level < 0:
		draw_rect(Rect2(0,0,1280,720),BG)
		Pixels.draw(self,"cat",54,44,5)
		draw_string(ThemeDB.fallback_font,Vector2(230,84),"Alfredo's operating school",HORIZONTAL_ALIGNMENT_LEFT,-1,36,WHITE)
		draw_string(ThemeDB.fallback_font,Vector2(230,118),"Choose a lesson · %d / %d completed" % [completed.size(), TITLES.size()],HORIZONTAL_ALIGNMENT_LEFT,-1,20,MINT)
		return
	var offset = 414 if level in [0,4] or (level == 7 and not guided_finished) else (164 if level == 5 or (level == 6 and step != 4) else 0)
	if level == 0 and highlight.intersects(Rect2(0,414,1280,140)):
		offset = 0
	draw_rect(Rect2(0,offset,1280,140 if offset != 0 else 164),BG)
	Pixels.draw(self,"cat",40,offset+48,3)
	draw_string(ThemeDB.fallback_font,Vector2(116,offset+62),"Alfredo · "+TITLES[level],HORIZONTAL_ALIGNMENT_LEFT,-1,24,GOLD)
	draw_multiline_string(ThemeDB.fallback_font,Vector2(116,offset+90),prompt,HORIZONTAL_ALIGNMENT_LEFT,800,18,-1,WHITE)
	if highlight.has_area():
		draw_rect(highlight,GOLD,false,3)
