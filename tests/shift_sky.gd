extends SceneTree

func _initialize():
	call_deferred("verify")

func verify():
	var plant = load("res://plant.gd").new()
	var station = load("res://station.gd").new()
	station.plant = plant
	root.add_child(station)
	station.update_sky(true, true)
	assert(station.sky_weights() == [2, 2, 0.0])
	station.update_sky(false, false)
	assert(station.sky_weights() == [0, 0, 0.0])
	plant.phase = plant.Phase.RUNNING
	plant.ticks = 42 * plant.HZ + plant.HZ / 2
	station.update_sky(false, true)
	assert(station.sky_weights() == [0, 1, 0.5])
	plant.phase = plant.Phase.PAUSED
	station.update_sky(false, true)
	assert(station.sky_weights() == [0, 1, 0.5])
	plant.ticks = 100 * plant.HZ
	station.update_sky(false, false)
	assert(station.sky_weights() == [0, 1, 0.5])
	station.update_sky(false, true)
	assert(station.sky_weights() == [2, 2, 0.0])
	plant.ticks = 150 * plant.HZ
	var restored = load("res://plant.gd").new()
	assert(restored.load_snapshot(plant.make_snapshot()))
	station.plant = restored
	station.update_sky(true, true)
	station.update_sky(false, true)
	assert(station.sky_weights() == [3, 3, 0.0])
	restored.phase = restored.Phase.READY
	restored.ticks = 0
	station.update_sky(false, false)
	assert(station.sky_weights() == [0, 0, 0.0])
	station.queue_free()
	print("Shift sky cycle, pause, restore and motion checks passed")
	quit()
