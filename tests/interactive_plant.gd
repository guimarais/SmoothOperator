extends SceneTree

const Plant = preload("res://plant.gd")
const Controls = preload("res://plant_controls.gd")

func set_control(cards, index: int, key: String, target: int):
	while cards.plant.get(key) != target:
		var earlier = cards.plant.get(key)
		var button = cards.plus[index] if earlier < target else cards.minus[index]
		assert(not button.disabled)
		button.pressed.emit()
		assert(cards.plant.get(key) != earlier)

func _initialize():
	var cards = Controls.new()
	root.add_child(cards)
	await process_frame
	var p = Plant.new()
	cards.changed.connect(func(_persist): cards.refresh(p))
	cards.refresh(p)
	assert(cards.headers.size() == 6 and cards.modes.size() == 6 and cards.equipment_hotspots.size() == 6)
	assert(cards.plus[0].disabled)
	assert(cards.headers[4].visible and cards.headers[5].visible)
	assert(cards.grid_sync.text == "Grid Synced" and cards.grid_sync.disabled)
	assert(cards.bounds(1).end.x < cards.bounds(3).position.x and cards.bounds(3).end.x < cards.bounds(2).position.x)
	for role in [1, 3, 2]:
		assert(cards.bounds(role).position.y == 572 and cards.bounds(role).end.y <= 720)
		assert(cards.minus[role].position.y >= cards.bounds(role).position.y)
		assert(cards.plus[role].position.y >= cards.bounds(role).position.y)
		assert(cards.minus[role].size.y >= 60 and cards.plus[role].size.y >= 60)
		assert(cards.minus[role].get_theme_stylebox("disabled").border_width_left > 0)
		assert(is_equal_approx(cards.minus[role].position.x, cards.bounds(role).position.x + 6))
		assert(is_equal_approx(cards.plus[role].position.x + cards.plus[role].size.x, cards.bounds(role).end.x - 6))
		assert(is_equal_approx(cards.minus[role].size.x, cards.plus[role].size.x))
		assert(cards.plus[role].position.x - (cards.minus[role].position.x + cards.minus[role].size.x) <= 4)
	for role in [0, 4, 5]:
		assert(cards.bounds(role).position.y == 60 and cards.bounds(role).end.y <= 164)
	assert(is_equal_approx(cards.equipment_hotspots[1].position.y, 164 + (187 - 68) * 1.31))
	p.toggle()
	p.spawn_challenge(4)
	cards.refresh(p)
	assert(cards.grid_sync.text == "Sync Grid" and not cards.grid_sync.disabled)
	cards.grid_sync.pressed.emit()
	assert(cards.valid_challenge_selection() and cards.selected_challenge_kind == 4)
	p.challenges.clear()
	p.event_schedule = [{"tick": 68 * Plant.HZ, "kind": 3}]
	cards.refresh(p)
	assert(cards.headers[4].visible and cards.headers[5].visible)
	p.fault = true
	cards.refresh(p)
	assert(cards.pump.visible)
	p.fault = false
	for i in range(Plant.DURATION):
		if i % Plant.INTERVAL == 0:
			set_control(cards,1,"rods",mini(100,p.target()+5))
			set_control(cards,2,"load",p.target())
			set_control(cards,3,"flow",mini(100,p.target()+5))
		if p.fault and p.repair_ticks == 0:
			cards.refresh(p)
			cards.pump.pressed.emit()
			assert(cards.challenge_selected >= 0)
			cards.challenge_choices[1].pressed.emit()
			assert(p.repair_ticks > 0)
		p.tick()
		if i % 60 == 0:
			cards.refresh(p)
	assert(p.phase == Plant.Phase.HANDOVER)
	assert(p.coverage() >= 90)
	print("Direct-control shift coverage %.2f%%" % p.coverage())
	p.cash = 10000
	p.hire("Turbineer")
	p.hire("Manager")
	p.hire("Electrician")
	p.toggle()
	cards.refresh(p)
	cards.equipment_hotspots[2].pressed.emit()
	assert(cards.selected == 2 and "Turbineer" in cards.details(2))
	cards.modes[2].pressed.emit()
	assert(p.crew.autonomous("Turbineer") and cards.plus[2].disabled)
	assert(cards.plus[0].disabled and not cards.plus[0].visible)
	var before = p.load
	cards.plus[2].pressed.emit()
	assert(p.load == before)
	cards.modes[2].pressed.emit()
	cards.plus[2].pressed.emit()
	assert(p.load == before+5)
	assert(cards.minus.size() == 4 and cards.plus.size() == 4)
	cards.modes[4].pressed.emit()
	assert(p.crew.autonomous("Electrician"))
	cards.modes[4].pressed.emit()
	p.toggle()
	p.toggle()
	cards.refresh(p)
	assert(cards.plus[1].disabled and cards.minus[3].disabled)
	print("Spatial role cards, delegation, dispatch, electrical support and pause checks passed")
	var tutorial = Plant.new()
	tutorial.start_training()
	var tutorial_cards = Controls.new()
	root.add_child(tutorial_cards)
	tutorial_cards.changed.connect(func(_persist): tutorial_cards.refresh(tutorial))
	tutorial_cards.refresh(tutorial)
	set_control(tutorial_cards,1,"rods",50)
	set_control(tutorial_cards,2,"load",45)
	for i in range(1200):
		tutorial.tick()
	assert(tutorial.cooling)
	tutorial_cards.refresh(tutorial)
	set_control(tutorial_cards,1,"rods",0)
	set_control(tutorial_cards,2,"load",0)
	for i in range(1200):
		tutorial.tick()
	assert(tutorial.phase == Plant.Phase.HANDOVER)
	print("Direct-control startup and shutdown training passed")
	quit()
