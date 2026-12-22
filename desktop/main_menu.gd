extends Control

signal start_requested(game_mode: String, scenario: String, station_name: String, resume: bool, slot: int)
signal continue_requested(game_mode: String)
signal restore_requested(game_mode: String, autosave_index: int, slot: int)
signal education_requested
signal training_requested
signal motion_changed(enabled: bool)
signal music_changed(enabled: bool)
signal skip_music_requested
signal tilt_changed(enabled: bool)

const Plant = preload("res://plant.gd")
const CareerSaves = preload("res://career_saves.gd")
const Pixels = preload("res://pixels.gd")
const BG = Color("101629")
const PANEL = Color("1c263f")
const WHITE = Color("f5f2e7")
const MUTED = Color("acbcd3")
const MINT = Color("67e4c4")
const GOLD = Color("ffbe70")
const SETTINGS_PATH = "user://smooth-operator-settings.cfg"
var page := "home"
var selected_mode := "campaign"
var selected_scenario := "starter"
var selected_slot := 0
var selected_auto := 0
var slot_purpose := "load"
var music := true
var motion := true
var tilt := false
var fullscreen := false
var controls := []
var name_input: LineEdit
var message := ""
var web_audio_pending := OS.has_feature("web")
var audio_prompt: Button

func _ready():
	get_window().size_changed.connect(queue_redraw)
	var settings = ConfigFile.new()
	if settings.load(SETTINGS_PATH) == OK:
		motion = settings.get_value("display","motion",true)
		tilt = settings.get_value("controls","tilt",false)
		music = settings.get_value("audio","music",true)
		fullscreen = settings.get_value("display","fullscreen",false)
	apply_display()
	show_home()

func _input(event):
	if web_audio_pending and ((event is InputEventMouseButton or event is InputEventScreenTouch or event is InputEventKey) and event.pressed):
		web_audio_pending = false
		if is_instance_valid(audio_prompt):
			controls.erase(audio_prompt)
			audio_prompt.queue_free()
			audio_prompt = null

func clear_controls():
	for control in controls:
		control.hide()
		control.queue_free()
	controls.clear()

func button(title: String, x: int, y: int, width: int, action: Callable, color := MINT):
	var item = Button.new()
	item.text = title
	item.position = Vector2(x,y)
	item.size = Vector2(width,44)
	item.add_theme_font_size_override("font_size",17)
	item.add_theme_color_override("font_color",BG)
	item.add_theme_color_override("font_hover_color",BG)
	item.add_theme_color_override("font_pressed_color",BG)
	item.add_theme_color_override("font_disabled_color",Color("8390a9"))
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style = StyleBoxFlat.new()
		style.set_corner_radius_all(7)
		style.bg_color = color if state == "normal" else color.lightened(0.13)
		if state == "disabled":
			style.bg_color = Color("29334a")
		if state == "focus":
			style.bg_color = Color.TRANSPARENT
			style.set_border_width_all(2)
			style.border_color = WHITE
		item.add_theme_stylebox_override(state,style)
	item.pressed.connect(action)
	add_child(item)
	controls.append(item)
	return item

func show_home():
	clear_controls()
	page = "home"
	message = ""
	if web_audio_pending and music:
		audio_prompt = button("Click or tap to enable sound",920,16,320,func(): pass,GOLD)
	var titles = ["Campaign", "Free Play", "Tutorial", "Educational mode"]
	var actions = [func(): show_mode("campaign"), func(): show_mode("free-play"),
		func(): training_requested.emit(), func(): education_requested.emit()]
	for i in titles.size():
		var card = button(titles[i],40+i*302,38,294,actions[i])
		card.size.y = 220
		card.add_theme_font_size_override("font_size",20)
		card.add_theme_color_override("font_color",WHITE)
		card.add_theme_color_override("font_hover_color",WHITE)
		card.add_theme_color_override("font_pressed_color",WHITE)
		card.tooltip_text = titles[i]
		for state in ["normal", "hover", "pressed", "focus"]:
			var style = StyleBoxFlat.new()
			style.bg_color = Color(1,1,1,0.07) if state == "hover" else Color(1,1,1,0.12) if state == "pressed" else Color.TRANSPARENT
			style.content_margin_top = 150
			if state == "focus":
				style.set_border_width_all(3)
				style.border_color = WHITE
			card.add_theme_stylebox_override(state,style)
	button("Settings",440,278,180,show_settings,GOLD)
	if not OS.has_feature("mobile"):
		button("Quit",660,278,180,func(): get_tree().quit(),GOLD)
	queue_redraw()

