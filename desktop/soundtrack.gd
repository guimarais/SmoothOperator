extends AudioStreamPlayer

const NORMAL = [preload("res://audio/coastal.wav"),preload("res://audio/night_shift.wav"),preload("res://audio/grid_dub.wav")]
const TITLE = preload("res://audio/title_theme.wav")
const EMERGENCY = preload("res://audio/emergency.wav")
var track := 0
var warning := false
var title_screen := true
var enabled := true

func _ready():
	volume_db = -12.0
	finished.connect(next_track)
	play_current()

func play_current():
	stop()
	stream = TITLE if title_screen else (EMERGENCY if warning else NORMAL[track])
	if enabled and DisplayServer.get_name() != "headless":
		play()

func next_track():
	if not warning and not title_screen:
		track = (track+1)%NORMAL.size()
	play_current()

func set_context(on_title: bool, active_warning: bool):
	if on_title == title_screen and active_warning == warning:
		return
	title_screen = on_title
	warning = active_warning
	play_current()

func set_enabled(value: bool):
	if enabled == value:
		return
	enabled = value
	if enabled:
		play_current()
	else:
		stop()

func _exit_tree():
	stop()
	stream = null
