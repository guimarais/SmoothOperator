extends SceneTree

func _initialize():
	call_deferred("verify")

func verify():
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.start_training()
	var tutorial = game.tutorial
	tutorial.start_level(0)
	for i in range(3):
		tutorial.advance()
	for index in range(6):
		assert(tutorial.step == index + 3)
		game.plant_controls.headers[index].pressed.emit()
		tutorial._process(0)
	for offset in range(6):
		assert(tutorial.step == offset + 9)
		var index = [1,1,3,3,2,2][offset]
		var button = game.plant_controls.plus[index] if offset % 2 == 0 else game.plant_controls.minus[index]
		assert(button.focus_mode == Control.FOCUS_ALL)
		if offset == 0:
			var key_event = InputEventKey.new()
			key_event.pressed = true
			key_event.keycode = KEY_A
			game.plant_controls._unhandled_key_input(key_event)
			assert(tutorial.step == 9 and game.plant.rods == 50)
			key_event.keycode = KEY_W
			game.plant_controls._unhandled_key_input(key_event)
		else:
			button.pressed.emit()
		tutorial._process(0)
	for offset in range(12):
		assert(tutorial.step == offset + 15)
		game.plant_controls.modes[offset / 2].pressed.emit()
		tutorial._process(0)
	for index in range(6):
		assert(tutorial.step == index + 27)
		game.plant_controls.equipment_hotspots[index].pressed.emit()
		tutorial._process(0)
	assert(tutorial.step == 33)
	for i in range(3):
		game.play.pressed.emit()
		tutorial._process(0)
	assert(tutorial.step == 36)
	game.emergency.pressed.emit()
	tutorial._process(0)
	assert(tutorial.step == 37)
	for button in [game.plant_controls.modes[1],game.plant_controls.plus[0],game.plant_controls.minus[0],game.plant_controls.modes[1],game.plant_controls.pump,game.plant_controls.challenge_choices[1],game.plant_controls.grid_sync]:
		button.pressed.emit()
		tutorial._process(0)
	assert(tutorial.step == 44)
	game.plant_controls.balance_slider.value = 50
	for i in range(4 * game.plant.HZ):
		if not game.plant.challenges.is_empty():
			game.plant.adjust_balance(0, 50.0 - game.plant.challenges[0].dial)
		game.plant.tick()
	tutorial._process(0)
	assert(tutorial.step == 45)
	tutorial.buttons.back().pressed.emit()
	assert(0 in tutorial.completed)
	var progress = ConfigFile.new()
	assert(progress.load("user://tutorial-progress.cfg") == OK)
	assert(0 in progress.get_value("tutorial", "completed", []))
	for level in [1,2,3]:
		tutorial.start_level(level)
		game.plant_controls.plus[[1,3,2][level-1]].pressed.emit()
		tutorial._process(0)
		assert(tutorial.step == 1)
		tutorial.buttons.back().pressed.emit()
		assert(level in tutorial.completed)
	tutorial.start_level(4)
	game.plant_controls.pump.pressed.emit()
	tutorial._process(0)
	assert(tutorial.step == 1)
	game.plant_controls.challenge_choices[1].pressed.emit()
	tutorial._process(0)
	assert(tutorial.step == 2)
	game.plant_controls.grid_sync.pressed.emit()
	tutorial._process(0)
	assert(tutorial.step == 3)
	game.plant_controls.balance_slider.value = 50
	for i in range(4 * game.plant.HZ):
		if not game.plant.challenges.is_empty():
			game.plant.adjust_balance(0, 50.0 - game.plant.challenges[0].dial)
		game.plant.tick()
	tutorial._process(0)
	assert(tutorial.step == 4)
	tutorial.buttons.back().pressed.emit()
	assert(4 in tutorial.completed)
	tutorial.start_level(5)
	for button in [game.personnel_tab,game.staff_actions[1],game.staff_modes[1],game.personnel_tab,game.play,game.plant_controls.modes[1]]:
		button.pressed.emit()
		tutorial._process(0)
	assert(tutorial.step == 6)
	tutorial.buttons.back().pressed.emit()
	assert(5 in tutorial.completed)
	tutorial.start_level(6)
	tutorial.advance()
	for button in [game.order,game.core_button,game.core_view.outage_button]:
		button.pressed.emit()
		tutorial._process(0)
	assert(tutorial.step == 4)
	game.core_view.cells[0].pressed.emit()
	tutorial._process(0)
	game.core_view.install_button.pressed.emit()
	tutorial._process(0)
	game.core_view.close_button.pressed.emit()
	tutorial._process(0)
	assert(tutorial.step == 7)
	tutorial.buttons.back().pressed.emit()
	assert(6 in tutorial.completed)
	tutorial.start_level(8)
	for pair in [[3,12],[1,10],[2,9]]:
		for i in range(pair[1]):
			game.plant_controls.plus[pair[0]].pressed.emit()
			tutorial._process(0)
	assert(tutorial.step == 3)
	for i in range(45 * game.plant.HZ):
		game.plant.tick()
	tutorial._process(0)
	assert(tutorial.step == 4)
	tutorial.buttons.back().pressed.emit()
	assert(8 in tutorial.completed)
	tutorial.start_level(9)
	for pair in [[2,9],[1,10]]:
		for i in range(pair[1]):
			game.plant_controls.minus[pair[0]].pressed.emit()
			tutorial._process(0)
	assert(tutorial.step == 2)
	for i in range(90 * game.plant.HZ):
		game.plant.tick()
	tutorial._process(0)
	assert(tutorial.step == 3)
	tutorial.buttons.back().pressed.emit()
	assert(9 in tutorial.completed)
	tutorial.start_level(7)
	game.play.pressed.emit()
	tutorial._process(0)
	for index in [1,3,2]:
		var controls = game.plant_controls
		var key = controls.KEYS[index]
		var target: int = controls.operating_targets[key]
		while int(game.plant.get(key)) != target:
			var button = controls.plus[index] if game.plant.get(key) < target else controls.minus[index]
			button.pressed.emit()
		tutorial._process(0)
	assert(tutorial.step == 4 and not tutorial.freeze_simulation)
	game.plant.spawn_challenge(3)
	game.refresh()
	tutorial._process(0)
	assert(tutorial.step == 5 and tutorial.freeze_simulation)
	game.plant_controls.pump.pressed.emit()
	tutorial._process(0)
	assert(tutorial.step == 6)
	game.plant_controls.challenge_choices[1].pressed.emit()
	tutorial._process(0)
	assert(tutorial.step == 4)
	for i in range(4 * game.plant.HZ):
		game.plant.tick()
	game.plant.spawn_challenge(4)
	game.refresh()
	tutorial._process(0)
	assert(tutorial.step == 7)
	game.plant_controls.grid_sync.pressed.emit()
	tutorial._process(0)
	assert(tutorial.step == 8 and not tutorial.freeze_simulation)
	game.plant_controls.balance_slider.value = 50
	for i in range(4 * game.plant.HZ):
		if not game.plant.challenges.is_empty():
			game.plant.adjust_balance(0, 50.0 - game.plant.challenges[0].dial)
		game.plant.tick()
	tutorial._process(0)
	assert(tutorial.step == 4 and not game.plant.grid_fault())
	game.plant.ticks = game.plant.INTERVAL
	game.refresh()
	tutorial._process(0)
	assert(tutorial.step == 1 and tutorial.freeze_simulation)
	for index in [1,3,2]:
		var controls = game.plant_controls
		var key = controls.KEYS[index]
		var target: int = controls.operating_targets[key]
		while int(game.plant.get(key)) != target:
			var button = controls.plus[index] if game.plant.get(key) < target else controls.minus[index]
			button.pressed.emit()
		tutorial._process(0)
	assert(tutorial.step == 4)
	game.plant.ticks = game.plant.DURATION - 1
	game._physics_process(1.0 / game.plant.HZ)
	assert(tutorial.guided_finished and 7 in tutorial.completed)
	game.return_home()
	assert(game.plant_controls.plus[1].focus_mode == Control.FOCUS_ALL)
	DirAccess.remove_absolute("user://tutorial-progress.cfg")
	game.queue_free()
	await process_frame
	print("Screen tour uses real role controls and persists completion")
	quit()
