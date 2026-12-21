extends SceneTree

const CHECKPOINT = "user://mobile-lifecycle-test.save"
const CareerSaves = preload("res://career_saves.gd")

class TestConsole extends "res://main.gd":
	func open_save_store(_game_mode: String):
		return CareerSaves.new(CHECKPOINT)

func _initialize():
	call_deferred("verify")

func verify():
	var game = TestConsole.new()
	root.add_child(game)
	game.start_game("free-play", "starter", "Mobile test", false)
	var saved = FileAccess.get_file_as_bytes(CHECKPOINT)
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
	assert(FileAccess.get_file_as_bytes(CHECKPOINT) == saved)
	assert(not game.save_campaign())
	game.play.pressed.emit()
	assert(game.plant.phase == game.Plant.Phase.RUNNING)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(game.plant.phase == game.Plant.Phase.PAUSED)
	game.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	assert(is_instance_valid(game.leave_dialog) and not game.selecting)
	game.leave_dialog.confirmed.emit()
	assert(game.selecting)
	assert(FileAccess.get_file_as_bytes(CHECKPOINT) == saved)
	game.soundtrack.stop()
	game.queue_free()
	await process_frame
	DirAccess.remove_absolute(CHECKPOINT)
	print("Mobile pause, no mid-shift writes, touch resume and Android back warning passed")
	quit()