func show_mode(game_mode: String):
	clear_controls()
	page = "mode"
	selected_mode = game_mode
	selected_scenario = "starter"
	message = ""
	var saves = CareerSaves.for_mode(selected_mode)
	var continue_button = button("Continue",40,170,270,func(): continue_requested.emit(selected_mode))
	continue_button.disabled = saves.continue_record() == null
	button("New Game",340,170,270,func(): show_slots("new"))
	var load_button = button("Load Game",640,170,270,func(): show_slots("load"))
	load_button.disabled = saves.data.slots.all(func(slot): return slot == null)
	var history_button = button("Autosave History",940,170,270,show_history)
	history_button.disabled = saves.data.autosaves.is_empty()
	button("Back",40,266,180,show_home,GOLD)
	if not saves.readable:
		message = "The save file could not be read."
	queue_redraw()

func checkpoint_label(record: Dictionary) -> String:
	var snapshot = record.snapshot
	var phase = clampi(int(snapshot.get("phase",0)),0,5)
	var status = ["Planning","In progress","Paused","Handover","Tripped","Fuel exhausted"][phase]
	if snapshot.get("outage",false):
		status = "Outage"
	var saved_at = str(record.get("saved_at","Legacy save")).replace("T"," ").left(19)
	return "%s · Shift %d · %s · %d Ƒ · %s" % [snapshot.get("station_name",Plant.Campaign.TITLE), snapshot.get("shift",1),status,roundi(snapshot.get("cash",0)),saved_at]

func slot_button(title: String, index: int, callback: Callable, color := MUTED) -> Button:
	var entry = button(title,40+int(index/5)*600,68+(index%5)*49,570,callback,color)
	entry.clip_text = true
	entry.add_theme_font_size_override("font_size",13)
	entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
	for state in ["normal","hover","pressed","disabled","focus"]:
		var style = entry.get_theme_stylebox(state).duplicate()
		style.content_margin_left = 12
		style.content_margin_right = 12
		entry.add_theme_stylebox_override(state,style)
	entry.tooltip_text = title
	return entry

func show_slots(purpose: String):
	clear_controls()
	page = "slots"
	slot_purpose = purpose
	message = ""
	var saves = CareerSaves.for_mode(selected_mode)
	for index in CareerSaves.LIMIT:
		var record = saves.slot_record(index)
		var title = "%02d · %s" % [index+1,checkpoint_label(record) if record != null else "Empty"]
		var entry = slot_button(title,index,func():
			selected_slot = index
			if purpose == "new":
				show_create()
			else:
				start_requested.emit(selected_mode,"starter","",true,index))
		entry.disabled = (purpose == "load" and record == null) or not saves.readable
	button("Back",1010,10,200,func(): show_mode(selected_mode),GOLD)
	queue_redraw()

func show_history():
	clear_controls()
	page = "history"
	message = ""
	var saves = CareerSaves.for_mode(selected_mode)
	for index in saves.data.autosaves.size():
		var record = saves.data.autosaves[index]
		var title = "%sSlot %02d · %s" % ["Latest · " if index == 0 else "",record.slot+1,checkpoint_label(record)]
		slot_button(title,index,func(): show_restore_slots(index),MINT if index == 0 else MUTED)
	if saves.data.autosaves.is_empty():
		message = "No completed-shift autosaves available."
	button("Back",1010,10,200,func(): show_mode(selected_mode),GOLD)
	queue_redraw()

