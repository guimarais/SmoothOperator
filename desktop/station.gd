extends Node2D

# Pixel grid at half the console resolution.
const INK = "121831"
const WALL = "384467"
const EDGE = "8194b3"
const LIGHT = "dbe6dd"
const HOT = "ff9852"
const COLD = "56ded1"
var plant
var time := 0.0
var glow := 0.0
var sky_seconds := -1.0 # Negative keeps the original menu sunset.

const SKIES = [
	["517ca3","6c98b7","83aac2","9abac9","adc9d1","c1d5d6","d4dfd6","e9e9d8","f8eed5"],
	["3982bc","4d95c7","63a7d1","7bb7d9","92c6de","a8d3e2","bfdfdf","d1e8dc","e0eedb"],
	["484478","62518b","805891","a86290","c86c86","e37a7d","f58e76","ffac78","ffc17e"],
	["101a3c","18284e","213458","293c60","304667","394d6e","425573","4d5e79","596780"]
]

func update_sky(in_menu: bool, motion_enabled: bool):
	if in_menu:
		sky_seconds = -1.0
	elif plant.phase == plant.Phase.READY:
		sky_seconds = 0.0
	elif sky_seconds < 0.0:
		sky_seconds = float(plant.ticks) / plant.HZ if motion_enabled else 0.0
	elif motion_enabled:
		sky_seconds = float(plant.ticks) / plant.HZ

func sky_weights() -> Array:
	if sky_seconds < 0.0:
		return [2, 2, 0.0]
	for i in 3:
		var start = 40.0 + i * 45.0
		if sky_seconds < start:
			return [i, i, 0.0]
		if sky_seconds < start + 5.0:
			return [i, i + 1, (sky_seconds - start) / 5.0]
	return [3, 3, 0.0]

func sky_disk(cx: int, cy: int, radius: int, color: Color):
	if color.a <= 0.0:
		return
	for dy in range(-radius, radius + 1):
		var half = int(sqrt(radius * radius - dy * dy))
		if dy < 6 or dy % 5 != 0:
			draw_rect(Rect2(cx-half,cy+dy,half*2,1),color)

func sky_moon(opacity: float):
	if opacity <= 0.0:
		return
	for dy in range(-17, 18):
		var half = int(sqrt(289 - dy * dy))
		var left = maxi(475 - half, 468 + half)
		draw_rect(Rect2(left, 49 + dy, 475 + half - left, 1), Color(0.9,0.94,1.0,opacity))

func _process(delta: float):
	if not plant:
		return
	var target = 0.0 if plant.outage or plant.phase >= plant.Phase.TRIPPED else clampf(plant.power / 100.0, 0.0, 1.0)
	var previous = glow
	glow = move_toward(glow, target, delta * 0.35)
	if not is_equal_approx(previous, glow):
		queue_redraw()

func box(x: float, y: float, w: float, h: float, color: String):
	draw_rect(Rect2(round(x), round(y), round(w), round(h)), Color(color))

func pipe(x, y, w, h, color, direction := 1):
	box(x-1,y-1,w+2,h+2,INK)
	box(x,y,w,h,color)
	if w > h:
		box(x,y,w,1,LIGHT)
		for i in range(0, w-8, 17):
			var offset = fposmod(i + direction * time * 14, w-6)
			box(x+offset,y+1,4,2,"fff2b0")

func tank(x, y, w, h):
	box(x+5,y,w-10,h,INK)
	box(x,y+5,w,h-10,INK)
	box(x+6,y+2,w-12,h-4,EDGE)
	box(x+2,y+6,w-4,h-12,EDGE)
	box(x+4,y+7,w-8,h-14,WALL)
	box(x+5,y+7,2,h-14,LIGHT)
	box(x+w-10,y+7,6,h-14,"253153")
	for dy in [9,h-12]:
		box(x-1,y+dy,w+2,3,INK)
		box(x,y+dy,w,1,LIGHT)

func tower(x):
	for y in range(64):
		var radius = 12 + int(pow((y-20)/12.0,2))
		box(x-radius,48+y,2*radius,1,"745775")
		box(x-radius,48+y,radius,1,"bb7983")
		box(x-radius,48+y,3,1,"ed9b83")
	box(x-16,46,32,4,"654b6e")
	box(x-16,46,32,1,"ffa382")
	for i in range(14):
		var age = fmod(i*3+time*5,42)
		var size = int(7+age/3)
		var px = x+age*0.8+sin(age)*3
		box(px-size,43-age,size*2,size,"f3d9d4")
		box(px-size+2,41-age,size*2-4,4,"fff4e3")

