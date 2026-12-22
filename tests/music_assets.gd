extends SceneTree

const Soundtrack = preload("res://soundtrack.gd")

func _initialize():
	call_deferred("verify")

func verify():
	var player = Soundtrack.new()
	root.add_child(player)
	player.set_context(false, false)
	var durations = [128.0 * 60 / 104, 160.0 * 60 / 112, 128.0 * 60 / 88]
	for index in range(3):
		assert(player.track == index and player.stream == player.NORMAL[index])
		assert(absf(player.stream.get_length() - durations[index]) < 0.1)
		player.next_track()
	assert(player.track == 0)
	player.normal_position = 12.0
	player.set_context(false, true)
	assert(player.stream == player.EMERGENCY and player.normal_position == 12.0)
	player.set_context(false, false)
	assert(player.stream == player.NORMAL[0] and player.normal_position == 12.0)
	player.skip_normal_track()
	assert(player.track == 1 and player.normal_position == 0.0)
	player.set_enabled(false)
	assert(not player.enabled)
	player.set_enabled(true)
	assert(player.enabled and player.stream == player.NORMAL[1])
	player.queue_free()
	await process_frame
	print("Music imports, playlist rotation, interruption, skip and preference passed")
	quit()
