extends Control

const Plant = preload("res://plant.gd")
const Station = preload("res://station.gd")
const Pixels = preload("res://pixels.gd")
const ACCENTS = [Color("ffad75"), Color("7ed8ff"), Color("67e4c4")]
const BG = Color("101629")
const PANEL = Color("1c263f")
const MUTED = Color("acbcd3")
const WHITE = Color("f5f2e7")
const MINT = Color("67e4c4")
const GOLD = Color("ffbe70")
const RED = Color("ff8379")
const KEYS = ["rods", "flow", "load"]
var plant = Plant.new()
var station = Station.new()
var sliders: Array[HSlider] = []
var play: Button
var emergency: Button
var repair: Button
var lesson: Button
var selecting := true
var retry_state: Dictionary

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
	lesson = button("Training",884,14,164,GOLD,func():
		selecting = false
		plant.start_training()
		refresh())
	emergency = button("SCRAM",1078,640,164,RED,func():
		plant.trip("Manual SCRAM")
		refresh())
	repair = button("Backup pump",879,397,151,GOLD,func():
		plant.fault = false
		refresh())
	for i in range(3):
		var slider = HSlider.new()
		slider.position = Vector2(258+i*270,617)
		slider.size = Vector2(224,38)
		slider.add_theme_stylebox_override("slider", StyleBoxEmpty.new())
		slider.add_theme_stylebox_override("grabber_area", StyleBoxEmpty.new())
		slider.add_theme_stylebox_override("grabber_area_highlight", StyleBoxEmpty.new())
		var handle = Image.create(20,28,false,Image.FORMAT_RGBA8)
		handle.fill(BG)
		handle.fill_rect(Rect2i(2,2,16,24),ACCENTS[i])
		handle.fill_rect(Rect2i(4,4,12,4),WHITE)
		handle.fill_rect(Rect2i(6,14,8,3),BG)
		var texture = ImageTexture.create_from_image(handle)
		for state in ["grabber","grabber_highlight","grabber_disabled"]:
			slider.add_theme_icon_override(state,texture)
		slider.step = 5
		slider.value_changed.connect(func(value): plant.set(KEYS[i],int(value)); refresh())
		add_child(slider)
		sliders.append(slider)
	checkpoint()
	refresh()

func checkpoint():
	retry_state = {}
	for key in ["rods","flow","load","power","output","gross","pump_draw","heat","pressure","fuel","fault","shift"]:
		retry_state[key] = plant.get(key)

func toggle():
	if selecting:
		selecting = false
	elif plant.phase == Plant.Phase.EMPTY or (plant.training and plant.phase in [Plant.Phase.TRIPPED,Plant.Phase.HANDOVER]):
		get_tree().reload_current_scene()
		return
	elif plant.phase == Plant.Phase.TRIPPED:
		plant = Plant.new()
		station.plant = plant
		for key in retry_state:
			plant.set(key,retry_state[key])
	elif plant.phase == Plant.Phase.HANDOVER:
		plant.toggle()
		checkpoint()
	else:
		plant.toggle()
	refresh()

func _input(event):
	if event.is_action_pressed("ui_cancel") and plant.phase in [Plant.Phase.RUNNING,Plant.Phase.PAUSED]:
		toggle()

func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and plant.phase == Plant.Phase.RUNNING:
		toggle()

func _physics_process(_delta):
	if plant.phase == Plant.Phase.RUNNING:
		plant.tick()
		if plant.ticks % 4 == 0 or plant.phase != Plant.Phase.RUNNING:
			station.time = plant.ticks / 60.0
			refresh()

