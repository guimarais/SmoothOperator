extends SceneTree
const Plant = preload("res://plant.gd")

func _initialize():
	for rank in range(3):
		var p = Plant.new()
		p.crew.hire("Manager")
		p.crew.roster.Manager.rank = rank
		p.toggle()
		assert(is_equal_approx(p.planned_manager_rate, [0.01, 0.02, 0.05][rank]))
		p.set_role_auto("Manager", true)
		assert(not p.crew.autonomous("Manager"))
		p.sales = 1000
		p.ticks = Plant.DURATION
		p.burned = 10
		p.settle(Plant.Phase.HANDOVER)
		var base = 1000.0 - Plant.Campaign.UPKEEP - 50 - Plant.Crew.WAGES[rank]
		assert(is_equal_approx(p.manager_reward, base * [0.01, 0.02, 0.05][rank]))
		var cash = p.cash
		p.settle(Plant.Phase.HANDOVER)
		assert(p.cash == cash)
	var p = Plant.new()
	p.crew.hire("Manager")
	p.crew.hire("Operator")
	p.set_role_auto("Manager", true)
	p.set_role_auto("Operator", true)
	p.toggle()
	assert(p.crew.manager_speed_bonus() > 0)
	p.set_role_auto("Manager", false)
	assert(p.crew.manager_speed_bonus() == 0)
	p.set_role_auto("Manager", true)
	assert(not p.crew.autonomous("Manager"))
	p.toggle()
	assert(p.save_campaign("user://planning-test.save"))
	var restored = Plant.new()
	assert(restored.load_campaign("user://planning-test.save"))
	assert(restored.planned_manager_rate == 0 and not restored.crew.autonomous("Manager"))
	restored.set_role_auto("Manager", true)
	assert(not restored.crew.autonomous("Manager"))
	restored.toggle()
	restored.sales = 1000
	restored.settle(Plant.Phase.HANDOVER)
	assert(restored.manager_reward == 0)
	restored.toggle()
	assert(restored.phase == Plant.Phase.READY)
	restored.set_role_auto("Manager", true)
	assert(restored.crew.autonomous("Manager"))
	var loss = Plant.new()
	loss.crew.hire("Manager")
	loss.toggle()
	loss.settle(Plant.Phase.TRIPPED)
	assert(loss.manager_reward == 0)
	var legacy_path = "user://planning-legacy-test.save"
	var legacy_file = FileAccess.open(legacy_path, FileAccess.WRITE)
	legacy_file.store_var({"crew": {}, "phase": Plant.Phase.RUNNING, "ticks": 120})
	legacy_file.close()
	var legacy = Plant.new()
	assert(legacy.load_campaign(legacy_path))
	assert(legacy.phase == Plant.Phase.PAUSED and legacy.ticks == 120 and legacy.planned_manager_rate == 0)
	DirAccess.remove_absolute(legacy_path)
	DirAccess.remove_absolute("user://planning-test.save")
	print("Shift planning, takeover, Manager rewards and persistence passed")
	quit()
