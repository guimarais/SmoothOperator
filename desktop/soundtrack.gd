extends AudioStreamPlayer

const NORMAL = [preload("res://audio/coastal.wav"),preload("res://audio/night_shift.wav"),preload("res://audio/grid_dub.wav")]
const TITLE = preload("res://audio/title_theme.wav")
const EMERGENCY = preload("res://audio/emergency.wav")
var caution_stream: AudioStream = load("res://audio/caution.wav") if ResourceLoader.exists("res://audio/caution.wav") else null
var track := 0
var warning := false
var severity := 0
var title_screen := true
var enabled := true
var normal_position := 0.0

func _ready():
	volume_db = -12.0
	finished.connect(next_track)
	play_current()

func play_current():
	stop()
	stream = TITLE if title_screen else (EMERGENCY if severity == 2 else (caution_stream if severity == 1 else NORMAL[track]))
	if enabled and DisplayServer.get_name() != "headless":
		play(normal_position if not title_screen and not warning else 0.0)

func next_track():
	if not warning and not title_screen:
		track = (track+1)%NORMAL.size()
		normal_position = 0.0
	play_current()

func set_context(on_title: bool, urgent: bool, caution := false):
	var next_severity = 2 if urgent else (1 if caution and caution_stream != null else 0)
	if on_title == title_screen and next_severity == severity:
		return
	if not title_screen and severity == 0 and playing:
		normal_position = get_playback_position()
	title_screen = on_title
	severity = next_severity
	warning = severity > 0
	play_current()

func set_enabled(value: bool):
	if enabled == value:
		return
	if not title_screen and not warning and playing:
		normal_position = get_playback_position()
	enabled = value
	if enabled:
		play_current()
	else:
		stop()

func skip_normal_track():
	track = (track+1)%NORMAL.size()
	normal_position = 0.0
	if not warning and not title_screen:
		play_current()

func _exit_tree():
	stop()
	stream = null
