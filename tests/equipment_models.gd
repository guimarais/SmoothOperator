extends SceneTree

const Plant = preload("res://plant.gd")

func _initialize():
	var p = Plant.new()
	p.phase = Plant.Phase.HANDOVER
	p.unlocked = true
	p.cash = 5000
	assert(not p.can_install_model(0, 1))
	p.open_outage()
	for family in [0, 1, 3]:
		var before = p.cash
		p.install_model(family, 1)
		assert(p.equipment_models[family] == 1)
		assert(p.cash == before - p.MODEL_PRICES[family][1])
		p.install_model(family, 1)
		assert(p.cash == before - p.MODEL_PRICES[family][1])
		p.install_model(family, 2)
		assert(p.equipment_models[family] == 2)
	assert(p.thermal_capacity() == 100 and p.steam_capacity() == 102 and p.export_capacity() == 100)
	p.install_model(0, 0)
	assert(p.thermal_capacity() == 88)
	p.install_model(2, 1)
	assert(p.efficient and p.burn_multiplier() < 1)
	assert(not p.can_install_model(2, 2))
	p.installed_this_stop = false
	p.install_model(2, 2)
	assert(not p.efficient and p.equipment_models[2] == 2)
	var path = "user://equipment-model-test.save"
	assert(p.save_campaign(path))
	var restored = Plant.new()
	assert(restored.load_campaign(path))
	assert(restored.equipment_models == p.equipment_models)
	var file = FileAccess.open(path, FileAccess.READ)
	var legacy = file.get_var().history[0]
	file.close()
	legacy.erase("equipment_models")
	legacy.upgraded_rpv = true
	legacy.upgraded_steam = false
	legacy.efficient = true
	legacy.upgraded_grid = true
	file = FileAccess.open(path, FileAccess.WRITE)
	file.store_var(legacy)
	file.close()
	assert(restored.load_campaign(path))
	assert(restored.equipment_models == [2, 0, 1, 2])
	assert(restored.thermal_capacity() == 100 and restored.export_capacity() == 100 and restored.burn_multiplier() < 1)
	DirAccess.remove_absolute(path)
	print("Equipment model purchase, replacement and save migration checks passed")
	quit()
