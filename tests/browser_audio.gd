extends SceneTree

func _initialize():
	call_deferred("verify")

func verify():
	var menu = load("res://main_menu.gd").new()
	root.add_child(menu)
	menu.music = true
	menu.web_audio_pending = true
	menu.show_home()
	assert(is_instance_valid(menu.audio_prompt))
	var event = InputEventKey.new()
	event.pressed = true
	event.keycode = KEY_TAB
	menu._input(event)
	assert(not menu.web_audio_pending)
	assert(menu.audio_prompt == null)
	await process_frame
	menu.show_mode("campaign")
	assert(menu.page == "mode")
	menu.show_home()
	assert(menu.audio_prompt == null)
	assert(menu.music)
	menu.web_audio_pending = true
	menu.music = false
	menu.show_home()
	assert(menu.audio_prompt == null)
	menu.queue_free()
	print("Browser audio prompt checks passed")
	quit()