func refresh():
	var live = plant.phase == Plant.Phase.RUNNING
	play.text = "Start campaign" if selecting else ["Start shift","Pause   Esc","Resume   Esc","Next shift","Retry shift","New campaign"][plant.phase]
	lesson.visible = selecting
	if plant.training and plant.phase in [Plant.Phase.TRIPPED,Plant.Phase.HANDOVER]:
		play.text = "Campaigns"
	emergency.visible = not selecting
	emergency.disabled = not live
	repair.visible = live and plant.fault
	for i in range(3):
		sliders[i].visible = not selecting
		sliders[i].editable = live or plant.phase == Plant.Phase.READY
		sliders[i].set_value_no_signal(plant.get(KEYS[i]))
	sliders[0].tooltip_text = "Rod withdrawal %d%%  •  Power %.1f%%" % [plant.rods,plant.power]
	sliders[1].tooltip_text = "Flow setting %d%%  •  Actual %d%%  •  Pump draw %.1f%%" % [plant.flow,plant.actual_flow(),plant.pump_draw]
	sliders[2].tooltip_text = "Load %d%%  •  Gross %.1f%%  •  Net %.1f%%" % [plant.load,plant.gross,plant.output]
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
	label(Plant.Campaign.TITLE.to_upper(),347,41,16,MUTED)
	if selecting:
		Pixels.draw(self,"cat",1040,427,9)
		label("CAMPAIGNS",28,422,15,MINT)
		label(Plant.Campaign.TITLE,28,477,40)
		label("Operate one pressurized water reactor through a three-minute shift.",30,518,21)
		label("Match grid demand, watch your gauges and recover from a pump fault.",30,552,21)
		label("Finish online with at least 90% of requested energy delivered to earn a bonus.",30,586,19,MUTED)
		panel(28,630,1224,2,PANEL)
		label("01    /    FIRST SHIFT",30,676,17,GOLD)
		label("Select Start campaign to enter the control room.",340,676,17,MUTED)
		return
	var remain = ceili((Plant.DURATION-plant.ticks)/60.0)
	if plant.training:
		remain = floori(plant.ticks/60.0)
	label("TRAINING" if plant.training else "SHIFT  %02d" % plant.shift,670,41,17,MUTED)
	label("%02d:%02d" % [remain/60,remain%60],820,45,29)
	label(["READY","ONLINE","PAUSED","FINISHED","TRIPPED","OFFLINE"][plant.phase],945,41,16,RED if plant.phase>=4 else MINT)
	draw_sidebars()
	draw_dispatch()
	draw_controls()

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
	if selecting:
		return ""
	if Rect2(20,530,200,70).has_point(at_position):
		return "Core heat %.1f  •  Warning at 75, trip at 95" % plant.heat
	if Rect2(20,600,200,100).has_point(at_position):
		return "Pressure %.1f  •  Warning at 75, trip at 95" % plant.pressure
	if Rect2(1060,394,200,85).has_point(at_position):
		return "Fuel remaining %.2f units" % plant.fuel
	if Rect2(1060,479,200,70).has_point(at_position):
		return "Delivered %.1f%%  •  Bonus target 90%%" % plant.coverage()
	return ""

func draw_sidebars():
	var warning = plant.fault or maxf(plant.heat,plant.pressure) >= 75 or plant.phase >= Plant.Phase.TRIPPED
	card(20,394,200,306,Color("302e52"))
	card(1060,394,200,306,Color("23394a"))
	Pixels.draw(self,"cat",80,410,4,warning)
	var status = "All steady"
	if warning:
		status = "Check plant!"
	elif plant.phase == Plant.Phase.HANDOVER:
		status = "Shift done!"
	elif plant.phase == Plant.Phase.PAUSED:
		status = "On break"
	draw_string(ThemeDB.fallback_font,Vector2(20,512),status,HORIZONTAL_ALIGNMENT_CENTER,200,18,RED if warning else MINT)
	for i in range(2):
		var y = 538+i*73
		var level = [plant.heat,plant.pressure][i]
		Pixels.draw(self,["heat","pressure"][i],40,y,3)
		label(["Heat","Pressure"][i],75,y+19,17)
		meter(41,y+32,level,RED if level>=75 else [GOLD,Color("b5a2ff")][i],true)
	Pixels.draw(self,"fuel",1080,415,3)
	label("Fuel",1115,434,17)
	meter(1081,447,plant.fuel,RED if plant.fuel<15 else GOLD)
	Pixels.draw(self,"heart",1080,486,3)
	label("Delivery",1115,504,17)
	meter(1081,518,plant.coverage(),MINT)
	panel(1224,513,3,24,WHITE)
	Pixels.draw(self,"coin",1080,562,4)
	label("Revenue",1125,574,15,MUTED)
	label("%d cr" % floori(plant.sales),1125,601,21,GOLD)

