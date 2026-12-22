extends SceneTree

func _initialize():
	call_deferred("verify")

func verify():
	var menu = load("res://main_menu.gd").new()
	root.add_child(menu)
	menu.web_audio_pending = false
	menu.show_home()
	var cards = menu.controls.slice(0, 4)
	assert(cards.map(func(card): return card.text) == ["Campaign", "Free Play", "Tutorial", "Educational mode"])
	for i in 4:
		assert(cards[i].position == Vector2(40 + i * 302, 38))
		assert(cards[i].size == Vector2(294, 220))
		assert(cards[i].focus_mode != Control.FOCUS_NONE)
	cards[0].pressed.emit()
	assert(menu.page == "mode" and menu.selected_mode == "campaign")
	menu.show_home()
	menu.controls[1].pressed.emit()
	assert(menu.page == "mode" and menu.selected_mode == "free-play")
	menu.show_home()
	var chosen = [false, false]
	menu.training_requested.connect(func(): chosen[0] = true)
	menu.education_requested.connect(func(): chosen[1] = true)
	menu.controls[2].pressed.emit()
	menu.controls[3].pressed.emit()
	assert(chosen == [true, true])
	menu.queue_free()
	print("Main screen routing and card checks passed")
	quit()
