extends Node
## Persistent save data. Everything the player earns survives restarts.

const SAVE_PATH := "user://motrat_save.json"
const SAVE_VERSION := 1

var data: Dictionary = {}


func _ready() -> void:
	load_game()
	apply_settings()


func _default() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"unlocked_level": 1,
		"completed": {},
		"best": {},
		"coins": 0,
		"crystals": 0,
		"inventory": {
			"outfit_fillore": true,
			"staff_fillestar": true,
			"hair_geshtenje": true,
			"hair_bob": true,
		},
		"equipped": {
			"outfit": "outfit_fillore",
			"hat": "",
			"staff": "staff_fillestar",
			"hair_style": "hair_bob",
			"hair_color": "hair_geshtenje",
		},
		"quests": {},
		"achievements": {},
		"stats": {
			"coins_total": 0,
			"crystals_total": 0,
			"secrets": 0,
			"quests_done": 0,
			"magic_kills": 0,
			"stomp_kills": 0,
			"perfect_levels": 0,
			"animals": 0,
			"symbols": 0,
			"pages": 0,
			"memories": 0,
			"levels_done": 0,
			"bosses_done": 0,
			"deaths": 0,
		},
		"story": {},
		"settings": {
			"music": 0.8,
			"sfx": 0.9,
			"touch": OS.has_feature("mobile"),
			"shake": true,
			"fullscreen": false,
		},
		"playtime": 0.0,
		"ending_seen": false,
		"postgame_unlocked": false,
		"postgame_done": {},
		"last_level": 1,
	}


func load_game() -> void:
	data = _default()
	if FileAccess.file_exists(SAVE_PATH):
		var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
		if f:
			var parsed: Variant = JSON.parse_string(f.get_as_text())
			f.close()
			if parsed is Dictionary:
				data = _merge(data, parsed)
	# Ensure every starting item exists even in old saves.
	for id in ["outfit_fillore", "staff_fillestar", "hair_geshtenje", "hair_bob"]:
		data["inventory"][id] = true


func _merge(base: Dictionary, incoming: Dictionary) -> Dictionary:
	var out := base.duplicate(true)
	for k in incoming.keys():
		if out.has(k) and out[k] is Dictionary and incoming[k] is Dictionary:
			out[k] = _merge(out[k], incoming[k])
		else:
			out[k] = incoming[k]
	return out


func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		push_error("Could not write save file")
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.close()


func reset_game() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))
	data = _default()
	save_game()
	apply_settings()


func apply_settings() -> void:
	var s: Dictionary = data["settings"]
	if Audio:
		Audio.apply_volumes(float(s.get("music", 0.8)), float(s.get("sfx", 0.9)))
	if DisplayServer.get_name() != "headless":
		var want_fs := bool(s.get("fullscreen", false))
		var mode := DisplayServer.window_get_mode()
		if want_fs and mode != DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif not want_fs and mode == DisplayServer.WINDOW_MODE_FULLSCREEN:
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)


func is_level_unlocked(id: int) -> bool:
	if id >= 51:
		return bool(data.get("postgame_unlocked", false))
	return id <= int(data.get("unlocked_level", 1)) or data["completed"].has(str(id))


func is_level_completed(id: int) -> bool:
	return data["completed"].has(str(id))


func is_world_unlocked(world_id: int) -> bool:
	if world_id >= 11:
		return bool(data.get("postgame_unlocked", false))
	return is_level_unlocked((world_id - 1) * 5 + 1)


func unlock_level(id: int) -> void:
	if id > int(data.get("unlocked_level", 1)):
		data["unlocked_level"] = id
		save_game()


func complete_level(id: int, result: Dictionary) -> void:
	var key := str(id)
	data["completed"][key] = true
	var old: Dictionary = data["best"].get(key, {})
	var best_coins := int(old.get("coins", -1))
	if int(result.get("coins", 0)) > best_coins:
		data["best"][key] = result.duplicate(true)
	if id < 50:
		unlock_level(id + 1)
	elif id == 50:
		data["ending_seen"] = true
		data["postgame_unlocked"] = true
		data["inventory"]["outfit_legjendar"] = true
		data["inventory"]["staff_stuhi"] = true
	data["last_level"] = mini(id + 1, 50)
	save_game()


