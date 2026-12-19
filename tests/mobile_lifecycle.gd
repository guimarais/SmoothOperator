extends SceneTree

const CHECKPOINT = "user://mobile-lifecycle-test.save"

class TestConsole extends "res://main.gd":
	func save_campaign():
		if not selecting and not plant.training:
			assert(plant.save_campaign(CHECKPOINT))

func _initialize():
	call_deferred("verify")

func verify():
	var game = TestConsole.new()
	root.add_child(game)
	game.start_game("free-play", "starter", "Mobile test", false)
	game.toggle()
	game.soundtrack.play()
	game.plant.ticks = 120
	game.plant.challenges = [{"kind": 0, "age": 60, "step": 0}]
	game.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
	assert(game.plant.phase == game.Plant.Phase.PAUSED)
	assert(game.soundtrack.stream_paused)
	var elapsed = game.plant.ticks
	var challenge_age = game.plant.challenges[0].age
	game._physics_process(1.0)
	assert(game.plant.ticks == elapsed)
	assert(game.plant.challenges[0].age == challenge_age)
	game.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
	assert(game.plant.phase == game.Plant.Phase.PAUSED)
	assert(not game.soundtrack.stream_paused)
	var restored = game.Plant.new()
	assert(restored.load_campaign(CHECKPOINT))
	assert(restored.phase == game.Plant.Phase.PAUSED)
	assert(restored.ticks == elapsed)
	assert(restored.challenges[0].age == challenge_age)
	game.plant = restored
	game.station.plant = restored
	game.refresh()
	game.play.pressed.emit()
	assert(game.plant.phase == game.Plant.Phase.RUNNING)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(game.plant.phase == game.Plant.Phase.PAUSED)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(game.selecting)
	restored = null
	game.soundtrack.stop()
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(CHECKPOINT)
	print("Mobile pause, save, restore, touch resume and Android back checks passed")
	quit()
