extends RefCounted

const SAVE_PATH := "user://first_oath_v1.json"
var save_path := SAVE_PATH
var definitions: Array = []
var unlocked: Array = ["small"]
var mastery: Dictionary = {"small": 0.0}
var equipped := "small"
var completed := false
var checkpoint := 0
var inventory: Dictionary = {}

func _init() -> void:
	definitions = JSON.parse_string(FileAccess.get_file_as_string("res://data/shields.json"))

func shield(id: String = equipped) -> Dictionary:
	for entry in definitions:
		if entry.id == id:
			return entry
	return definitions[0]

func absorb(material: String) -> String:
	for entry in definitions:
		if entry.material == material:
			if entry.id in unlocked:
				mastery[entry.id] = minf(100.0, float(mastery.get(entry.id, 0)) + 5)
			else:
				unlocked.append(entry.id)
				mastery[entry.id] = 0.0
			return entry.name
	return ""

func add_mastery(amount: float) -> void:
	mastery[equipped] = minf(100.0, float(mastery.get(equipped, 0)) + amount)

func bonus(stat: String) -> float:
	var value := 0.0
	for id in unlocked:
		if float(mastery.get(id, 0)) >= 100:
			value += float(shield(id).get(stat, 0))
	return value

func save_progress() -> bool:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify({"version":1,"unlocked":unlocked,"mastery":mastery,"equipped":equipped,"completed":completed,"checkpoint":checkpoint,"inventory":inventory}))
	return true

func load_progress() -> void:
	if not FileAccess.file_exists(save_path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(save_path))
	if not data is Dictionary or data.get("version") != 1:
		return
	if not data.get("unlocked") is Array or not data.get("mastery") is Dictionary:
		return
	unlocked = ["small"]
	mastery = {"small":0.0}
	for entry in definitions:
		if entry.id in data.unlocked:
			if entry.id not in unlocked:
				unlocked.append(entry.id)
			var value = data.mastery.get(entry.id, 0)
			mastery[entry.id] = clampf(float(value), 0, 100) if (value is float or value is int) else 0.0
	equipped = data.get("equipped", "small") if data.get("equipped", "small") in unlocked else "small"
	completed = data.get("completed", false) == true
	var saved_checkpoint = data.get("checkpoint",0)
	checkpoint = int(saved_checkpoint) if (saved_checkpoint is float or saved_checkpoint is int) and int(saved_checkpoint) in [0,3,4] else 0
	var saved_inventory = data.get("inventory",{})
	if saved_inventory is Dictionary:
		for key in ["coins","sword","herbs","potions"]:
			var value = saved_inventory.get(key,0)
			inventory[key] = clampi(int(value),0,3 if key=="sword" else 9999) if (value is float or value is int) else 0
		inventory.story = saved_inventory.get("story",false) == true