func show_restore_slots(index: int):
	clear_controls()
	page = "restore"
	selected_auto = index
	message = ""
	var saves = CareerSaves.for_mode(selected_mode)
	if index < 0 or index >= saves.data.autosaves.size():
		show_history()
		return
	var source = saves.data.autosaves[index]
	for slot in CareerSaves.LIMIT:
		var record = saves.slot_record(slot)
		var original = record != null and record.career_id == source.career_id
		var title = "%02d · %s%s" % [slot+1,"Original · " if original else "",checkpoint_label(record) if record != null else "Empty"]
		slot_button(title,slot,func(): confirm_restore(index,slot),MINT if original else MUTED)
	button("Back",1010,10,200,show_history,GOLD)
	queue_redraw()

func confirm_restore(index: int, slot: int):
	var saves = CareerSaves.for_mode(selected_mode)
	var occupied = saves.slot_record(slot) != null
	var dialog = ConfirmationDialog.new()
	dialog.title = "Restore autosave?"
	dialog.ok_button_text = "Restore"
	dialog.dialog_text = "Replace the career in slot %d with this autosave?" % (slot+1) if occupied else "Restore this autosave into empty slot %d?" % (slot+1)
	add_child(dialog)
	dialog.confirmed.connect(func(): restore_requested.emit(selected_mode,index,slot); dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

func show_create():
	clear_controls()
	page = "create"
	message = ""
	name_input = LineEdit.new()
	name_input.text = Plant.Campaign.TITLE
	name_input.max_length = 28
	name_input.placeholder_text = Plant.Campaign.TITLE
	name_input.position = Vector2(40,114)
	name_input.size = Vector2(430,44)
	name_input.add_theme_font_size_override("font_size",18)
	add_child(name_input)
	controls.append(name_input)
	if selected_mode == "free-play":
		for i in Plant.SCENARIOS.size():
			var scenario = Plant.SCENARIOS[i]
			var title = ["Starter PWR","Established","Fleet · Later","Medium 4×4","Large 5×5"][i]
			var choice = button(title,520+i*143,114,135,func():
				selected_scenario = scenario
				update_scenario_buttons(),PANEL.lightened(0.55))
			choice.add_theme_font_size_override("font_size",13)
			choice.disabled = scenario == "fleet"
			choice.set_meta("scenario",scenario)
		update_scenario_buttons()
	button("Start station",40,211,284,confirm_start)
	button("Back",346,211,180,func(): show_slots("new"),GOLD)
	queue_redraw()

func update_scenario_buttons():
	for item in controls:
		if item.has_meta("scenario"):
			var active = selected_scenario == item.get_meta("scenario")
			var style = item.get_theme_stylebox("normal").duplicate()
			style.bg_color = MINT if active else Color("8c9bb4")
			item.add_theme_stylebox_override("normal",style)
			var base = ["Starter PWR","Established","Fleet · Later","Medium 4×4","Large 5×5"][Plant.SCENARIOS.find(item.get_meta("scenario"))]
			item.text = ("✓  " if active else "") + base
	queue_redraw()

func confirm_start():
	var name_value = name_input.text
	if CareerSaves.for_mode(selected_mode).slot_record(selected_slot) != null:
		var dialog = ConfirmationDialog.new()
		dialog.title = "Start a new game?"
		dialog.ok_button_text = "Replace slot"
		dialog.dialog_text = "Replace career slot %d? Its historical shift-end autosaves will remain until they roll off." % (selected_slot+1)
		add_child(dialog)
		dialog.confirmed.connect(func(): start_requested.emit(selected_mode,selected_scenario,name_value,false,selected_slot); dialog.queue_free())
		dialog.canceled.connect(dialog.queue_free)
		dialog.popup_centered()
	else:
		start_requested.emit(selected_mode,selected_scenario,name_value,false,selected_slot)

func show_settings():
	clear_controls()
	page = "settings"
	message = ""
	if not OS.has_feature("mobile"):
		button("Fullscreen: " + ("On" if fullscreen else "Off"),40,130,280,func():
			fullscreen = not fullscreen
			save_settings()
			apply_display()
			show_settings(),GOLD)
	button("Animation: " + ("On" if motion else "Off"),40 if OS.has_feature("mobile") else 342,130,280,func():
		motion = not motion
		save_settings()
		motion_changed.emit(motion)
		show_settings(),GOLD)
	button("Music: " + ("On" if music else "Off"),342 if OS.has_feature("mobile") else 644,130,280,func():
		music = not music
		save_settings()
		music_changed.emit(music)
		show_settings(),GOLD)
	button("Skip normal track",40,194,280,func(): skip_music_requested.emit(),GOLD)
	if OS.has_feature("mobile"):
		button("Tilt controls: "+("On" if tilt else "Off"),342,194,280,func():
			tilt = not tilt
			save_settings()
			tilt_changed.emit(tilt)
			show_settings(),GOLD)
	button("Back",40,266,180,show_home,GOLD)
	queue_redraw()

func apply_display():
	if not OS.has_feature("mobile") and DisplayServer.get_name() != "headless":
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)

