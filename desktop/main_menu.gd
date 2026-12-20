extends Control

signal start_requested(game_mode: String, scenario: String, station_name: String, resume: bool, save_index: int)
signal education_requested
signal training_requested
signal motion_changed(enabled: bool)
signal music_changed(enabled: bool)
signal skip_music_requested
signal tilt_changed(enabled: bool)

const Plant = preload("res://plant.gd")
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
	button("Campaign",64,180,254,func(): show_mode("campaign"))
	button("Free Play",686,180,254,func(): show_mode("free-play"))
	button("Tutorial",40,266,180,func(): training_requested.emit(),GOLD)
	button("Educational mode",424,266,240,func(): education_requested.emit(),GOLD)
	button("Settings",232,266,180,show_settings,GOLD)
	if not OS.has_feature("mobile"):
		button("Quit",1059,266,180,func(): get_tree().quit(),GOLD)
	queue_redraw()

func show_mode(game_mode: String):
	clear_controls()
	page = "mode"
	selected_mode = game_mode
	selected_scenario = "starter"
	message = ""
	button("Continue",40,170,284,func():
		start_requested.emit(selected_mode,"starter","",true,0))
	var continue_button = controls[-1]
	var history = Plant.read_save_history(Plant.mode_save_path(selected_mode))
	continue_button.disabled = history.is_empty()
	button("New Game",346,170,284,func(): show_create())
	var history_button = button("Save history",652,170,284,show_history)
	history_button.disabled = history.is_empty()
	button("Back",40,266,180,show_home,GOLD)
	queue_redraw()

func show_history():
	clear_controls()
	page = "history"
	message = ""
	var history = Plant.read_save_history(Plant.mode_save_path(selected_mode))
	for index in history.size():
		var snapshot = history[index]
		var phase = clampi(int(snapshot.get("phase",0)),0,5)
		var status = ["Planning","In progress","Paused","Handover","Tripped","Fuel exhausted"][phase]
		if snapshot.get("outage",false):
			status = "Outage"
		var saved_at = str(snapshot.get("saved_at","Legacy save")).replace("T"," ").left(19)
		if phase in [1,2]:
			var elapsed = int(snapshot.get("ticks",0)) / Plant.HZ
			status += " %02d:%02d" % [elapsed/60,elapsed%60]
		var title = "%s%s   ·   Shift %d   ·   %s   ·   %.0f Ƒ   ·   %s" % [
			"Latest · " if index == 0 else "",snapshot.get("station_name",Plant.Campaign.TITLE), snapshot.get("shift",1), status, snapshot.get("cash",0), saved_at]
		var entry = button(title,40,67+index*49,930,func(): start_requested.emit(selected_mode,"starter","",true,index),MINT if index == 0 else MUTED)
		entry.clip_text = true
		entry.add_theme_font_size_override("font_size",15)
		entry.alignment = HORIZONTAL_ALIGNMENT_LEFT
		for state in ["normal","hover","pressed","disabled","focus"]:
			var style = entry.get_theme_stylebox(state).duplicate()
			style.content_margin_left = 14
			style.content_margin_right = 14
			entry.add_theme_stylebox_override(state,style)
		entry.tooltip_text = title
	if history.is_empty():
		message = "No readable snapshots available."
	button("Back",1000,266,220,func(): show_mode(selected_mode),GOLD)
	queue_redraw()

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
			var title = ["Starter PWR","Established station","Small fleet · Later"][i]
			var choice = button(title,520+i*243,114,221,func():
				selected_scenario = scenario
				update_scenario_buttons(),PANEL.lightened(0.55))
			choice.disabled = scenario == "fleet"
			choice.set_meta("scenario",scenario)
		update_scenario_buttons()
	button("Start station",40,211,284,confirm_start)
	button("Back",346,211,180,func(): show_mode(selected_mode),GOLD)
	queue_redraw()

func update_scenario_buttons():
	for item in controls:
		if item.has_meta("scenario"):
			var active = selected_scenario == item.get_meta("scenario")
			var style = item.get_theme_stylebox("normal").duplicate()
			style.bg_color = MINT if active else Color("8c9bb4")
			item.add_theme_stylebox_override("normal",style)
			var base = ["Starter PWR","Established station","Small fleet · Later"][Plant.SCENARIOS.find(item.get_meta("scenario"))]
			item.text = ("✓  " if active else "") + base
	queue_redraw()

func confirm_start():
	var name_value = name_input.text
	if FileAccess.file_exists(Plant.mode_save_path(selected_mode)):
		var dialog = ConfirmationDialog.new()
		dialog.title = "Start a new game?"
		dialog.ok_button_text = "Replace history"
		dialog.dialog_text = "Replace all saved checkpoints for this mode? The other mode will keep its history."
		add_child(dialog)
		dialog.confirmed.connect(func(): start_requested.emit(selected_mode,selected_scenario,name_value,false,0); dialog.queue_free())
		dialog.canceled.connect(dialog.queue_free)
		dialog.popup_centered()
	else:
		start_requested.emit(selected_mode,selected_scenario,name_value,false,0)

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

func _draw():
	draw_rect(Rect2(0,0,1280,340),BG)
	if page == "home":
		text_at("Keep the grid humming.",40,55,34)
		text_at("Operate a station. Build your team. Grow the fleet.",40,88,18,MUTED)
		draw_rect(Rect2(40,108,598,136),PANEL)
		draw_rect(Rect2(662,108,578,136),PANEL)
		text_at("Coastal Station",64,144,22)
		text_at("Follow contracts and grow a fleet.",64,164,15,MUTED)
		text_at("Your own station",686,144,22)
		text_at("An open-ended power business.",686,164,15,MUTED)
		Pixels.draw(self,"cat",475,122,5)
		Pixels.draw(self,"bolt",1114,135,10)
	elif page == "mode":
		text_at("Campaign" if selected_mode == "campaign" else "Free Play",40,54,34)
		text_at("Coastal Station campaign" if selected_mode == "campaign" else "An open-ended power business.",40,88,18,MUTED)
		text_at("Continue the latest checkpoint, choose an older one, or start a new station.",40,123,18,MUTED)
	elif page == "history":
		text_at("Campaign saves" if selected_mode == "campaign" else "Free Play saves",40,44,28)
		text_at("Newest first",1000,52,16,MUTED)
		text_at("Select a checkpoint",1000,76,15,MUTED)
	elif page == "create":
		text_at("Name your station",40,54,30)
		text_at("Station name",40,106,16,MUTED)
		if selected_mode == "free-play":
			text_at("Starting scenario",520,106,16,MUTED)
			var descriptions = {"starter":"One starter reactor and a small budget.",
				"established":"An experienced crew, upgraded equipment and extra capital.",
				"fleet":"Available when fleet management is implemented."}
			text_at(descriptions[selected_scenario],520,185,17,MUTED)
	elif page == "settings":
		text_at("Settings",40,55,34)
		text_at("Choose your display and motion preferences.",40,88,18,MUTED)
	if not message.is_empty():
		text_at(message,40,325,15,GOLD)
