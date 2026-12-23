extends SceneTree
const Plant = preload("res://plant.gd")

func crew_with(rank: int, manager: bool, seed: int):
	var p = Plant.new()
	p.crew_rng.seed = seed
	for role in Plant.Crew.ROLES:
		if role == "Manager" and not manager:
			continue
		p.crew.hire(role)
		p.crew.roster[role].rank = rank
		p.set_role_auto(role, true)
	return p

func run_shift(rank: int, manager: bool, seed: int):
	var p = crew_with(rank, manager, seed)
	p.toggle()
	for i in Plant.DURATION:
		p.tick()
		if p.phase != Plant.Phase.RUNNING:
			break
	assert(p.phase == Plant.Phase.HANDOVER)
	return p.coverage()

func _initialize():
	for rank in range(3):
		var p = crew_with(rank, false, 42)
		p.toggle()
		p.rods = 0
		var original = [p.rods,p.load,p.flow]
		p.tick()
		assert([p.rods,p.load,p.flow] == original)
		var order = p.crew_orders.Operator
		assert(order.due >= Plant.Crew.RESPONSE_MIN[rank]*Plant.HZ)
		assert(order.due <= Plant.Crew.RESPONSE_MAX[rank]*Plant.HZ)
		var first_due = order.due
		while p.ticks <= first_due:
			p.tick()
		assert(p.rods != original[0])
		assert(p.rods < p.target() + 5 and p.crew_orders.Operator.due > p.ticks)
		var base = crew_with(rank, false, 123)
		var managed = crew_with(rank, true, 123)
		var unassisted_seconds = base.crew.response_seconds("Operator",base.crew_rng)
		var assisted_seconds = managed.crew.response_seconds("Operator",managed.crew_rng)
		assert(is_equal_approx(assisted_seconds,unassisted_seconds*(1.0-Plant.Crew.BONUSES[rank])))
		managed.set_role_auto("Manager",false)
		assert(is_zero_approx(managed.crew.manager_speed_bonus()))
	var p = crew_with(0,true,42)
	p.fuel = 1
	p.toggle()
	assert(p.phase == Plant.Phase.RUNNING and not p.fully_automated())
	p.tick()
	assert(p.crew_orders.has("Operator"))
	p.toggle()
	var pending = p.crew_orders.duplicate(true)
	var elapsed = p.ticks
	for i in 200:
		p.tick()
	assert(p.ticks == elapsed and p.crew_orders == pending)
	assert(p.save_campaign("user://autonomy-test.save"))
	var restored = Plant.new()
	assert(restored.load_campaign("user://autonomy-test.save"))
	assert(restored.crew_orders == pending and restored.crew_rng.state == p.crew_rng.state)
	restored.set_role_auto("Operator",false)
	assert(not restored.crew_orders.has("Operator"))
	DirAccess.remove_absolute("user://autonomy-test.save")
	var prior_baseline := 0.0
	for rank in range(3):
		var baseline := 0.0
		var managed := 0.0
		for seed in range(1,21):
			baseline += run_shift(rank,false,seed)
			managed += run_shift(rank,true,seed)
		baseline /= 20
		managed /= 20
		print(Plant.Crew.LEVELS[rank], " without Manager %.2f%%, with Manager %.2f%%" % [baseline,managed])
		assert(managed >= baseline - 1.0)
		assert(baseline > prior_baseline and baseline < 96.0)
		prior_baseline = baseline
	print("Autonomous reaction delays, fuel supervision, pause, persistence and delivery balance passed")
	quit()