func save_settings():
	var config = ConfigFile.new()
	config.set_value("display","fullscreen",fullscreen)
	config.set_value("display","motion",motion)
	config.set_value("audio","music",music)
	config.set_value("controls","tilt",tilt)
	config.save(SETTINGS_PATH)

func text_at(text: String, x: int, y: int, size := 18, color := WHITE):
	draw_string(ThemeDB.fallback_font,Vector2(x,y),text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

func draw_home_card(index: int, x: int):
	# Shared pixel-art palette; each illustration depicts a different way to play.
	draw_rect(Rect2(x,38,294,220),PANEL)
	draw_rect(Rect2(x+8,46,278,132),Color("273c59"))
	draw_rect(Rect2(x+8,150,278,28),Color("456c69"))
	if index < 2:
		draw_rect(Rect2(x+22,59,46,6),Color("647d97"))
		draw_rect(Rect2(x+32,53,24,6),Color("647d97"))
		draw_rect(Rect2(x+163,62,38,5),Color("647d97"))
		if index == 1:
			draw_rect(Rect2(x+8,136,278,14),Color("60918b"))
			draw_rect(Rect2(x+22,117,50,33),Color("557e79"))
			draw_rect(Rect2(x+232,108,38,42),Color("557e79"))
			draw_rect(Rect2(x+22,123,7,27),Color("354f57"))
			draw_rect(Rect2(x+16,116,19,10),Color("82b398"))
			draw_rect(Rect2(x+246,116,7,34),Color("354f57"))
			draw_rect(Rect2(x+237,109,25,11),Color("82b398"))
		draw_rect(Rect2(x+74,100,150,65),Color("9aadc0"))
		draw_rect(Rect2(x+88,88,68,77),Color("c3d2d3"))
		draw_rect(Rect2(x+102,78,40,12),Color("c3d2d3"))
		draw_rect(Rect2(x+166,105,42,60),Color("71899e"))
		draw_rect(Rect2(x+81,97,82,5),Color("e2e8dd"))
		draw_rect(Rect2(x+171,111,32,28),Color("354c61"))
		for n in 3:
			draw_rect(Rect2(x+175,115+n*7,24,3),Color("9cd5cf"))
		draw_rect(Rect2(x+107,139,23,26),Color("526a7c"))
		draw_rect(Rect2(x+115,142,7,23),Color("e1c47e"))
		for n in 3:
			draw_rect(Rect2(x+92+n*20,117,10,12),Color("67e4c4"))
		if index == 0:
			draw_rect(Rect2(x+222,64,5,45),WHITE)
			draw_rect(Rect2(x+227,64,28,18),GOLD)
			draw_rect(Rect2(x+232,69,13,4),Color("fff0bf"))
			draw_rect(Rect2(x+20,153,43,9),Color("d5b77c"))
			draw_rect(Rect2(x+28,145,5,8),Color("d5b77c"))
			draw_rect(Rect2(x+39,139,5,14),Color("d5b77c"))
			draw_rect(Rect2(x+50,132,5,21),Color("d5b77c"))
	elif index == 2:
		draw_rect(Rect2(x+190,56,60,44),Color("71899e"))
		draw_rect(Rect2(x+195,61,50,34),Color("172e47"))
		draw_rect(Rect2(x+201,79,6,9),MINT)
		draw_rect(Rect2(x+211,71,6,17),MINT)
		draw_rect(Rect2(x+221,76,6,12),GOLD)
		draw_rect(Rect2(x+231,66,6,22),MINT)
		draw_rect(Rect2(x+112,120,125,41),Color("71899e"))
		draw_rect(Rect2(x+120,126,108,21),Color("1b526b"))
		for n in 5:
			draw_rect(Rect2(x+126+n*18,132,10,8),[MINT,GOLD,WHITE][n%3])
		draw_rect(Rect2(x+185,151,35,5),Color("b8d5d4"))
		Pixels.draw(self,"cat",x+38,67,5)
	else:
		draw_rect(Rect2(x+30,91,62,9),Color("91aabc"))
		draw_rect(Rect2(x+30,91,9,47),Color("91aabc"))
		draw_rect(Rect2(x+30,130,62,8),Color("91aabc"))
		draw_rect(Rect2(x+39,101,44,28),Color("335e75"))
		for n in 3:
			draw_rect(Rect2(x+47+n*11,106,5,17),Color("a9e3dd"))
		draw_rect(Rect2(x+92,58,112,106),Color("9aadc0"))
		draw_rect(Rect2(x+100,53,96,7),Color("d8e2d9"))
		draw_rect(Rect2(x+104,70,88,82),Color("1b526b"))
		draw_rect(Rect2(x+116,81,64,62),Color("63c9e8"))
		for n in 4:
			draw_rect(Rect2(x+121+n*16,88,8,47),Color("f4d791"))
		draw_rect(Rect2(x+204,90,42,8),Color("9aadc0"))
		draw_rect(Rect2(x+238,90,8,48),Color("9aadc0"))
		draw_rect(Rect2(x+204,130,42,8),Color("9aadc0"))
		draw_rect(Rect2(x+213,104,17,17),Color("ffce66"))
		draw_rect(Rect2(x+218,108,7,9),Color("273c59"))
	if DisplayServer.get_name() == "headless" or DisplayServer.window_get_size().x >= 1000:
		var descriptions = ["Build your career", "Run your plant", "Learn with Alfredo", "Explore nuclear energy"]
		draw_string(ThemeDB.fallback_font,Vector2(x,245),descriptions[index],HORIZONTAL_ALIGNMENT_CENTER,294,15,MUTED)

func _draw():
	draw_rect(Rect2(0,0,1280,340),BG)
	if page == "home":
		for i in 4:
			draw_home_card(i,40+i*302)
	elif page == "mode":
		text_at("Campaign" if selected_mode == "campaign" else "Free Play",40,54,34)
		text_at("Coastal Station campaign" if selected_mode == "campaign" else "An open-ended power business.",40,88,18,MUTED)
		text_at("Continue your last career, load a manual save, or restore a shift-end autosave.",40,123,18,MUTED)
	elif page == "history":
		text_at("Campaign shift-end autosaves" if selected_mode == "campaign" else "Free Play shift-end autosaves",40,44,28)
	elif page in ["slots","restore"]:
		text_at("Restore autosave into slot" if page == "restore" else ("Choose a slot for New Game" if slot_purpose == "new" else "Load manual save"),40,44,28)
	elif page == "create":
		text_at("Name your station · Slot %d" % (selected_slot+1),40,54,30)
		text_at("Station name",40,106,16,MUTED)
		if selected_mode == "free-play":
			text_at("Starting scenario",520,106,16,MUTED)
			var descriptions = {"starter":"One starter reactor and a small budget.",
				"established":"An experienced crew, upgraded equipment and extra capital.",
				"fleet":"Available when fleet management is implemented.",
				"medium":"A medium reactor with 16 fuel positions.",
				"large":"A large reactor with 25 fuel positions."}
			text_at(descriptions[selected_scenario],520,185,17,MUTED)
	elif page == "settings":
		text_at("Settings",40,55,34)
		text_at("Choose your display and motion preferences.",40,88,18,MUTED)
	if not message.is_empty():
		text_at(message,40,325,15,GOLD)
