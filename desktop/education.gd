extends Control

signal closed
const BG = Color("101629")
const PANEL = Color("202e48")
const MINT = Color("67e4c4")
const MUTED = Color("acbcd3")
const WHITE = Color("f5f2e7")
const GOLD = Color("ffbe70")
const LESSONS = ["Criticality", "Reactivity", "Moderation", "Void coefficient", "Plant systems"]
const EXPLANATIONS = [
	"Criticality describes a sustained chain reaction. A falling neutron population is subcritical; a steady population is critical; a rising population is supercritical. Criticality is a normal operating state.",
	"Reactivity describes departure from criticality. Negative reactivity reduces the neutron population, zero maintains it, and positive reactivity increases it. This graph illustrates direction only.",
	"A moderator slows neutrons through scattering. In a thermal reactor, slower neutrons are more likely to cause fission in the fuel. This graph shows an illustrative decrease in neutron energy.",
	"Steam bubbles displace liquid water. The void coefficient describes how reactivity changes as voids form. Its sign depends on reactor design. In a typical PWR, the feedback is negative.",
	"The primary circuit transfers heat from the reactor to the steam generator. The separate secondary circuit drives the turbine. The generator delivers electricity to the grid."
]
var lesson := 0
var clock := 0.0
var paused := false
var slider: HSlider
var pause_button: Button
var lesson_buttons: Array[Button] = []

func _ready():
	mouse_filter = Control.MOUSE_FILTER_STOP
	for i in LESSONS.size():
		var button = add_button(LESSONS[i], Vector2(32+i*244,92),Vector2(230,44),func(): select_lesson(i))
		lesson_buttons.append(button)
	add_button("Back",Vector2(1100,24),Vector2(140,44),func(): closed.emit())
	slider = HSlider.new()
	slider.position = Vector2(64,625)
	slider.size = Vector2(610,40)
	slider.max_value = 100
	slider.value = 50
	slider.value_changed.connect(func(_value): queue_redraw())
	add_child(slider)
	pause_button = add_button("Pause",Vector2(810,620),Vector2(180,46),func():
		paused = not paused
		pause_button.text = "Resume" if paused else "Pause")
	add_button("Reset",Vector2(1010,620),Vector2(180,46),func():
		clock = 0
		slider.value = 50
		queue_redraw())
	select_lesson(0)

func add_button(title: String, at: Vector2, dimensions: Vector2, action: Callable) -> Button:
	var button = Button.new()
	button.text = title
	button.position = at
	button.size = dimensions
	button.add_theme_font_size_override("font_size",18)
	var style = StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_corner_radius_all(6)
	button.add_theme_stylebox_override("normal",style)
	var hover = style.duplicate()
	hover.bg_color = PANEL.lightened(0.15)
	button.add_theme_stylebox_override("hover",hover)
	button.pressed.connect(action)
	add_child(button)
	return button

func select_lesson(index: int):
	lesson = index
	clock = 0
	slider.value = 50
	slider.visible = lesson != 4
	for i in lesson_buttons.size():
		lesson_buttons[i].modulate = MINT if i == index else WHITE
	queue_redraw()

func _process(delta: float):
	if visible and not paused:
		clock += delta
		queue_redraw()

func text_at(text: String, at: Vector2, size: int, color := WHITE):
	draw_string(ThemeDB.fallback_font,at,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw():
	if not slider:
		return
	draw_rect(Rect2(0,0,1280,720),BG)
	text_at("Educational mode",Vector2(32,56),32)
	draw_rect(Rect2(32,158,1216,116),PANEL)
	var paragraph = TextParagraph.new()
	paragraph.width = 1150
	paragraph.add_string(EXPLANATIONS[lesson],ThemeDB.fallback_font,21)
	paragraph.draw(get_canvas_item(),Vector2(60,185),WHITE)
	var plot = Rect2(85,310,1100,252)
	draw_rect(plot,PANEL)
	if lesson == 4:
		var labels = ["Reactor", "Steam generator", "Turbine", "Grid"]
		for i in labels.size():
			var x = 120+i*270
			draw_rect(Rect2(x,380,220,90),Color("384467"))
			text_at(labels[i],Vector2(x+12,430),19)
			if i < 3:
				draw_line(Vector2(x+220,425),Vector2(x+270,425),MINT,4)
				var fraction = fmod(clock*0.4+float(i)/3,1)
				draw_circle(Vector2(x+220+fraction*50,425),5,GOLD)
		text_at("Explore the flow of energy",Vector2(88,590),18,MUTED)
		return
	var parameter = float(slider.value-50)/50.0
	var points := PackedVector2Array()
	for i in range(101):
		var t = i/100.0
		var y = 0.5
		match lesson:
			0,1: y = 0.5 + parameter*t*0.43
			2: y = 0.88*exp(-t*(1.0+slider.value/25.0))
			3: y = 0.8 - t*(0.2+slider.value/200.0)
		points.append(Vector2(plot.position.x+t*plot.size.x,plot.end.y-y*plot.size.y))
	draw_line(Vector2(plot.position.x,plot.get_center().y),Vector2(plot.end.x,plot.get_center().y),MUTED,1)
	draw_polyline(points,MINT,3,true)
	var marker = int(fmod(clock*16,100))
	draw_circle(points[marker],6,GOLD)
	text_at(["Relative neutron population", "Relative neutron population", "Relative neutron energy", "Relative reactivity"][lesson],Vector2(95,336),16,MUTED)
	text_at(["Neutron generations", "Time (illustrative)", "Scattering encounters", "Increasing void fraction"][lesson],Vector2(95,550),16,MUTED)
	var description = ["Chain reaction balance", "Reactivity feedback", "Moderation strength", "Negative void feedback"][lesson]
	text_at(description,Vector2(64,607),20)
	var state = ""
	if lesson in [0,1]:
		state = "Decreasing" if parameter < 0 else ("Increasing" if parameter > 0 else "Steady")
	elif lesson == 2:
		state = "More slowing" if parameter > 0 else ("Less slowing" if parameter < 0 else "Moderate slowing")
	else:
		state = "Stronger negative feedback" if parameter > 0 else ("Weaker negative feedback" if parameter < 0 else "Negative feedback")
	text_at(state,Vector2(400,607),16,MINT)
