extends SceneTree
const Plant = preload("res://plant.gd")
const Controls = preload("res://plant_controls.gd")
func _initialize():
	call_deferred("verify")
func verify():
	var p = Plant.new()
	assert(p.profile().size() == 12 and Plant.INTERVAL == 15 * Plant.HZ)
	assert(p.profile().back() == 0)
	p.ticks = 11 * Plant.INTERVAL
	p.rods = 0
	p.flow = 0
	p.load = 0
	p.power = 0
	p.output = 0
	p.gross = 0
	p.heat = 20
	p.phase = Plant.Phase.RUNNING
	var balance = p.cash
	for i in Plant.HZ:
		p.tick()
	assert(is_equal_approx(p.cash - balance, 6.0))
	assert(is_equal_approx(p.coverage(), 100.0))
	var snapshot = p.make_snapshot()
	var restored = Plant.new()
	assert(restored.load_snapshot(snapshot))
	assert(is_equal_approx(restored.tracking_score, p.tracking_score))
	var old_save = snapshot.duplicate(true)
	old_save.erase("tracking_time")
	old_save.erase("tracking_score")
	var migrated = Plant.new()
	assert(migrated.load_snapshot(old_save))
	assert(migrated.tracking_time > 0)
	var over = Plant.new()
	over.ticks = 11 * Plant.INTERVAL
	over.phase = Plant.Phase.RUNNING
	over.output = 50
	over.gross = 50
	over.tick()
	assert(over.coverage() < 100)
	var cards = Controls.new()
	root.add_child(cards)
	cards.refresh(over)
	assert(cards.manager_status.disabled)
	over.spawn_challenge(5)
	cards.refresh(over)
	assert(not cards.manager_status.disabled)
	cards.manager_status.pressed.emit()
	assert(cards.selected_challenge_kind == 5)
	var sim = Plant.new()
	sim.phase = Plant.Phase.RUNNING
	sim.event_schedule.clear()
	var extremes = {"rods": [100, 0], "flow": [100, 0], "load": [100, 0]}
	for i in Plant.DURATION:
		var goal = sim.operating_targets()
		for key in extremes:
			sim.set(key, goal[key])
			extremes[key][0] = mini(extremes[key][0], goal[key])
			extremes[key][1] = maxi(extremes[key][1], goal[key])
		sim.tick()
		if sim.phase != Plant.Phase.RUNNING:
			break
	print("Simulation: phase ", sim.phase, " tracking ", sim.coverage(), " targets ", extremes)
	assert(sim.phase == Plant.Phase.HANDOVER)
	for key in extremes:
		assert(extremes[key][1] - extremes[key][0] >= 20)
	cards.queue_free()
	print("Shift periods, zero demand, tracking pay, resume, Manager action and three controls passed")
	quit()
