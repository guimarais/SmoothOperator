extends RefCounted

const Plant = preload("res://plant.gd")
const LIMIT = 10
const VERSION = 3

var path: String
var data: Dictionary
var readable := true
var migration_pending := false

func _init(save_path: String):
	path = save_path
	data = {"version": VERSION, "slots": [], "autosaves": [], "last_played": -1, "sequence": 0}
	data.slots.resize(LIMIT)
	if not FileAccess.file_exists(path):
		return
	var file = FileAccess.open(path,FileAccess.READ)
	if file == null:
		readable = false
		return
	var stored = file.get_var()
	file.close()
	if stored is Dictionary and stored.get("version") == VERSION:
		if stored.get("slots") is Array and stored.slots.size() == LIMIT and stored.get("autosaves") is Array and stored.get("last_played") is int and stored.get("sequence") is int:
			data = stored
			for i in LIMIT:
				if not valid_record(data.slots[i]):
					data.slots[i] = null
			data.autosaves = data.autosaves.filter(func(record): return valid_record(record))
			data.autosaves.resize(mini(LIMIT,data.autosaves.size()))
			return
	var legacy = Plant.read_save_history(path)
	if legacy.is_empty():
		readable = false
		return
	# Oldest first gives migrated entries stable ordering. The old format did
	# not identify settlement writes, so keep the earliest matching terminal state.
	migration_pending = true
	var migrated_results := []
	for i in range(legacy.size()-1,-1,-1):
		var snapshot = legacy[i]
		var record = make_record(data,0,1,snapshot)
		record.saved_at = snapshot.get("saved_at","Legacy save")
		if snapshot.get("phase",Plant.Phase.READY) in [Plant.Phase.HANDOVER,Plant.Phase.TRIPPED,Plant.Phase.EMPTY] and not snapshot.get("outage",false):
			var result = [snapshot.get("shift",1),snapshot.get("phase"),snapshot.get("ticks",0),snapshot.get("sales",0),snapshot.get("accepted",0),snapshot.get("requested",0),snapshot.get("reason","")]
			if result not in migrated_results:
				data.autosaves.push_front(record)
				migrated_results.append(result)
		if i == 0:
			data.slots[0] = record
	data.last_played = 0

static func for_mode(mode: String):
	return new(Plant.mode_save_path(mode))

static func valid_record(record: Variant) -> bool:
	return record is Dictionary and record.get("slot") is int and record.slot >= 0 and record.slot < LIMIT and record.get("career_id") is int and record.get("sequence") is int and Plant.valid_snapshot(record.get("snapshot"))

func make_record(target: Dictionary, slot: int, career_id: int, snapshot: Dictionary) -> Dictionary:
	target.sequence += 1
	return {"slot": slot, "career_id": career_id, "sequence": target.sequence, "saved_at": Time.get_datetime_string_from_system(), "snapshot": snapshot.duplicate(true)}

func write(target: Dictionary) -> bool:
	if not readable:
		return false
	var temporary = path + ".tmp"
	var file = FileAccess.open(temporary,FileAccess.WRITE)
	if file == null:
		return false
	file.store_var(target)
	file.flush()
	var error = file.get_error()
	file.close()
	if error != OK or DirAccess.rename_absolute(temporary,path) != OK:
		DirAccess.remove_absolute(temporary)
		return false
	data = target
	migration_pending = false
	return true

func slot_record(slot: int):
	return data.slots[slot] if slot >= 0 and slot < LIMIT else null

func latest(slot: int):
	var record = slot_record(slot)
	if record == null:
		return null
	for auto in data.autosaves:
		if auto.career_id == record.career_id and auto.sequence > record.sequence:
			record = auto
	return record

func continue_record():
	var record = latest(data.last_played)
	if record != null:
		return record
	for i in LIMIT:
		var candidate = latest(i)
		if candidate != null and (record == null or candidate.sequence > record.sequence):
			record = candidate
	return record

func mark_played(slot: int) -> bool:
	if slot_record(slot) == null:
		return false
	if data.last_played == slot and not migration_pending:
		return true
	var target = data.duplicate(true)
	target.last_played = slot
	return write(target)

func create_career(slot: int, plant) -> bool:
	if slot < 0 or slot >= LIMIT or plant.training or plant.phase in [Plant.Phase.RUNNING,Plant.Phase.PAUSED] or not Plant.valid_snapshot(plant.make_snapshot()):
		return false
	var target = data.duplicate(true)
	target.slots[slot] = make_record(target,slot,target.sequence+1,plant.make_snapshot())
	target.last_played = slot
	return write(target)

func save_manual(slot: int, plant) -> bool:
	var original = slot_record(slot)
	if original == null or plant.training or plant.phase in [Plant.Phase.RUNNING,Plant.Phase.PAUSED]:
		return false
	var target = data.duplicate(true)
	target.slots[slot] = make_record(target,slot,original.career_id,plant.make_snapshot())
	target.last_played = slot
	return write(target)

func save_shift_end(slot: int, plant) -> bool:
	var original = slot_record(slot)
	if original == null or not plant.at_report() or plant.outage:
		return false
	var target = data.duplicate(true)
	target.autosaves.push_front(make_record(target,slot,original.career_id,plant.make_snapshot()))
	if target.autosaves.size() > LIMIT:
		target.autosaves.resize(LIMIT)
	target.last_played = slot
	return write(target)

func restore_auto(index: int, slot: int) -> bool:
	if index < 0 or index >= data.autosaves.size() or slot < 0 or slot >= LIMIT:
		return false
	var source = data.autosaves[index]
	var original = slot_record(slot)
	var target = data.duplicate(true)
	var career_id = original.career_id if original != null and original.career_id == source.career_id else target.sequence+1
	target.slots[slot] = make_record(target,slot,career_id,source.snapshot)
	target.last_played = slot
	return write(target)
