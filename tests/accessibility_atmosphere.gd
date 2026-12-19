extends SceneTree

func _initialize():
	call_deferred("verify")

func verify():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	assert(game.soundtrack.title_screen and game.soundtrack.stream == game.soundtrack.TITLE)
	game.soundtrack.next_track()
	assert(game.soundtrack.track == 0 and game.soundtrack.stream == game.soundtrack.TITLE)
	game.show_education()
	assert(not game.soundtrack.title_screen and game.soundtrack.stream == game.soundtrack.NORMAL[0])
	assert(game.education.visible and not game.menu.visible)
	for lesson in range(5):
		game.education.select_lesson(lesson)
		assert(game.education.lesson == lesson)
	game.education.paused = true
	var clock = game.education.clock
	game.education._process(2)
	assert(game.education.clock == clock)
	game.hide_education()
	assert(game.menu.visible and game.soundtrack.stream == game.soundtrack.TITLE)
	game.selecting = false
	game.plant.toggle()
	game.refresh()
	assert(game.soundtrack.stream == game.soundtrack.NORMAL[0])
	var controls = game.plant_controls
	var original = game.plant.rods
	var key = InputEventKey.new()
	key.keycode = KEY_W
	key.pressed = true
	controls._unhandled_key_input(key)
	assert(game.plant.rods == original+5)
	controls.minus[1].pressed.emit()
	assert(game.plant.rods == original)
	game.station._process(2)
	assert(game.station.glow > 0)
	game.plant.fault = true
	game.refresh()
	assert(game.soundtrack.warning and game.soundtrack.stream == game.soundtrack.EMERGENCY)
	game.plant.fault = false
	game.refresh()
	assert(not game.soundtrack.warning and game.soundtrack.stream == game.soundtrack.NORMAL[0])
	game.soundtrack.next_track()
	assert(game.soundtrack.track == 1)
	game.plant.phase = game.Plant.Phase.TRIPPED
	game.station._process(10)
	assert(game.station.glow == 0)
	game.soundtrack.stop()
	game.queue_free()
	await process_frame
	print("Educational mode, keyboard/card actions, glow and soundtrack checks passed")
	quit()
