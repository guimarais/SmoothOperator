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

func bounds(index: int) -> Rect2:
	if index == 0:
		return Rect2(730,590,240,104)
	var left = [0,20,520,270,1020,770][index]
	return Rect2(left,388,240,140)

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
			style.bg_color = Color.TRANSPARENT if state == "normal" else Color("ffffff13")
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
		var hotspot = make_button("",equipment_rects[index],func():
			inspect(5 if index == 3 and plant.fault else index),MINT,true)
		equipment_hotspots.append(hotspot)
	for index in Crew.ROLES.size():
		var rect = bounds(index)
		var role = Crew.ROLES[index]
		var header = make_button("",Rect2(rect.position+Vector2(4,4),Vector2(150,49)),func():
			inspect(index),MINT,true)
		headers.append(header)
		var mode = make_button("",Rect2(rect.position+Vector2(162,10),Vector2(70,30)),func():
			plant.set_role_auto(role,not plant.crew.autonomous(role))
			changed.emit(true),GOLD)
		mode.add_theme_font_size_override("font_size",13)
		modes.append(mode)
		if index == 5:
			pump = make_button("Backup pump",Rect2(rect.position+Vector2(12,65),Vector2(216,34)),func():
				plant.start_repair()
				changed.emit(false),GOLD)
			continue
		var button_y = 63 if index != 0 else 60
		minus.append(make_button("−",Rect2(rect.position+Vector2(12,button_y),Vector2(42,34)),func(): change_value(index,-5)))
		plus.append(make_button("+",Rect2(rect.position+Vector2(186,button_y),Vector2(42,34)),func(): change_value(index,5)))
	var turbine = bounds(2)
	follower = make_button("",Rect2(turbine.position+Vector2(104,108),Vector2(124,24)),func():
		plant.set_link(not plant.linked)
		changed.emit(true),GOLD)
	follower.add_theme_font_size_override("font_size",12)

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
		headers[i].tooltip_text = details(i)
		equipment_hotspots[i].tooltip_text = details(5 if i==3 and plant.fault else i)
		modes[i].text = "Player" if member.is_empty() else ("Course" if member.training else ("Auto" if plant.crew.autonomous(role) else "Assist"))
		modes[i].disabled = not controllable or plant.training or not plant.crew.available(role)
		modes[i].tooltip_text = "Switch " + role + " between manual assistance and autonomous operation"
		if i < 5:
			var enabled = can_adjust(i)
			minus[i].disabled = not enabled or plant.get(KEYS[i]) <= 0
			plus[i].disabled = not enabled or plant.get(KEYS[i]) >= 100
	pump.disabled = not (plant.phase == plant.Phase.RUNNING and plant.fault and plant.repair_ticks == 0)
	pump.text = "Repairing..." if plant.repair_ticks > 0 else ("Backup pump" if plant.fault else "Pump healthy")
	follower.visible = plant.follower and not plant.crew.autonomous("Turbineer")
	follower.text = "Linked" if plant.linked else "Link turbine"
	follower.disabled = plant.phase not in [plant.Phase.READY,plant.Phase.RUNNING]
	queue_redraw()

func details(index: int) -> String:
	var role = Crew.ROLES[index]
	var member = plant.crew.roster.get(role,{})
	if member.is_empty():
		return role + " · Player-operated · Hire staff at handover"
	if member.training:
		return role + " · " + member.name + " · Course in progress"
	var expertise = Crew.LEVELS[member.rank]
	if plant.crew.autonomous(role):
		return "%s · %s %s · Autonomous" % [role,member.name,expertise]
	return "%s · %s %s · %s +%.0f%%" % [role,member.name,expertise,BENEFITS[index],100*plant.crew.assist(role)]

func text_at(text: String, x: float, y: float, size := 15, color := WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func _draw():
	if not plant:
		return
	for index in Crew.ROLES.size():
		var rect = bounds(index)
		var x = rect.position.x
		var y = rect.position.y
		var role = Crew.ROLES[index]
		var member = plant.crew.roster.get(role,{})
		var tint = GOLD if selected == index else (RED if index == 5 and plant.fault else Color("52617d"))
		draw_rect(rect,PANEL)
		draw_rect(Rect2(rect.position,Vector2(rect.size.x,2)),tint)
		var anchors = [180,168,594,270,1110,765]
		if index > 0:
			var anchor = Vector2(anchors[index],366)
			draw_rect(Rect2(anchor-Vector2(3,3),Vector2(6,6)),tint)
			draw_line(anchor,Vector2(anchor.x,378),tint,2)
			draw_line(Vector2(anchor.x,378),Vector2(rect.get_center().x,y),tint,2)
		if member.is_empty():
			Pixels.draw(self,ICONS[index],int(x+13),int(y+14),3)
		else:
			Pixels.portrait(self,index,int(x+8),int(y+5),2,member.training>0,member.rank)
		text_at(role,x+46,y+22,16)
		text_at("Player-controlled" if member.is_empty() else member.name + " · " + Crew.LEVELS[member.rank],x+46,y+42,12,MUTED)
		if index == 5:
			text_at("Pump fault" if plant.fault else "Systems ready",x+12,y+126,14,RED if plant.fault else MINT)
			continue
		var value = int(plant.get(KEYS[index]))
		var title = LABELS[index]
		if index == 0:
			text_at("%s  %d%%" % [title,value],x+61,y+80,14,GOLD)
			continue
		text_at(title,x+12,y+60,12,MUTED)
		var value_text = "%d%%" % value
		draw_string(ThemeDB.fallback_font,Vector2(x+56,y+89),value_text,HORIZONTAL_ALIGNMENT_CENTER,128,20,WHITE)
		var goal = plant.target()
		match index:
			1,3: goal = mini(100,goal+5)
			4: goal = 100
		if plant.training and plant.cooling:
			goal = 55 if index==3 else (100 if index==4 else 0)
		var width = 80 if index==2 and follower.visible else 216
		draw_rect(Rect2(x+12,y+112,width,10),BG)
		draw_rect(Rect2(x+12,y+112,width*value/100.0,10),MINT)
		draw_rect(Rect2(x+12+width*goal/100.0-1,y+108,2,18),GOLD)