func draw_dispatch():
	card(236,394,808,154,PANEL)
	var message = "Line up the three handles with their markers."
	var tint = WHITE
	if plant.phase == Plant.Phase.HANDOVER:
		message = "Delivered %.1f%%   •   " % plant.coverage() + ("Bonus earned!" if plant.coverage()>=90 else "Below bonus target")
		if plant.training:
			message = "Training complete! Your reactor is offline."
		tint = MINT
	elif plant.phase >= Plant.Phase.TRIPPED:
		message = plant.reason + "   •   Shift ended"
		tint = RED
	elif plant.phase == Plant.Phase.PAUSED:
		message = "Paused   •   Press Esc to resume"
	elif plant.fault:
		message = "Flow is down! Start the backup pump."
		tint = RED
	elif maxf(plant.heat,plant.pressure) >= 75:
		message = "Reduce rod withdrawal and check coolant flow."
		tint = GOLD
	elif plant.training:
		message = "Lower rods and load to zero, then let the plant cool." if plant.cooling else "Raise rods and load to their markers to start up."
	elif absf(plant.output-plant.target()) < 2 and plant.phase == Plant.Phase.RUNNING:
		message = "On target! Watch the forecast for the next change."
	Pixels.draw(self,"bolt",255,405,3)
	label(message,289,423,18,tint)
	panel(256,441,768,2,BG)
	label("Output",258,476,16,MINT)
	label("Demand",258,517,16,GOLD)
	for i in range(2):
		var value = [plant.output,plant.target()][i]
		var y = 461+i*41
		var color = [MINT,GOLD][i]
		panel(345,y,330,16,BG)
		panel(345,y,3.3*value,16,color)
		for tick in range(1,10):
			panel(345+tick*33,y,2,16,PANEL)
		label("%d%%" % roundi(value),690,y+15,17,color)
	panel(756,455,2,78,BG)
	var next = plant.period()+1
	var title = "End of shift"
	if plant.training:
		title = "Cooldown" if plant.cooling else "Startup"
	elif next < Plant.Campaign.PROFILE.size():
		var seconds = ceili((next*Plant.INTERVAL-plant.ticks)/60.0)
		title = "Next   %d%%  in  %ds" % [Plant.Campaign.PROFILE[next],seconds]
	label(title,780,473,16,MUTED)
	for i in Plant.Campaign.PROFILE.size():
		var h = 0.53 * Plant.Campaign.PROFILE[i]
		var color = GOLD if i == plant.period() else Color("697b9a")
		if i < plant.period():
			color = MINT
		if plant.training:
			h = 0.5*plant.power
			color = MINT
		panel(780+i*27,528-h,23,h,color)

func draw_controls():
	var target = plant.target()
	var guides = [target+5,target+5,target]
	if plant.training and plant.cooling:
		guides = [0,55,0]
	for i in range(3):
		var x = 236+i*270
		var width = 268 if i==2 else 262
		card(x,564,width,136,PANEL)
		Pixels.draw(self,KEYS[i],x+22,580,3)
		label(["Control rods","Coolant","Turbine"][i],x+58,600,18)
		var track = x+32
		var value = plant.get(KEYS[i])
		panel(track,630,204,12,BG)
		panel(track,630,2.04*value,12,ACCENTS[i])
		for j in range(11):
			panel(track+roundi(j*20.4),650,2,5,MUTED)
		var marker = track+roundi(guides[i]*2.04)
		for row in range(4):
			panel(marker-6+row*2,611+row*2,14-row*4,2,GOLD)
		var caption = ["Insert","Low","Low"][i]
		label(caption,x+22,681,14,MUTED)
		label(["Withdraw","High","High"][i],x+[176,210,210][i],681,14,MUTED)
