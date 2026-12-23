extends SceneTree

const Plant = preload("res://plant.gd")
const Controls = preload("res://plant_controls.gd")

func _initialize():
	var p = Plant.new()
	var legacy = p.make_snapshot()
	legacy.export_setting = 0
	assert(p.load_snapshot(legacy))
	p.toggle()
	p.event_schedule.clear()
	p.tick()
	assert(p.output > 0 and not p.make_snapshot().has("export_setting"))

	p.spawn_challenge(5)
	for choice in [2,0,1]:
		p.challenge_action(0,choice)
	assert(p.coordination_ticks == 20 * Plant.HZ)
	p.coordination_ticks = 100
	p.spawn_challenge(6)
	var current = p.profile()[p.period()]
	var next = p.profile()[mini(p.period()+1,p.profile().size()-1)]
	p.challenge_action(0,0 if next < current else (2 if next > current else 1))
	assert(p.coordination_ticks == 20 * Plant.HZ)

	p.spawn_challenge(7)
	var answer = p.challenges[0].answer
	p.challenge_action(0,(answer+1)%3)
	assert(p.challenges.size() == 1 and p.challenges[0].kind == 7)
	p.challenge_action(0,answer)
	assert(p.challenges.is_empty())
	p.spawn_challenge(8)
	assert(p.actual_flow() == roundi(p.flow * 0.8 * p.cooling_factor()))
	p.challenge_action(0,1)
	assert(p.challenges[0].step == 0)
	for choice in [0,2,1]:
		p.challenge_action(0,choice)
	assert(p.challenges.is_empty() and p.actual_flow() == roundi(p.flow * p.cooling_factor()))
	p.spawn_challenge(9)
	p.challenge_action(0,p.challenges[0].answer)
	assert(p.inspection_saved)
	var snapshot = p.make_snapshot()
	var restored = Plant.new()
	assert(restored.load_snapshot(snapshot))
	assert(restored.inspection_saved and restored.coordination_ticks == p.coordination_ticks)

	var normal = Plant.new()
	var interrupted = Plant.new()
	normal.toggle()
	interrupted.toggle()
	normal.event_schedule.clear()
	interrupted.event_schedule.clear()
	interrupted.spawn_challenge(7)
	normal.tick()
	interrupted.tick()
	assert(is_equal_approx(interrupted.output, normal.output * 0.8))
	var upkeep_without = normal.upkeep_before_reload_discount()
	normal.inspection_saved = true
	assert(is_equal_approx(normal.upkeep_before_reload_discount(), upkeep_without * 0.98))
	var cards = Controls.new()
	root.add_child(cards)
	await process_frame
	p.spawn_challenge(7)
	cards.refresh(p)
	assert(cards.alerts.size() == 10 and cards.alerts[7].visible)
	for alert in cards.alerts:
		assert(alert.position.y >= 164 and alert.position.y + alert.size.y < cards.bounds(1).position.y)
	cards.alerts[7].pressed.emit()
	assert(cards.valid_challenge_selection())
	p.challenges.clear()
	p.settle(Plant.Phase.HANDOVER)
	assert(p.review_state == "pending")
	var cash = p.cash
	p.complete_review(true)
	p.complete_review(true)
	assert(p.cash == cash + 10 and p.review_reward == 10)
	var saved_review = p.make_snapshot()
	assert(restored.load_snapshot(saved_review))
	restored.complete_review(true)
	assert(restored.cash == p.cash)
	for kind in [2,3,4,5,6,7,8,9]:
		var staff = Plant.new()
		var role = Plant.CHALLENGE_ROLES[kind]
		staff.crew.hire(role)
		staff.crew.roster[role].rank = 2
		staff.crew.set_auto(role, true)
		staff.toggle()
		staff.event_schedule.clear()
		staff.spawn_challenge(kind)
		for i in 30 * Plant.HZ:
			staff.update_challenges()
			staff.ticks += 1
			if staff.challenges.is_empty():
				break
		assert(staff.challenges.is_empty())
	var auto = Plant.new()
	auto.crew.hire("Manager")
	auto.crew.set_auto("Manager", true)
	auto.toggle()
	auto.event_schedule.clear()
	auto.spawn_challenge(5)
	var age = auto.challenges[0].age
	auto.toggle()
	for i in 10:
		auto.tick()
	assert(auto.challenges[0].age == age)
	auto.toggle()
	auto.tick()
	assert(auto.challenges[0].response_due >= auto.challenges[0].age)
	var pending = auto.make_snapshot()
	var resumed = Plant.new()
	assert(resumed.load_snapshot(pending))
	assert(resumed.challenges == auto.challenges)
	auto.challenges.clear()
	auto.settle(Plant.Phase.HANDOVER)
	assert(auto.review_countdown > 0)
	var before = auto.review_countdown
	assert(not auto.advance_review(0.1) and auto.review_countdown < before)
	var review_snapshot = auto.make_snapshot()
	assert(resumed.load_snapshot(review_snapshot) and is_equal_approx(resumed.review_countdown, auto.review_countdown))
	auto.advance_review(100.0)
	assert(auto.review_state in ["complete", "failed"])
	var review_cash = auto.cash
	auto.advance_review(100.0)
	assert(auto.cash == review_cash)
	print("Support role faults, rewards, UI, legacy saves and one-time review passed")
	quit()
