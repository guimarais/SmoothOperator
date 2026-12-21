extends SceneTree

const Plant = preload("res://plant.gd")

func _initialize():
	assert(Plant.mode_save_path("campaign") != Plant.mode_save_path("free-play"))
	var campaign = Plant.new()
	assert(campaign.setup_new("campaign","starter","  My Coastal Station  "))
	campaign.cash = 780
	campaign.shift = 3
	campaign.crew.hire("Operator")
	campaign.crew.roster.Operator.rank = 1
	var free_play = Plant.new()
	assert(free_play.setup_new("free-play","established","Harbour Station"))
	assert(free_play.shift == 7 and free_play.cash == 1500 and free_play.upgraded_rpv)
	assert(free_play.crew.roster.size() == 6)
	assert(free_play.crew.roster.Manager.rank == 1)
	assert(not Plant.new().setup_new("free-play","fleet","Fleet"))
	assert(not Plant.new().setup_new("campaign","established","Invalid"))
	var starter = Plant.new()
	assert(starter.setup_new("free-play","starter",""))
	assert(starter.station_name == "Coastal Station" and starter.cash == Plant.Campaign.STARTING_CASH)
	for scenario in ["medium", "large"]:
		var larger = Plant.new()
		assert(larger.setup_new("free-play",scenario,""))
		assert(larger.core_bundles.size() == (16 if scenario == "medium" else 25))
	free_play.rename_station("  Harbour Two  ")
	assert(free_play.station_name == "Harbour Two")

	var campaign_test = "user://test-campaign-mode.save"
	var free_play_test = "user://test-free-play-mode.save"
	assert(campaign.save_campaign(campaign_test))
	assert(free_play.save_campaign(free_play_test))
	var first = Plant.new()
	var second = Plant.new()
	assert(first.load_campaign(campaign_test))
	assert(second.load_campaign(free_play_test))
	assert(first.station_name == "My Coastal Station" and first.cash == 780 and first.shift == 3)
	assert(first.mode == "campaign" and first.crew.roster.Operator.rank == 1)
	assert(second.mode == "free-play" and second.station_name == "Harbour Two" and second.shift == 7)

	# Reproduce the original save format with no name or mode fields.
	var old_path = "user://test-legacy-mode.save"
	var old = FileAccess.open(old_path,FileAccess.WRITE)
	old.store_var({"crew":{}, "cash":425.0, "shift":4})
	old.close()
	var restored = Plant.new()
	assert(restored.load_campaign(old_path))
	assert(restored.mode == "campaign" and restored.station_name == "Coastal Station")
	assert(restored.cash == 425 and restored.shift == 4)
	for path in [campaign_test,free_play_test,old_path]:
		DirAccess.remove_absolute(path)
	print("Game mode, station naming, save isolation and legacy compatibility checks passed")
	quit()
