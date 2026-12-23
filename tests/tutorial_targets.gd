extends SceneTree
const Plant = preload("res://plant.gd")
const Controls = preload("res://plant_controls.gd")

func _initialize():
	call_deferred("verify")

func verify():
	var p = Plant.new()
	var first = p.perfect_operating_settings()
	assert(first.rods % 5 == 0 and first.flow % 5 == 0 and first.load % 5 == 0)
	assert(first.output <= p.target() + 0.0001 and first.output > 0)
	p.rods = first.rods
	p.flow = first.flow
	p.load = first.load
	p.phase = Plant.Phase.RUNNING
	for i in range(45 * Plant.HZ):
		p.tick()
		p.ticks = 0
	assert(absf(p.output - first.output) < 0.1)
	assert(p.phase == Plant.Phase.RUNNING and p.heat < 95 and p.pressure < 95)
	var conditions = p.operating_target_conditions()
	p.rods = 100
	p.heat = 90
	assert(p.operating_target_conditions() != conditions)
	p.spawn_challenge(3)
	assert(p.operating_target_conditions() != conditions)
	var fault = p.perfect_operating_settings()
	assert(fault.output <= p.target() + 0.0001)
	p.fault = false
	p.challenges.clear()
	p.equipment_models[2] = 2
	assert(p.operating_target_conditions() != conditions)
	var limited = Plant.new()
	limited.spawn_challenge(4)
	limited.challenge_effects.append({"remaining": 60 * Plant.HZ, "factor": 0.03})
	var limited_target = limited.perfect_operating_settings()
	limited.rods = limited_target.rods
	limited.flow = limited_target.flow
	limited.load = limited_target.load
	limited.phase = Plant.Phase.RUNNING
	for i in range(45 * Plant.HZ):
		limited.tick()
		limited.ticks = 0
	assert(absf(limited.output - limited_target.output) < 0.1)
	var controls = Controls.new()
	root.add_child(controls)
	controls.refresh(p)
	p.rods = 53
	controls.change_value(1, 5)
	assert(p.rods == 55)
	p.rods = 53
	controls.change_value(1, -5)
	assert(p.rods == 50)
	controls.queue_free()
	print("Operating targets use safe five-percent settings and track plant conditions")
	quit()
