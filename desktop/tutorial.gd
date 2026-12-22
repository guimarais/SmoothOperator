extends Control

const Pixels = preload("res://pixels.gd")
const Plant = preload("res://plant.gd")
const TITLES = ["Screen and objectives","Reactor operation","Coolant management","Turbine and electricity","Equipment events","Crew and planning","Fuel and refuelling","Practice shift"]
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
var balancing := false
var completed: Array[int] = []

func _ready():
	size = Vector2(1280,720)
	mouse_filter = Control.MOUSE_FILTER_STOP
	show_levels()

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
	button.add_theme_font_size_override("font_size",18)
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
	level = -1
	balancing = false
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
	game.plant = Plant.new()
	game.plant_controls.challenge_selected = -1
	game.plant.station_name = "Training station"
	game.station.plant = game.plant
	game.plant.cash = 1000
	game.refresh()
	if index == 7:
		hide()
		game.plant_controls.set_process_unhandled_key_input(true)
		game.refresh()
		return
	show_step()

func show_practice_results():
	show()
	level = 7
	step = 1
	highlight = Rect2(20,464,600,236)
	if game.plant.phase == Plant.Phase.HANDOVER and 7 not in completed:
		completed.append(7)
	prompt = "Review delivery, revenue and expenses in the shift statement. A completed shift with at least 90% delivery earns a bonus."
	game.plant_controls.set_process_unhandled_key_input(false)
	clear_buttons()
	action("Return to lessons",Rect2(940,106,300,48),show_levels)
	action("Exit tutorial",Rect2(1110,12,150,44),game.return_home)
	queue_redraw()

func show_step():
	clear_buttons()
	highlight = Rect2()
	action("Lessons",Rect2(20,12,140,44),show_levels)
	action("Exit tutorial",Rect2(1110,12,150,44),game.return_home)
	var p = game.plant
	match level:
		0:
			if step == 0:
				prompt = "Welcome! Grid demand tells you how much electricity the station should deliver."
				highlight = Rect2(274,74,300,120)
				next_button("Find demand")
			elif step == 1:
				prompt = "Watch heat and pressure; high values can trip the reactor."
				highlight = Rect2(128,74,140,120)
				next_button("Understand limits")
			else:
				prompt = "Deliver 90% of requested energy for the shift bonus. Core life tells you when to refuel."
				highlight = Rect2(1078,74,182,120)
				finish_button()
		1,2,3:
			var roles = [1,3,2]
			var keys = ["rods","flow","load"]
			var key = keys[level-1]
			var bounds = game.plant_controls.bounds(roles[level-1])
			highlight = bounds
			if step == 0:
				prompt = ["Withdraw rods to raise reactor power.","Increase coolant flow to remove heat from the reactor.","Increase turbine load to deliver electricity to the grid."][level-1]
				action("Increase +5",Rect2(game.plant_controls.plus[roles[level-1]].position,game.plant_controls.plus[roles[level-1]].size),func():
					p.adjust(key, p.get(key)+5)
					p.phase = Plant.Phase.RUNNING
					for i in range(2*Plant.HZ):
						p.tick()
					p.phase = Plant.Phase.READY
					advance())
			else:
				prompt = "The setting changed and the plant responded. Watch the gauge and use the demand forecast to plan your next adjustment."
				finish_button()
		4:
			if step == 0:
				p.spawn_challenge(3)
				prompt = "The pump has failed. Cooling is reduced. Select the corrective action."
				highlight = game.plant_controls.bounds(5)
				action("Restore pump",Rect2(game.plant_controls.pump.position,game.plant_controls.pump.size),func():
					p.phase = Plant.Phase.RUNNING
					p.challenge_action(0,1)
					while p.repair_ticks > 0 and p.phase == Plant.Phase.RUNNING:
						p.tick()
					p.phase = Plant.Phase.READY
					advance())
			elif step == 1:
				p.spawn_challenge(4)
				prompt = "Grid resynchronization: move the dial into the blue zone and hold it for three seconds."
				p.phase = Plant.Phase.RUNNING
				balancing = true
				action("− Dial",Rect2(476,258,145,48),func(): p.adjust_balance(0,-5))
				action("+ Dial",Rect2(658,258,145,48),func(): p.adjust_balance(0,5))
				action("Pause / resume",Rect2(920,12,175,44),func():
					p.toggle()
					game.refresh())
			else:
				prompt = "Both equipment events are resolved. Hired personnel can assist or handle them in Auto."
				finish_button()
		5:
			if step == 0:
				p.phase = Plant.Phase.HANDOVER
				prompt = "Hire an Operator at handover. They can provide assistance or operate autonomously."
				action("Hire Operator · 250 Ƒ",Rect2(460,250,360,48),func(): p.hire("Operator"); advance())
			elif step == 1:
				p.phase = Plant.Phase.READY
				prompt = "Choose Auto during planning. This delegates reactor power control to the Operator."
				highlight = game.plant_controls.bounds(1)
				action("Set Operator to Auto",Rect2(460,250,360,48),func(): p.set_role_auto("Operator",true); advance())
			else:
				prompt = "Take over during a shift if needed. Auto can be restored in the next planning stage."
				finish_button()
		6:
			if step == 0:
				p.phase = Plant.Phase.HANDOVER
				prompt = "Buy a fresh fuel bundle between shifts. The price doubles during an outage."
				action("Buy bundle · 350 Ƒ",Rect2(900,630,300,40),func(): p.order_fuel(); advance())
			elif step == 1:
				p.reload_required = true
				prompt = "The starter core contains nine bundles. Open an outage to replace an old one."
				action("Open outage",Rect2(460,250,360,48),func(): p.open_outage(); advance())
			elif step == 2:
				prompt = "Use the prepaid bundle to refuel. The removed bundle goes into spent fuel storage."
				action("Replace oldest bundle",Rect2(900,672,300,40),func(): p.refuel(); advance())
			else:
				prompt = "Each spent bundle costs 10 Ƒ per subsequent shift. Fuel consumption itself carries no charge."
				finish_button()
	game.refresh()
	queue_redraw()

