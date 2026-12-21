extends SceneTree

const Plant = preload("res://plant.gd")

func _initialize():
	var directory = "user://rolling-test-" + str(Time.get_ticks_usec())
	assert(DirAccess.make_dir_absolute(directory) == OK)
	var campaign_path = directory + "/campaign.save"
	var free_path = directory + "/free-play.save"
	var campaign = Plant.new()
	campaign.setup_new("campaign","starter","Coastal Station")
	var free = Plant.new()
	free.setup_new("free-play","established","Harbour Station")
	assert(free.save_campaign(free_path))
	var free_before = FileAccess.get_file_as_bytes(free_path)
	var malformed_path = directory + "/malformed.save"
	var malformed_file = FileAccess.open(malformed_path,FileAccess.WRITE)
	malformed_file.store_var({"version":2,"history":[{"crew":{},"phase":99},{"crew":{},"cash":"bad"},{"crew":{},"cash":321.0,"shift":4}]})
	malformed_file.close()
	assert(Plant.read_save_history(malformed_path).size() == 1)
	var fallback = Plant.new()
	assert(fallback.load_campaign(malformed_path) and fallback.shift == 4 and fallback.cash == 321)
	DirAccess.remove_absolute(malformed_path)

	# An old dictionary is preserved as the oldest entry on the first new write.
	var file = FileAccess.open(campaign_path,FileAccess.WRITE)
	file.store_var({"crew": {}, "mode": "campaign", "station_name": "Legacy Station", "cash": 123.0, "shift": 1})
	file.close()
	var legacy = Plant.new()
	assert(legacy.load_campaign(campaign_path))
	assert(legacy.cash == 123 and legacy.station_name == "Legacy Station")
	assert(Plant.read_save_history(campaign_path).size() == 1)
	assert(campaign.save_campaign(campaign_path))
	assert(Plant.read_save_history(campaign_path).size() == 2)

	# Repeated identical checkpoints should not consume history slots.
	var before = FileAccess.get_file_as_bytes(campaign_path)
	assert(campaign.save_campaign(campaign_path))
	assert(FileAccess.get_file_as_bytes(campaign_path) == before)
	for index in range(1,7):
		campaign.shift = index + 1
		campaign.cash = 1000 + index
		campaign.fresh_bundles = index % 4
		campaign.spent_bundles = index
		campaign.station_infrastructure[0] = index % 2 == 0
		assert(campaign.save_campaign(campaign_path))
	var history = Plant.read_save_history(campaign_path)
	assert(history.size() == 5)
	for index in range(5):
		assert(history[index].shift == 7-index)
	assert(history[0].has("saved_at"))
	assert(FileAccess.get_file_as_bytes(free_path) == free_before)

	# Restore an older snapshot without a write, then append a new branch of play.
	var newest = Plant.new()
	assert(newest.load_campaign(campaign_path))
	assert(newest.shift == 7)
	var restored = Plant.new()
	before = FileAccess.get_file_as_bytes(campaign_path)
	assert(restored.load_campaign(campaign_path,2))
	assert(restored.shift == 5 and restored.cash == 1004)
	assert(restored.spent_bundles == 4 and restored.station_infrastructure[0])
	assert(FileAccess.get_file_as_bytes(campaign_path) == before)
	assert(not restored.load_campaign(campaign_path,5))
	restored.cash = 2222
	assert(restored.save_campaign(campaign_path))
	history = Plant.read_save_history(campaign_path)
	assert(history.size() == 5 and history[0].cash == 2222 and history[1].shift == 7)
	# Saving an exactly restored older state promotes that entry without losing a slot.
	assert(newest.save_campaign(campaign_path))
	history = Plant.read_save_history(campaign_path)
	assert(history[0].shift == 7 and history[1].cash == 2222 and history[-1].shift == 4)
	assert(history.size() == 5)

	# A failed temporary write must leave the previous checkpoint file intact.
	before = FileAccess.get_file_as_bytes(campaign_path)
	assert(DirAccess.make_dir_absolute(campaign_path+".tmp") == OK)
	restored.cash += 1
	assert(not restored.save_campaign(campaign_path))
	assert(FileAccess.get_file_as_bytes(campaign_path) == before)
	DirAccess.remove_absolute(campaign_path+".tmp")

	# The confirmed New Game write atomically starts a one-entry history.
	var new_game = Plant.new()
	new_game.setup_new("campaign","starter","New Station")
	assert(new_game.save_campaign(campaign_path,true))
	history = Plant.read_save_history(campaign_path)
	assert(history.size() == 1 and history[0].station_name == "New Station")
	assert(FileAccess.get_file_as_bytes(free_path) == free_before)
	DirAccess.remove_absolute(campaign_path)
	DirAccess.remove_absolute(free_path)
	DirAccess.remove_absolute(directory)
	print("Rolling autosave rollover, deduplication, restore, migration, atomic failure and mode isolation passed")
	quit()
