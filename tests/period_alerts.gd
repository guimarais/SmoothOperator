extends SceneTree
const Plant = preload("res://plant.gd")
const Soundtrack = preload("res://soundtrack.gd")
func _initialize():
	call_deferred("verify")
func verify():
	var p = Plant.new()
	p.phase = Plant.Phase.RUNNING
	var initial = p.operating_targets().duplicate(true)
	var cooling = p.cooling_factor()
	var steam = p.steam_factor()
	p.ticks = 10 * Plant.HZ
	p.heat = 81
	p.fault = true
	assert(p.alert_level() == 2)
	assert(p.cooling_factor() == cooling and p.steam_factor() == steam)
	assert(p.operating_targets() == initial)
	p.ticks = Plant.INTERVAL - 1
	assert(p.operating_targets() == initial)
	var snapshot = p.make_snapshot()
	var restored = Plant.new()
	assert(restored.load_snapshot(snapshot))
	assert(restored.operating_targets() == initial)
	var old_snapshot = snapshot.duplicate(true)
	old_snapshot.erase("target_cache_period")
	old_snapshot.erase("target_cache")
	old_snapshot.rods = 0
	old_snapshot.heat = 30
	assert(restored.load_snapshot(old_snapshot))
	assert(restored.target_cache.is_empty())
	assert(restored.operating_targets().size() > 0)
	restored.ticks = Plant.INTERVAL
	assert(restored.operating_targets().size() > 0)
	assert(restored.target_cache_period == 1)
	assert(restored.cooling_factor() != cooling or restored.steam_factor() != steam)
	restored.fault = false
	restored.heat = Plant.WARNING_LEVEL
	assert(restored.alert_level() == 1)
	restored.spawn_challenge(7)
	assert(restored.alert_level() == 2)
	restored.challenges.clear()
	assert(restored.alert_level() == 1)
	restored.heat = 20
	restored.pressure = 20
	assert(restored.alert_level() == 0)
	var worker = Plant.new()
	worker.crew.hire("Operator")
	worker.crew.roster.Operator.rank = 2
	worker.crew.set_auto("Operator", true)
	worker.phase = Plant.Phase.RUNNING
	worker.rods = 0
	var worker_target = worker.operating_targets().duplicate(true)
	worker.update_crew()
	worker.ticks = worker.crew_orders.Operator.due
	worker.update_crew()
	assert(worker.rods > 0 and worker.operating_targets() == worker_target)
	var music = Soundtrack.new()
	root.add_child(music)
	if music.caution_stream == null:
		music.set_context(false, false, true)
		assert(music.severity == 0 and music.stream == music.NORMAL[0])
		music.caution_stream = AudioStreamWAV.new()
	music.set_context(false, false)
	music.normal_position = 12.0
	music.set_context(false, false, true)
	assert(music.severity == 1 and music.stream == music.caution_stream)
	music.set_context(false, true, true)
	assert(music.severity == 2 and music.stream == music.EMERGENCY)
	music.set_context(false, false, true)
	assert(music.severity == 1 and music.stream == music.caution_stream)
	music.set_context(false, false)
	assert(music.severity == 0 and music.stream == music.NORMAL[0] and music.normal_position == 12.0)
	music.queue_free()
	print("Stable targets, saved targets and simulated alert audio priority passed")
	quit()
