extends SceneTree

const Plant = preload("res://plant.gd")
const CareerSaves = preload("res://career_saves.gd")
const CAMPAIGN = "user://career-slots-test-campaign.save"
const FREE_PLAY = "user://career-slots-test-free.save"

class TestConsole extends "res://main.gd":
	func open_save_store(game_mode: String):
		return CareerSaves.new(CAMPAIGN if game_mode == "campaign" else FREE_PLAY)

func _initialize():
	call_deferred("verify")

func verify():
	for path in [CAMPAIGN,FREE_PLAY]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	var p = Plant.new()
	p.setup_new("campaign","starter","Coastal Station")
	var source = CareerSaves.new(CAMPAIGN)
	for slot in range(10):
		p.station_name = "Station %d" % slot
		assert(source.create_career(slot,p))
	assert(not source.create_career(10,p))
	assert(source.data.slots.size() == 10 and source.continue_record().slot == 9)
	var original_id = source.slot_record(3).career_id
	var free = CareerSaves.new(FREE_PLAY)
	p.setup_new("free-play","established","Harbour")
	assert(free.create_career(0,p))
	var free_before = FileAccess.get_file_as_bytes(FREE_PLAY)
	p.mode = "campaign"
	p.phase = Plant.Phase.RUNNING
	assert(not source.save_manual(3,p) and not source.save_shift_end(3,p))
	p.phase = Plant.Phase.PAUSED
	assert(not source.save_manual(3,p))
	p.phase = Plant.Phase.HANDOVER
	for shift in range(1,13):
		p.shift = shift
		p.cash = shift*100
		if shift == 12:
			p.phase = Plant.Phase.TRIPPED
		assert(source.save_shift_end(3 if shift%2 == 0 else 4,p))
	assert(source.data.autosaves.size() == 10)
	assert(source.data.autosaves[0].snapshot.shift == 12)
	assert(source.data.autosaves[-1].snapshot.shift == 3)
	assert(source.slot_record(3).snapshot.shift == 1)
	assert(source.continue_record().snapshot.shift == 12)
	p.phase = Plant.Phase.HANDOVER
	p.cash = 9999
	assert(source.save_manual(3,p))
	assert(source.continue_record().snapshot.cash == 9999)
	assert(source.data.autosaves.size() == 10)
	assert(source.mark_played(4))
	assert(source.continue_record().slot == 4 and source.continue_record().snapshot.shift == 11)
	assert(source.restore_auto(0,3))
	assert(source.slot_record(3).career_id == original_id and source.continue_record().snapshot.shift == 12)

	# Overwriting a slot keeps its history but Continue must ignore the old career.
	p = Plant.new()
	p.setup_new("campaign","starter","Replacement")
	assert(source.create_career(3,p))
	assert(source.slot_record(3).career_id != original_id)
	assert(source.continue_record().snapshot.station_name == "Replacement")
	assert(source.data.autosaves[0].career_id == original_id)
	assert(source.restore_auto(0,3))
	assert(source.slot_record(3).snapshot.shift == 12 and source.slot_record(3).career_id != original_id)
	assert(source.data.autosaves.size() == 10)
	assert(FileAccess.get_file_as_bytes(FREE_PLAY) == free_before)
	var campaign_before = FileAccess.get_file_as_bytes(CAMPAIGN)
	var free_plant = Plant.new()
	free_plant.setup_new("free-play","established","Other station")
	free_plant.phase = Plant.Phase.HANDOVER
	assert(free.save_shift_end(0,free_plant))
	var free_id = free.slot_record(0).career_id
	assert(free.restore_auto(0,1))
	assert(free.slot_record(1).career_id != free_id and free.slot_record(0).career_id == free_id)
	assert(free.data.autosaves.size() == 1)
	for slot in range(2,10):
		free_plant.phase = Plant.Phase.READY
		assert(free.create_career(slot,free_plant))
	for shift in range(2,13):
		free_plant.phase = Plant.Phase.HANDOVER
		free_plant.shift = shift
		assert(free.save_shift_end(shift%10,free_plant))
	assert(free.data.autosaves.size() == 10 and free.data.autosaves[-1].snapshot.shift == 3)
	assert(FileAccess.get_file_as_bytes(CAMPAIGN) == campaign_before)
	var reopened = CareerSaves.new(CAMPAIGN)
	assert(reopened.continue_record().snapshot.shift == 12)
	# Opening the same career does not require a disk rewrite.
	assert(DirAccess.make_dir_absolute(CAMPAIGN+".tmp") == OK)
	assert(reopened.mark_played(3))
	DirAccess.remove_absolute(CAMPAIGN+".tmp")

	# Migrate the previous five-entry file, retaining only true shift ends in history.
	var legacy_path = CAMPAIGN + ".legacy"
	p = Plant.new()
	p.phase = Plant.Phase.HANDOVER
	p.shift = 2
	assert(p.save_campaign(legacy_path,true))
	p.cash += 50
	assert(p.save_campaign(legacy_path))
	p.outage = true
	assert(p.save_campaign(legacy_path))
	p.outage = false
	p.phase = Plant.Phase.PAUSED
	p.ticks = 120
	p.shift = 3
	assert(p.save_campaign(legacy_path))
	var migrated = CareerSaves.new(legacy_path)
	assert(migrated.slot_record(0).snapshot.shift == 3)
	assert(migrated.data.autosaves.size() == 1 and migrated.data.autosaves[0].snapshot.shift == 2)
	assert(migrated.mark_played(0))
	assert(CareerSaves.new(legacy_path).continue_record().snapshot.shift == 3)
	DirAccess.remove_absolute(legacy_path)

	# Normal game entry: transactions and pauses do not change the manual file.
	var game = TestConsole.new()
	root.add_child(game)
	game.start_game("campaign","starter","UI Station",false,0)
	var before = FileAccess.get_file_as_bytes(CAMPAIGN)
	game.plant.cash += 50
	game.refresh()
	assert(FileAccess.get_file_as_bytes(CAMPAIGN) == before)
	game.return_home()
	assert(is_instance_valid(game.leave_dialog))
	game.leave_dialog.canceled.emit()
	assert(not game.selecting)
	assert(game.save_campaign())
	var after_manual = FileAccess.get_file_as_bytes(CAMPAIGN)
	game.toggle()
	game.plant.ticks = 60
	game.toggle()
	assert(not game.save_campaign() and FileAccess.get_file_as_bytes(CAMPAIGN) == after_manual)
	game.return_home()
	assert(is_instance_valid(game.leave_dialog))
	game.leave_dialog.canceled.emit()
	game.toggle()
	game.emergency.pressed.emit()
	assert(game.plant.phase == Plant.Phase.TRIPPED)
	assert(game.save_store.data.autosaves[0].snapshot.phase == Plant.Phase.TRIPPED)
	assert(game.save_store.slot_record(0).snapshot.phase == Plant.Phase.READY)
	game.return_home()
	assert(game.selecting)
	game.continue_career("campaign")
	assert(game.plant.phase == Plant.Phase.TRIPPED)
	game.return_home()
	assert(game.selecting)
	game.start_game("campaign","starter","",true,0)
	assert(game.plant.phase == Plant.Phase.READY)
	game.toggle()
	game.plant.ticks = Plant.DURATION-1
	game._physics_process(1.0/Plant.HZ)
	assert(game.plant.phase == Plant.Phase.HANDOVER and game.save_store.data.autosaves[0].snapshot.phase == Plant.Phase.HANDOVER)
	game.return_home()
	assert(game.selecting)
	game.continue_career("campaign")
	game.plant.cash += 10
	var manual_cash = game.plant.cash
	game.return_home()
	assert(is_instance_valid(game.leave_dialog))
	game.leave_dialog.custom_action.emit("save")
	assert(game.selecting and CareerSaves.new(CAMPAIGN).slot_record(0).snapshot.cash == manual_cash)
	game.queue_free()
	await process_frame
	for path in [CAMPAIGN,FREE_PLAY]:
		DirAccess.remove_absolute(path)
	print("Ten career slots, pooled shift-end autosaves, recovery, migration and save/exit rules passed")
	quit()
