extends SceneTree

const Plant = preload("res://plant.gd")
const CoreView = preload("res://core_view.gd")

func _initialize():
	call_deferred("verify")

func verify():
	var p = Plant.new()
	assert(p.core_bundles.size() == 9 and p.filled_bundles() == 9)
	p.core_bundles[0] = -1.0
	p.core_bundles[1] = -1.0
	p.refresh_core_fuel()
	assert(is_equal_approx(p.core_fraction(), 7.0/9.0))
	var before = p.core_bundles[2]
	var expected = 0.001 / p.Campaign.CYCLE_BUDGET / (7.0/9.0) / (1.0+p.burnup_bonus())
	p.advance_core(0.001)
	assert(is_equal_approx(p.core_bundles[2]-before, expected))
	assert(p.burnup_bonus() >= 0 and p.burnup_bonus() <= 0.05 * 7.0/9.0)
	p.core_bundles[2] = 0.99999
	var spent = p.spent_bundles
	p.advance_core(0.1)
	assert(p.core_bundles[2] == -1.0 and p.spent_bundles == spent+1)
	for dimension in [4, 5]:
		var large = Plant.new()
		assert(large.setup_new("free-play", "medium" if dimension == 4 else "large", ""))
		assert(large.core_bundles.size() == dimension * dimension)
		large.core_bundles[0] = -1.0
		large.refresh_core_fuel()
		assert(is_equal_approx(large.core_fraction(), float(dimension*dimension-1)/(dimension*dimension)))
		assert(large.burnup_bonus() >= 0.0 and large.burnup_bonus() <= 0.05)

	p.phase = Plant.Phase.HANDOVER
	p.cash = 10000
	for role in ["Manager", "Electrician", "Maintenance"]:
		p.crew.hire(role)
		p.crew.roster[role].rank = 2
	assert(is_equal_approx(p.outage_discount(), 0.15))
	p.crew.roster.Maintenance.rank = 1
	p.crew.roster.Maintenance.training = 1
	assert(is_equal_approx(p.outage_discount(), 0.10))
	var old_shift = p.shift
	p.open_outage()
	assert(p.outage and p.shift == old_shift+1)
	assert(p.crew.roster.Maintenance.training == 0)
	p.order_fuel()
	assert(p.fresh_bundles == 1)
	assert(p.install_bundle(0) and p.core_bundles[0] == 0.0)
	p.swap_bundles(0, 3)
	assert(p.core_bundles[3] == 0.0)
	p.upgrade_fresh_storage()
	assert(p.fuel_capacity() == 10)
	var snapshot = p.make_snapshot()
	var restored = Plant.new()
	assert(restored.load_snapshot(snapshot))
	assert(restored.core_bundles == p.core_bundles and restored.fresh_storage_upgraded)
	var legacy = snapshot.duplicate(true)
	legacy.erase("core_bundles")
	legacy.erase("core_size")
	legacy.fuel = p.Campaign.CYCLE_BUDGET * 0.5
	assert(restored.load_snapshot(legacy))
	assert(is_equal_approx(restored.fuel, legacy.fuel) and restored.core_bundles.size() == 9)

	var empty = Plant.new()
	empty.phase = Plant.Phase.EMPTY
	empty.core_bundles.fill(-1.0)
	empty.refresh_core_fuel()
	empty.cash = 0
	empty.open_outage()
	assert(empty.outage and empty.emergency_loans.size() == 1)
	empty.order_fuel()
	assert(empty.fresh_bundles == 1 and empty.emergency_loans.size() == 2)
	assert(empty.install_bundle(0))
	empty.toggle()
	empty.toggle()
	empty.sales = 10000
	empty.cash += empty.sales
	empty.settle(Plant.Phase.HANDOVER)
	assert(empty.emergency_loans.is_empty() and not empty.career_over)
	var insolvent = Plant.new()
	insolvent.emergency_loans = [1000.0]
	insolvent.cash = 0
	insolvent.phase = Plant.Phase.RUNNING
	insolvent.settle(Plant.Phase.HANDOVER)
	assert(insolvent.career_over)

	var view = CoreView.new()
	root.add_child(view)
	view.plant = p
	view.update_view()
	assert(view.cells.size() == 9)
	view.choose(0)
	assert(view.selected == 0)
	var first = p.core_bundles[0]
	var second = p.core_bundles[1]
	view.choose(1)
	assert(p.core_bundles[0] == second and p.core_bundles[1] == first)
	view.queue_free()
	await process_frame
	print("Refuelling core, outage finance and migration checks passed")
	quit()
