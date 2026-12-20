extends SceneTree
const Plant = preload("res://plant.gd")

func _initialize():
	call_deferred("verify")

func verify():
	var p = Plant.new()
	p.phase = Plant.Phase.HANDOVER
	p.cash = 100000
	for i in range(4):
		p.order_fuel()
	assert(p.fresh_bundles == 3 and p.cash == 100000-1050)
	p.buy_infrastructure(0,true)
	p.buy_infrastructure(0,true)
	assert(p.fuel_bundle_price() == 175)
	p.crew.hire("Maintenance")
	p.crew.hire("Electrician")
	p.crew.roster.Maintenance.rank = 2
	p.crew.roster.Electrician.rank = 1
	p.reload_required = true
	p.open_outage()
	assert(p.fuel_bundle_price() == 350)
	p.refuel()
	assert(p.fresh_bundles == 2 and p.spent_bundles == 1)
	assert(p.installation_price(0,2) == 405)
	p.buy_infrastructure(3,true)
	assert(p.fuel_bundle_price() == 175)
	p.buy_infrastructure(4,false)
	p.toggle()
	p.toggle()
	p.sales = 1000
	p.ticks = Plant.DURATION
	p.settle(Plant.Phase.HANDOVER)
	assert(p.storage_expense == 5 and is_equal_approx(p.upkeep(),209.0))
	p.buy_infrastructure(1,true)
	p.toggle()
	p.toggle()
	p.sales = 1000
	p.ticks = Plant.DURATION
	p.settle(Plant.Phase.HANDOVER)
	assert(p.storage_expense == 0 and p.upkeep() == 220)
	assert(p.save_campaign("user://round1-test.save"))
	var restored = Plant.new()
	assert(restored.load_campaign("user://round1-test.save"))
	assert(restored.fresh_bundles == 2 and restored.spent_bundles == 1)
	assert(restored.fleet_infrastructure == p.fleet_infrastructure and restored.station_infrastructure == p.station_infrastructure)
	DirAccess.remove_absolute("user://round1-test.save")
	var game = load("res://main.tscn").instantiate()
	root.add_child(game)
	game.start_training()
	assert(game.tutorial.level == -1)
	for level in [0,1,2,3,5,6]:
		game.tutorial.start_level(level)
		assert(game.tutorial.level == level and game.tutorial.visible)
		for i in range(5):
			if game.tutorial.level == -1:
				break
			game.tutorial.buttons.back().pressed.emit()
		assert(level in game.tutorial.completed)
	game.tutorial.start_level(4)
	game.tutorial.buttons.back().pressed.emit()
	assert(game.tutorial.balancing)
	for i in range(3*Plant.HZ):
		game.plant.adjust_balance(0,50.0-game.plant.challenges[0].dial)
		game.plant.tick()
	game.tutorial._process(0.0)
	assert(not game.tutorial.balancing and game.tutorial.step == 2)
	game.tutorial.buttons.back().pressed.emit()
	assert(4 in game.tutorial.completed)
	game.tutorial.start_level(7)
	assert(not game.tutorial.visible)
	game.plant.phase = Plant.Phase.HANDOVER
	game.tutorial.show_practice_results()
	assert(game.tutorial.visible and game.tutorial.level == 7 and 7 in game.tutorial.completed)
	assert(game.plant.at_report())
	game.return_home()
	assert(game.tutorial == null and game.selecting)
	game.queue_free()
	await process_frame
	print("Round 1 infrastructure, fuel, reload discounts and tutorial entry checks passed")
	quit()