func _draw():
	if not plant:
		return
	var phase = sky_weights()
	var weights = [0.0, 0.0, 0.0, 0.0]
	weights[phase[0]] += 1.0 - phase[2]
	weights[phase[1]] += phase[2]
	for i in range(9):
		draw_rect(Rect2(0,i*13,640,13),Color(SKIES[phase[0]][i]).lerp(Color(SKIES[phase[1]][i]),phase[2]))
	for i in range(48):
		draw_rect(Rect2(i*97%640,i*17%44,1,1),Color(1.0,0.9,0.8,maxf(weights[2],weights[3])))
	sky_disk(255,24,19,Color(1.0,0.91,0.67,weights[0]))
	sky_disk(475,49,23,Color(1.0,0.89,0.60,weights[2]))
	sky_moon(weights[3])
	for i in range(15):
		var x = (i*163)%640
		var y = 16+(i*29)%55
		var cloud = Color("ed9592").lerp(Color("bacddd"),weights[0] + weights[1]).lerp(Color("50617f"),weights[3])
		draw_rect(Rect2(x,y,38,2),cloud)
		draw_rect(Rect2(x+10,y-2,17,2),cloud)
	for x in range(0,640,3):
		var y = 83+sin(x*.048)*7+cos(x*.08)*3+sin(x*.22)*2
		box(x,y,3,118-y,"795582")
		y = 94+sin(x*.032)*5+sin(x*.17)*2
		box(x,y,3,116-y,"50456b")
	tower(532)
	tower(575)
	box(0,112,640,43,"34517a")
	for i in range(115):
		box((i*71)%640,114+i*23%41,3+i%11,1,"9c7993" if i%3 else "577ba2")
	# Building foundations and gantry.
	box(12,140,614,9,INK)
	box(14,140,610,2,EDGE)
	for x in range(20,630,20):
		box(x,144,8,2,"586382")
	box(26,54,211,85,INK)
	for i in range(14):
		var dx = int(40-sqrt(1600-pow(39-i*3,2)))
		box(26+dx,15+i*3,211-2*dx,3,EDGE)
		if i > 0:
			box(31+dx,15+i*3,201-2*dx,3,WALL)
	box(31,53,201,87,WALL)
	for x in range(75,200,30):
		box(x,20,2,27,"4f5d80")
	box(106,26,48,15,INK)
	for x in range(110,151,7):
		box(x,30,4,7,"ffbf73")
	box(38,59,187,81,INK)
	box(38,48,187,9,INK)
	for x in range(40,222,10):
		box(x,50,7,5,"ffbf73" if x%30 else "9ca3be")
	box(243,68,185,72,INK)
	box(243,66,185,3,EDGE)
	box(247,71,177,67,"273351")
	for x in range(250,420,12):
		box(x,74,9,6,"e5a369")
		box(x,80,2,55,WALL)
	for x in [46,153,219,251,419]:
		box(x,60 if x<240 else 82,3,57,WALL)
	# Coolant circuit and core.
	pipe(98,83,83,5,HOT)
	pipe(99,119,84,5,COLD,-1)
	tank(55,61,57,76)
	box(64,78,38,42,INK)
	if glow > 0.0:
		draw_rect(Rect2(49,65,68,68),Color(0.05,0.36,1.0,glow*0.28))
		draw_rect(Rect2(57,72,52,55),Color(0.12,0.58,1.0,glow*0.5))
		draw_rect(Rect2(63,78,40,43),Color(0.20,0.75,1.0,glow*0.9))
		draw_rect(Rect2(60,75,46,49),Color(0.1,0.55,1.0,glow*0.2),false,2)
	for x in range(67,102,6):
		box(x,87,4,29,Color("244269").lerp(Color("55bcff"),glow).to_html(false))
		box(x,91,2,23,Color("52617d").lerp(Color("b8edff"),glow).to_html(false))
		box(x,55,3,60-plant.rods*.32,LIGHT)
	box(63,55,40,4,EDGE)
	tank(166,60,44,74)
	box(174,74,28,44,INK)
	for i in range(6):
		box(176,78+i*6,24,3,HOT if i<3 else COLD)
		box(176+21*(i%2),80+i*6,3,5,HOT if i<3 else COLD)
	draw_string(ThemeDB.fallback_font,Vector2(119,95),"FLOW",HORIZONTAL_ALIGNMENT_LEFT,-1,6,Color(LIGHT))
	box(116,96,39,9,INK)
	box(118,98,35,5,"263f5a")
	box(118,98,35*clampf(plant.actual_flow()/100.0,0,1),5,COLD)
	tank(126,110,24,22)
	box(131,116,14,9,"ff525d" if plant.fault else COLD)
	box(137,116,2,9,INK)
	# Secondary steam circuit, rotating turbine, condenser and generator.
	pipe(186,40,92,7,LIGHT)
	for i in range(7):
		var puff = fposmod(i * 14 + time * 16, 86)
		box(189+puff,37+sin(puff*0.15)*2,7,5,"ffffff")
	pipe(186,42,5,20,LIGHT)
	pipe(273,42,5,48,LIGHT)
	pipe(314,109,5,20,LIGHT)
	pipe(204,126,112,4,"7bb6e9",-1)
	tank(265,118,65,21)
	box(273,125,49,6,COLD)
	box(261,97,128,6,EDGE)
	for i in range(9):
		var h = 7+i
		box(268+i*7,100-h,6,h*2,INK)
		box(268+i*7,100-h,4,h*2,EDGE)
		box(268+i*7,100-h+int(time*26+i*4)%(h*2),4,2,LIGHT)
	box(265,99,66,3,"ffbf73")
	tank(350,82,58,39)
	for x in range(360,399,4):
		box(x,92,2,18,LIGHT)
	box(359,120,40,15,INK)
	box(362,123,34,9,WALL)
	for i in range(8):
		box(364+i*4,125,2,5,COLD if plant.output>i*12 else INK)
	# Switchyard and transmission lines.
	for x in [462,607]:
		for i in range(30):
			var w = 2+int(i*.58)
			box(x-w,51+3*i,2,3,INK)
			box(x+w,51+3*i,2,3,INK)
			if i%6==0:
				box(x-w,51+3*i,w*2,2,INK)
			box(x-w+int(2*w*abs(i%12-6)/6),51+3*i,2,3,INK)
		for y in [66,81]:
			box(x-20,y,41,2,INK)
			box(x-19,y+2,3,4,EDGE)
			box(x+16,y+2,3,4,EDGE)
		box(x,48,2,3,"ff5847")
	for x in range(145):
		for y in [68,83]:
			box(462+x,y+sin(x*PI/145)*10,1,1,INK)
	pipe(405,99,59,3,"ffd478")
	for x in range(436,603,26):
		box(x,124,19,16,INK)
		box(x+2,126,15,11,WALL)
		for j in range(3):
			box(x+3+5*j,116,2,9,EDGE)
			box(x+2+5*j,118,4,2,INK)
	# New hardware uses visible mint and gold details, with different silhouettes.
	if plant.upgraded_rpv:
		for y in [70,109,129]:
			box(52,y,5,4,"69e3bf")
			box(112,y,5,4,"69e3bf")
		box(53,61,61,3,"69e3bf")
	if plant.upgraded_steam:
		box(211,77,9,38,INK)
		box(213,79,6,34,"69e3bf")
		for y in range(82,110,5):
			box(211,y,10,2,"ffce66")
	if plant.efficient:
		box(350,78,58,4,"69e3bf")
		for x in range(355,406,7):
			box(x,85,3,7,"ffce66")
	if plant.upgraded_grid:
		for x in range(436,603,26):
			box(x+2,126,15,2,"69e3bf")
			box(x+3,119,13,3,"ffce66")

	# Model-specific accents make efficiency and capacity equipment distinguishable.
	if plant.equipment_models[0] == 1:
		box(52,65,5,50,"ffce66")
	if plant.equipment_models[1] == 1:
		box(211,77,5,38,"ffce66")
	if plant.equipment_models[2] == 2:
		for x in range(350,410,8):
			box(x,76,5,12,"ffce66")
	if plant.equipment_models[3] == 1:
		for x in range(436,603,26):
			box(x+3,119,13,3,"ffce66")
