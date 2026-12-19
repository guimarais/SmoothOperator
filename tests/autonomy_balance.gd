extends SceneTree
const Plant = preload("res://plant.gd")

func crew_with(ranks: Array):
	var p = Plant.new()
	for i in Plant.Crew.ROLES.size():
		var role = Plant.Crew.ROLES[i]
		p.crew.hire(role)
		p.crew.roster[role].rank = ranks[i]
		p.crew.set_auto(role,true)
	return p

func _initialize():
	for ranks in [[0,0,0,0,0,0],[1,1,1,1,1,1],[2,2,2,2,2,2],[0,0,0,2,2,2]]:
		var p = crew_with(ranks)
		var rng = RandomNumberGenerator.new()
		rng.seed = 1782
		var samples = []
		var total := 0.0
		for i in range(10000):
			var x = p.crew.sample_delivery(rng)
			assert(x >= 0.0 and x <= 1.0)
			total += x
			samples.append(x)
		var mean = total / samples.size()
		var variance := 0.0
		for x in samples:
			variance += pow(x-mean,2)
		var sd = sqrt(variance / samples.size())
		assert(absf(mean-p.crew.mean_delivery()) < 0.008)
		assert(sd > 0.04 and sd < 0.055)
		print(ranks," sampled mean ",mean," sd ",sd)
	var p = crew_with([0,0,0,2,2,2])
	assert(is_equal_approx(p.crew.mean_delivery(),0.7))
	p.fuel = 1
	p.toggle()
	assert(p.phase == Plant.Phase.READY and not p.fully_automated())
	var sampled = p.crew_delivery
	p.fuel = 70
	p.toggle()
	assert(p.phase == Plant.Phase.RUNNING and p.crew_delivery == sampled)
	p.set_role_auto("Manager",false)
	assert(not p.fully_automated())
	p.set_role_auto("Manager",true)
	p.toggle()
	p.toggle()
	assert(p.crew_delivery == sampled)
	assert(p.save_campaign("user://autonomy-test.save"))
	var restored = Plant.new()
	assert(restored.load_campaign("user://autonomy-test.save"))
	assert(restored.crew_delivery == sampled)
	DirAccess.remove_absolute("user://autonomy-test.save")
	print("Autonomy balance checks passed")
	quit()
