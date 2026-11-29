extends Node
## Central, read-only design data loader.

var worlds: Array = []
var levels: Array = []
var items: Array = []
var quests: Array = []
var achievements: Array = []
var enemies: Dictionary = {}
var bosses: Dictionary = {}
var boss_stats: Dictionary = {}
var shops: Dictionary = {}
var story: Dictionary = {}
var themes: Dictionary = {}
var characters: Dictionary = {}
var audio_manifest: Dictionary = {}
var ui_manifest: Dictionary = {}

var level_by_id: Dictionary = {}
var item_by_id: Dictionary = {}
var quest_by_id: Dictionary = {}
var achievement_by_id: Dictionary = {}
var world_by_id: Dictionary = {}


func _ready() -> void:
	worlds = _json("res://data/worlds.json")
	levels = _json("res://data/levels.json")
	items = _json("res://data/items.json")
	quests = _json("res://data/quests.json")
	achievements = _json("res://data/achievements.json")
	enemies = _json("res://assets/enemies/enemies.json")
	bosses = _json("res://assets/bosses/bosses.json")
	boss_stats = _json("res://data/boss_stats.json")
	shops = _json("res://data/shops.json")
	story = _json("res://data/story.json")
	themes = _json("res://assets/themes.json")
	characters = _json("res://assets/characters/characters.json")
	audio_manifest = _json("res://assets/audio/audio.json")
	ui_manifest = _json("res://assets/ui/ui.json")
	for w in worlds:
		world_by_id[int(w["id"])] = w
	for l in levels:
		level_by_id[int(l["id"])] = l
	for it in items:
		item_by_id[str(it["id"])] = it
	for q in quests:
		quest_by_id[str(q["id"])] = q
	for a in achievements:
		achievement_by_id[str(a["id"])] = a


func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		push_error("Missing data file: " + path)
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed == null:
		push_error("Invalid JSON: " + path)
		return {}
	return parsed


func get_level(id: int) -> Dictionary:
	if level_by_id.has(id):
		return level_by_id[id]
	return _postgame_level(id)


func all_levels() -> Array:
	var out: Array = levels.duplicate()
	for i in range(51, 54):
		out.append(_postgame_level(i))
	return out


func _postgame_level(id: int) -> Dictionary:
	var key := str(id - 50)
	if not story.has("postgame") or not story["postgame"].has(key):
		return {}
	var p: Dictionary = story["postgame"][key]
	var themes_order := ["storm", "snow", "castle"]
	var enemies_by := {
		"storm": ["elementali", "harpia", "golemi_eres", "hija_stuhise"],
		"snow": ["ujku_akullit", "golemi_bore", "zogu_stuhise", "magjistari_ngrire"],
		"castle": ["kaloresi", "magjistari", "gargojla", "gjuetari", "gardiani_fronit"],
	}
	var theme: String = p.get("theme", themes_order[id - 51])
	return {
		"id": id, "world": 11, "world_name": "PROVAT E KUJTESËS",
		"name": p.get("name", "Provë"), "theme": theme,
		"objective": p.get("desc", "Kalo provën e kujtesës."),
		"length": 220 + (id - 51) * 30, "rows": 17, "difficulty": 12,
		"boss": null, "enemies": enemies_by.get(theme, ["kaloresi"]),
		"enemy_count": 18 + (id - 51) * 4, "secret": true,
		"secret_kind": "high", "quest": null, "shop": null, "npc": null,
		"checkpoint": true, "mechanic": theme, "music": theme,
		"story_intro": null, "story_end": null, "coins": 120, "crystals": 6,
		"postgame": true,
	}


func item_icon_path(item: Dictionary) -> String:
	var icon := str(item.get("icon", "star"))
	var allowed := ["bolt", "chest", "coin", "crystal", "dress", "gear", "hat", "heart",
		"key", "memory", "music", "page", "potion_blue", "potion_green", "potion_red",
		"quest", "staff", "star", "symbol", "trophy"]
	if icon in allowed:
		return "res://assets/ui/icon_%s.png" % icon
	return "res://assets/ui/icon_star.png"


func item_color(item: Dictionary) -> Color:
	return Color(str(item.get("color", "#ffd76a")))


func palette(theme: String) -> Dictionary:
	if themes.has(theme):
		return themes[theme]["palette"]
	return themes["forest"]["palette"]


func level_story(id: int, key: String) -> String:
	if story.has("levels") and story["levels"].has(str(id)):
		return str(story["levels"][str(id)].get(key, ""))
	return ""


func world_story(id: int, key: String) -> String:
	if story.has("worlds") and story["worlds"].has(str(id)):
		return str(story["worlds"][str(id)].get(key, ""))
	return ""


func boss_story(boss_id: String, key: String, fallback: Variant = "") -> Variant:
	if story.has("bosses") and story["bosses"].has(boss_id):
		return story["bosses"][boss_id].get(key, fallback)
	return fallback


func boss_name(boss_id: String) -> String:
	return str(boss_story(boss_id, "name", boss_id.capitalize()))


func quest_for_level(id: int) -> Dictionary:
	for q in quests:
		if int(q["level"]) == id:
			return q
	return {}


func levels_in_world(world_id: int) -> Array:
	var out: Array = []
	for l in levels:
		if int(l["world"]) == world_id:
			out.append(l)
	return out


func shop_for_level(id: int) -> Dictionary:
	var l := get_level(id)
	if l.is_empty() or l.get("shop", null) == null:
		return {}
	var key := str(l["shop"])
	if shops.has(key):
		var s: Dictionary = shops[key].duplicate(true)
		s["id"] = key
		return s
	return {}


func next_level_id(id: int) -> int:
	if id >= 50:
		return 0
	return id + 1


func enemy_texture(id: String) -> String:
	return "res://assets/enemies/%s.png" % id


func boss_texture(id: String, phase: int = -1) -> String:
	if id == "kucedra" and phase >= 0:
		return "res://assets/bosses/kucedra_p%d.png" % clampi(phase, 0, 3)
	return "res://assets/bosses/%s.png" % id