func next_button(text: String):
	action(text,Rect2(940,106,300,48),advance)

func finish_button():
	action("Complete lesson",Rect2(940,106,300,48),func():
		if level not in completed:
			completed.append(level)
		show_levels())

func advance():
	step += 1
	show_step()

func _process(_delta):
	if balancing:
		if game.plant.challenges.is_empty():
			balancing = false
			game.plant.phase = Plant.Phase.READY
			advance()
		queue_redraw()

func _draw():
	if level < 0:
		draw_rect(Rect2(0,0,1280,720),BG)
		Pixels.draw(self,"cat",54,44,5)
		draw_string(ThemeDB.fallback_font,Vector2(230,84),"Alfredo's operating school",HORIZONTAL_ALIGNMENT_LEFT,-1,36,WHITE)
		draw_string(ThemeDB.fallback_font,Vector2(230,118),"Choose a lesson and follow the instructions.",HORIZONTAL_ALIGNMENT_LEFT,-1,20,MINT)
		return
	draw_rect(Rect2(0,0,1280,164),BG)
	Pixels.draw(self,"cat",40,70,3)
	draw_string(ThemeDB.fallback_font,Vector2(116,84),"Alfredo · "+TITLES[level],HORIZONTAL_ALIGNMENT_LEFT,-1,24,GOLD)
	draw_multiline_string(ThemeDB.fallback_font,Vector2(116,112),prompt,HORIZONTAL_ALIGNMENT_LEFT,800,18,-1,WHITE)
	if highlight.has_area():
		draw_rect(highlight,GOLD,false,3)
	if balancing and not game.plant.challenges.is_empty():
		var event = game.plant.challenges[0]
		draw_rect(Rect2(420,180,440,148),BG)
		draw_rect(Rect2(480,224,320,16),Color("35435b"))
		draw_rect(Rect2(640-3.2*game.plant.balance_width(),224,6.4*game.plant.balance_width(),16),Color("69b4ff"))
		draw_rect(Rect2(480+3.2*event.dial,220,4,24),WHITE)
		draw_string(ThemeDB.fallback_font,Vector2(550,210),"Hold %.1f / 3 seconds" % (event.held / float(Plant.HZ)),HORIZONTAL_ALIGNMENT_LEFT,-1,18,MINT)
