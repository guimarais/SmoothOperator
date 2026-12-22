extends SceneTree

const Plant = preload("res://plant.gd")
const Controls = preload("res://plant_controls.gd")

func _initialize():
	var p = Plant.new()
	var cards = Controls.new()
	root.add_child(cards)
	await process_frame
	cards.changed.connect(func(_persist): cards.refresh(p))
	p.toggle()
	p.spawn_challenge(0)
	p.challenges[0].age = Plant.HZ
	cards.refresh(p)
	assert(cards.alerts[0].visible)
	cards.alerts[0].pressed.emit()
	cards.challenge_choices[1].pressed.emit()
	assert(p.challenge_results.back().outcome == "Perfect")
	assert(p.challenge_effects.back().factor > 0)
	p.spawn_challenge(0)
	p.challenges[0].age = Plant.HZ + 20
	p.challenge_action(0, 1)
	assert(p.challenge_results.back().outcome == "Successful")
	p.spawn_challenge(0)
	p.challenge_action(0, 1)
	assert(p.challenge_results.back().outcome == "Failed")
	p.spawn_challenge(1)
	cards.refresh(p)
	cards.alerts[1].pressed.emit()
	for choice in [0, 2, 1]:
		cards.challenge_choices[choice].pressed.emit()
	assert(p.challenge_results.back().outcome == "Perfect")
	p.spawn_challenge(2)
	cards.refresh(p)
	cards.alerts[2].pressed.emit()
	cards.challenge_choices[0].pressed.emit()
	assert(p.challenge_results.back().outcome == "Failed")
	assert(p.challenge_effects.back().factor < 0)
	p.spawn_challenge(0)
	p.spawn_challenge(1)
	var age = p.challenges[0].age
	p.toggle()
	p.tick()
	assert(p.challenges.size() == 2 and p.challenges[0].age == age)
	var path = "user://challenge-test.save"
	assert(p.save_campaign(path))
	var restored = Plant.new()
	assert(restored.load_campaign(path))
	assert(restored.challenges == p.challenges and restored.challenge_effects == p.challenge_effects)
	DirAccess.remove_absolute(path)
	var schedule = Plant.new()
	schedule.shift = 7
	schedule.toggle()
	assert(schedule.event_schedule.size() == 3)
	assert(schedule.event_schedule[0].kind != schedule.event_schedule[1].kind)
	for event in schedule.event_schedule:
		assert(event.kind in [2,3,4,5,6,7,8,9])
	var resync = Plant.new()
	resync.toggle()
	resync.event_schedule.clear()
	resync.spawn_challenge(4)
	resync.adjust_balance(0,20)
	for i in 3 * Plant.HZ:
		resync.adjust_balance(0,50.0-resync.challenges[0].dial)
		resync.tick()
	assert(resync.challenges.is_empty())
	resync.spawn_challenge(3)
	resync.challenge_action(0,0)
	assert(resync.fault and resync.challenges.size() == 1)
	resync.challenge_action(0,1)
	assert(resync.repair_ticks == 3 * Plant.HZ and resync.challenges.is_empty())
	for i in range(3 * Plant.HZ):
		resync.tick()
	assert(not resync.fault)
	resync.station_infrastructure[3] = true
	resync.spawn_challenge(3)
	resync.challenge_action(0,1)
	assert(resync.repair_ticks == roundi(3 * Plant.HZ * 0.75))
	# A stale grid control must not operate a different event after a removal.
	p.phase = Plant.Phase.RUNNING
	p.challenges.clear()
	p.spawn_challenge(4)
	cards.refresh(p)
	cards.alerts[4].pressed.emit()
	p.resolve_challenge(0,"Successful")
	p.spawn_challenge(3)
	cards.balance_slider.value_changed.emit(50.0)
	cards.challenge_choices[1].pressed.emit()
	assert(p.challenges.size() == 1 and p.challenges[0].kind == 3 and p.repair_ticks == 0)
	var successes = [0, 0, 0]
	for rank in range(3):
		for shift in range(1, 21):
			var crewed = Plant.new()
			crewed.shift = shift
			crewed.crew_rng.seed = shift
			crewed.crew.hire("Operator")
			crewed.crew.roster.Operator.rank = rank
			crewed.crew.set_auto("Operator", true)
			crewed.toggle()
			crewed.spawn_challenge(0)
			for i in 16 * Plant.HZ:
				crewed.tick()
			assert(crewed.challenge_results.size() == 1)
			if crewed.challenge_results[0].outcome == "Successful":
				successes[rank] += 1
	assert(successes[0] < successes[1] and successes[1] < successes[2])
	print("Challenge actions, outcomes, pause, persistence and delegation passed ", successes)
	quit()