func complete_postgame(id: int, result: Dictionary) -> void:
	data["postgame_done"][str(id)] = true
	data["best"][str(id)] = result.duplicate(true)
	save_game()


func has_item(id: String) -> bool:
	return bool(data["inventory"].get(id, false))


func add_item(id: String) -> void:
	data["inventory"][id] = true
	save_game()


func equip(category: String, id: String) -> void:
	data["equipped"][category] = id
	save_game()


func add_coins(n: int) -> void:
	data["coins"] = int(data["coins"]) + n
	data["stats"]["coins_total"] = int(data["stats"].get("coins_total", 0)) + maxi(n, 0)
	save_game()


func spend_coins(n: int) -> bool:
	if int(data["coins"]) < n:
		return false
	data["coins"] = int(data["coins"]) - n
	save_game()
	return true


func add_crystals(n: int) -> void:
	data["crystals"] = int(data["crystals"]) + n
	data["stats"]["crystals_total"] = int(data["stats"].get("crystals_total", 0)) + maxi(n, 0)
	save_game()


func add_stat(key: String, n: int = 1) -> void:
	data["stats"][key] = int(data["stats"].get(key, 0)) + n
	save_game()


func mark_seen(key: String) -> bool:
	if data["story"].has(key):
		return false
	data["story"][key] = true
	save_game()
	return true


func seen(key: String) -> bool:
	return data["story"].has(key)


func quest_state(id: String) -> Dictionary:
	if data["quests"].has(id):
		return data["quests"][id]
	return {"state": "new", "count": 0}


func set_quest(id: String, state: String, count: int = 0) -> void:
	data["quests"][id] = {"state": state, "count": count}
	save_game()


func achievement_unlocked(id: String) -> bool:
	return data["achievements"].has(id)


func unlock_achievement(id: String) -> bool:
	if achievement_unlocked(id):
		return false
	data["achievements"][id] = true
	save_game()
	return true


func achievement_progress(ach: Dictionary) -> int:
	var goal := int(ach.get("goal", 1))
	var id := str(ach.get("id", ""))
	if id == "hapi_pare":
		return mini(int(data["stats"].get("levels_done", 0)), goal)
	if id == "mbledhesja":
		return mini(int(data["stats"].get("coins_total", 0)), goal)
	if id == "gjurmuesja":
		return mini(int(data["stats"].get("secrets", 0)), goal)
	if id == "mikesha_kafsheve":
		return mini(int(data["stats"].get("animals", 0)), goal)
	if id == "zemergjere":
		return mini(int(data["stats"].get("quests_done", 0)), goal)
	if id == "magjistarja":
		return mini(int(data["stats"].get("magic_kills", 0)), goal)
	if id == "epandalshmja":
		return mini(int(data["stats"].get("perfect_levels", 0)), 1)
	if id == "koleksionistja":
		return mini(int(data["stats"].get("symbols", 0)), goal)
	if id == "motrat_bashke":
		return 1 if bool(data.get("ending_seen", false)) else 0
	if id == "shpetimtarja":
		return mini(int(data["stats"].get("bosses_done", 0)), 1)
	if id == "dritedrites":
		return mini(int(data["stats"].get("crystals_total", 0)), goal)
	if id == "lexuesja":
		return mini(int(data["stats"].get("pages", 0)), goal)
	if id == "kujtimtarja":
		return mini(int(data["stats"].get("memories", 0)), goal)
	if id == "mjeshtrja":
		return mini(int(data["stats"].get("stomp_kills", 0)), goal)
	if id == "perfektja":
		return mini(int(data["stats"].get("perfect_levels", 0)), goal)
	return 0


func check_achievements() -> Array:
	var newly: Array = []
	for a in Data.achievements:
		if achievement_unlocked(str(a["id"])):
			continue
		if achievement_progress(a) >= int(a.get("goal", 1)):
			if unlock_achievement(str(a["id"])):
				newly.append(a)
	return newly


func add_playtime(delta: float) -> void:
	data["playtime"] = float(data.get("playtime", 0.0)) + delta
