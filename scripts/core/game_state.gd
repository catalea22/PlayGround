extends Node
## Live game state, run session, progression, quests, shop and achievements.

signal coins_changed(total: int)
signal crystals_changed(total: int)
signal health_changed(current: int, maximum: int)
signal magic_changed(current: float, maximum: float)
signal boss_health_changed(name: String, current: int, maximum: int)
signal boss_started(name: String, current: int, maximum: int)
signal boss_ended
signal toast(text: String, color: Color)
signal achievement_unlocked(ach: Dictionary)
signal player_died
signal level_finished(result: Dictionary)
signal objective_changed(text: String)

var current_level_id := 1
var level_data: Dictionary = {}
var run_active := false
var run_coins := 0
var run_crystals := 0
var run_secret := false
var run_pages := 0
var run_symbols := 0
var run_time := 0.0
var run_damage := 0
var run_kills := 0
var run_quest_counts: Dictionary = {}

var health := 5
var magic := 100.0
var checkpoint_pos := Vector2.ZERO
var checkpoint_active := false
var last_safe_pos := Vector2.ZERO

var boss_active := false
var boss_defeated := false
var boss_name := ""
var boss_hp := 0
var boss_hp_max := 1

var dialogue_active := false
var hud_locked := false
var pending_ending := false


func _process(delta: float) -> void:
	if run_active and not get_tree().paused:
		run_time += delta
		if magic < magic_max():
			magic = minf(magic_max(), magic + delta * 2.2)
			magic_changed.emit(magic, magic_max())


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if Save:
			Save.add_playtime(0.0)
			Save.save_game()


func start_level(id: int) -> void:
	current_level_id = id
	level_data = Data.get_level(id)
	run_active = true
	run_coins = 0
	run_crystals = 0
	run_secret = false
	run_pages = 0
	run_symbols = 0
	run_time = 0.0
	run_damage = 0
	run_kills = 0
	run_quest_counts = {}
	health = max_health()
	magic = magic_max()
	checkpoint_pos = Vector2.ZERO
	checkpoint_active = false
	last_safe_pos = Vector2.ZERO
	boss_active = false
	boss_defeated = false
	boss_name = ""
	boss_hp = 0
	boss_hp_max = 1
	dialogue_active = false
	hud_locked = false
	pending_ending = false
	Save.data["last_level"] = id
	Save.save_game()
	health_changed.emit(health, max_health())
	magic_changed.emit(magic, magic_max())
	coins_changed.emit(int(Save.data["coins"]))
	crystals_changed.emit(int(Save.data["crystals"]))
	objective_changed.emit(str(level_data.get("objective", "")))


func leave_level() -> void:
	run_active = false
	dialogue_active = false
	boss_active = false


func max_health() -> int:
	var upgrades: Dictionary = Save.data.get("upgrades", {})
	return clampi(5 + int(upgrades.get("heart", 0)), 5, 8)


func magic_max() -> float:
	return 100.0


func magic_damage() -> int:
	var upgrades: Dictionary = Save.data.get("upgrades", {})
	return 2 + int(upgrades.get("magic", 0))


func magic_cooldown() -> float:
	var upgrades: Dictionary = Save.data.get("upgrades", {})
	return maxf(0.22, 0.85 - 0.12 * int(upgrades.get("focus", 0)))


func magnet_radius() -> float:
	var upgrades: Dictionary = Save.data.get("upgrades", {})
	return 30.0 + 16.0 * int(upgrades.get("magnet", 0))


func armor() -> int:
	var upgrades: Dictionary = Save.data.get("upgrades", {})
	return 1 if int(upgrades.get("armor", 0)) > 0 else 0


func add_coins(n: int = 1) -> void:
	if n <= 0:
		return
	run_coins += n
	Save.data["coins"] = int(Save.data["coins"]) + n
	Save.data["stats"]["coins_total"] = int(Save.data["stats"].get("coins_total", 0)) + n
	coins_changed.emit(int(Save.data["coins"]))
	Audio.sfx("coin", 1.0 + randf() * 0.08)


func add_crystals(n: int = 1) -> void:
	run_crystals += n
	Save.data["crystals"] = int(Save.data["crystals"]) + n
	Save.data["stats"]["crystals_total"] = int(Save.data["stats"].get("crystals_total", 0)) + n
	crystals_changed.emit(int(Save.data["crystals"]))
	Audio.sfx("crystal")


func add_secret() -> void:
	if run_secret:
		return
	run_secret = true
	Save.data["stats"]["secrets"] = int(Save.data["stats"].get("secrets", 0)) + 1
	Save.add_stat("symbols")
	run_symbols += 1
	toast.emit("Zbulim sekret! +1 simbol", Color("#ffd76a"))
	Audio.sfx("secret")


func add_page() -> void:
	run_pages += 1
	Save.add_stat("pages")
	toast.emit("Faqe e diturit të lashtë", Color("#bfe9ff"))
	Audio.sfx("secret", 1.2)


func add_memory() -> void:
	Save.add_stat("memories")
	toast.emit("Fragment kujtimi u gjet", Color("#ffb8d0"))
	Audio.sfx("crystal", 0.8)


func add_animal() -> void:
	Save.add_stat("animals")
	toast.emit("Një mik i vogël të besoi", Color("#c9d86a"))
	Audio.sfx("heal", 1.3)


func add_quest_item(item_name: String, q: Dictionary) -> void:
	var qid := str(q.get("id", ""))
	run_quest_counts[qid] = int(run_quest_counts.get(qid, 0)) + 1
	var state := Save.quest_state(qid)
	if str(state.get("state", "new")) == "active":
		Save.set_quest(qid, "active", int(run_quest_counts[qid]))
	toast.emit("Gjeta: %s (%d/%d)" % [item_name, int(run_quest_counts[qid]), int(q.get("need", 1))], Color("#ffd76a"))
	Audio.sfx("quest", 1.15)


func quest_count(qid: String) -> int:
	return int(run_quest_counts.get(qid, 0))


func talk_to_quest(q: Dictionary) -> Array:
	var qid := str(q.get("id", ""))
	var state := Save.quest_state(qid)
	var need := int(q.get("need", 1))
	var lines: Array = []
	if str(state.get("state", "new")) == "new":
		Save.set_quest(qid, "active", quest_count(qid))
		lines.append({"speaker": str(q.get("npc", "Npc")), "portrait": _quest_portrait(qid), "text": str(q.get("intro", ""))})
		lines.append({"speaker": "Elara", "portrait": "elara_neutral", "text": "Do ta gjej. Të premtoj."})
		Audio.sfx("quest")
		return lines
	if quest_count(qid) >= need or int(state.get("count", 0)) >= need:
		Save.set_quest(qid, "done", need)
		Save.add_stat("quests_done")
		Save.add_coins(int(q.get("reward", 0)))
		var reward_item := str(q.get("reward_item", ""))
		if reward_item != "":
			Save.add_item(reward_item)
		lines.append({"speaker": str(q.get("npc", "Npc")), "portrait": _quest_portrait(qid), "text": str(q.get("done", ""))})
		lines.append({"speaker": "Elara", "portrait": "elara_happy", "text": "Faleminderit! Do ta mbaj me krenari."})
		toast.emit("Mision i përfunduar! +%d monedha" % int(q.get("reward", 0)), Color("#ffd76a"))
		Audio.sfx("achievement")
		_check_achievements()
		return lines
	var n := maxi(quest_count(qid), int(state.get("count", 0)))
	lines.append({"speaker": str(q.get("npc", "Npc")), "portrait": _quest_portrait(qid),
		"text": str(q.get("progress", "")).replace("{n}", str(n)).replace("{need}", str(need))})
	return lines


func _quest_portrait(qid: String) -> String:
	var map := {"karotat": "elder", "macja": "villager_b", "letra": "elder",
		"familja": "elder", "kopshti": "hermit", "dhelpra": "villager_c",
		"dritat": "villager_a", "kujtimi": "ghost"}
	return str(map.get(qid, "elder"))


func set_checkpoint(pos: Vector2) -> void:
	checkpoint_pos = pos
	checkpoint_active = true
	last_safe_pos = pos
	Save.save_game()
	toast.emit("Pikë kontrolli u aktivizua", Color("#9fd8ff"))


func safe_position(pos: Vector2) -> void:
	if not checkpoint_active:
		last_safe_pos = pos


func take_damage(amount: int, source: Vector2 = Vector2.ZERO) -> void:
	if not run_active or health <= 0:
		return
	var dmg := maxi(1, amount - armor())
	health = maxi(0, health - dmg)
	run_damage += dmg
	health_changed.emit(health, max_health())
	Audio.sfx("hurt", 1.0, 0.9)
	if health <= 0:
		die()


func die() -> void:
	if not run_active:
		return
	Save.add_stat("deaths")
	Save.save_game()
	Audio.sfx("game_over")
	player_died.emit()


func respawn() -> void:
	health = max_health()
	magic = magic_max()
	health_changed.emit(health, max_health())
	magic_changed.emit(magic, magic_max())


func heal(n: int) -> void:
	health = mini(max_health(), health + n)
	health_changed.emit(health, max_health())
	Audio.sfx("heal")


func restore_magic(n: float) -> void:
	magic = minf(magic_max(), magic + n)
	magic_changed.emit(magic, magic_max())
	Audio.sfx("heal", 1.2)


func spend_magic(cost: float) -> bool:
	if magic < cost:
		toast.emit("Magjia nuk mjafton", Color("#9fd8ff"))
		return false
	magic -= cost
	magic_changed.emit(magic, magic_max())
	return true


func register_kill(kind: String = "melee") -> void:
	run_kills += 1
	if kind == "magic":
		Save.data["stats"]["magic_kills"] = int(Save.data["stats"].get("magic_kills", 0)) + 1
	elif kind == "stomp":
		Save.data["stats"]["stomp_kills"] = int(Save.data["stats"].get("stomp_kills", 0)) + 1


func start_boss(id: String, hp: int) -> void:
	boss_active = true
	boss_defeated = false
	boss_name = Data.boss_name(id)
	boss_hp = hp
	boss_hp_max = hp
	boss_started.emit(boss_name, hp, hp)


func update_boss(current: int) -> void:
	boss_hp = maxi(0, current)
	boss_health_changed.emit(boss_name, boss_hp, boss_hp_max)


func finish_boss() -> void:
	boss_active = false
	boss_defeated = true
	Save.add_stat("bosses_done")
	if current_level_id == 50:
		Save.add_stat("kucedra_done")
	Save.save_game()
	boss_ended.emit()
	_check_achievements()


func finish_level() -> void:
	if not run_active:
		return
	run_active = false
	dialogue_active = false
	var perfect := run_damage == 0
	var result := {
		"level": current_level_id,
		"coins": run_coins,
		"crystals": run_crystals,
		"secret": run_secret,
		"pages": run_pages,
		"time": run_time,
		"damage": run_damage,
		"perfect": perfect,
		"kills": run_kills,
		"postgame": bool(level_data.get("postgame", false)),
	}
	Save.add_stat("levels_done")
	if perfect:
		Save.add_stat("perfect_levels")
	if current_level_id >= 51:
		Save.complete_postgame(current_level_id, result)
	else:
		Save.complete_level(current_level_id, result)
	Save.save_game()
	_check_achievements()
	level_finished.emit(result)


func _check_achievements() -> void:
	var newly := Save.check_achievements()
	for a in newly:
		achievement_unlocked.emit(a)
		toast.emit("Arritje: " + str(a.get("name", "")), Color("#ffd76a"))
		Audio.sfx("achievement")


func buy_item(item_id: String) -> bool:
	var item: Dictionary = Data.item_by_id.get(item_id, {})
	if item.is_empty():
		return false
	var cat := str(item.get("cat", ""))
	var price := int(item.get("price", 0))
	var owned := Save.has_item(item_id)
	if cat == "upgrade":
		var upgrades: Dictionary = Save.data.get("upgrades", {})
		var key := str(item.get("upgrade", ""))
		var count := int(upgrades.get(key, 0))
		var cap := 3 if key == "heart" else 1
		if count >= cap:
			return false
	elif cat == "consumable":
		pass
	elif owned:
		return false
	if not Save.spend_coins(price):
		toast.emit("Nuk ke mjaft monedha", Color("#ff8a6a"))
		Audio.sfx("select", 0.7)
		return false
	if cat == "upgrade":
		var upgrades2: Dictionary = Save.data.get("upgrades", {})
		var key2 := str(item.get("upgrade", ""))
		upgrades2[key2] = int(upgrades2.get(key2, 0)) + 1
		Save.data["upgrades"] = upgrades2
	elif cat == "consumable":
		var cons: Dictionary = Save.data.get("consumables", {})
		cons[item_id] = int(cons.get(item_id, 0)) + 1
		Save.data["consumables"] = cons
	else:
		Save.add_item(item_id)
	Save.save_game()
	coins_changed.emit(int(Save.data["coins"]))
	toast.emit("Bleva: " + str(item.get("name", item_id)), Color("#c9d86a"))
	Audio.sfx("buy")
	return true


func consumable_count(id: String) -> int:
	return int(Save.data.get("consumables", {}).get(id, 0))


func use_consumable(id: String) -> bool:
	if consumable_count(id) <= 0:
		return false
	var item: Dictionary = Data.item_by_id.get(id, {})
	var cons: Dictionary = Save.data.get("consumables", {})
	cons[id] = int(cons[id]) - 1
	Save.data["consumables"] = cons
	if int(item.get("heal", 0)) > 0:
		heal(int(item["heal"]))
	if int(item.get("magic", 0)) > 0:
		restore_magic(float(item["magic"]))
	Save.save_game()
	return true


func equip_item(item: Dictionary) -> void:
	var cat := str(item.get("cat", ""))
	if cat == "outfit":
		Save.equip("outfit", str(item["id"]))
	elif cat == "hat":
		Save.equip("hat", str(item["id"]))
	elif cat == "staff":
		Save.equip("staff", str(item["id"]))
	elif cat == "hair_style":
		Save.equip("hair_style", str(item["id"]))
	elif cat == "hair_color":
		Save.equip("hair_color", str(item["id"]))
	Audio.sfx("select")


func equipped_item(category: String) -> Dictionary:
	var id := str(Save.data["equipped"].get(category, ""))
	if id == "":
		return {}
	return Data.item_by_id.get(id, {})


func equipped_outfit_color() -> Color:
	var item := equipped_item("outfit")
	if item.is_empty():
		return Color("#5b9e6a")
	return Data.item_color(item)


func equipped_hair_color() -> Color:
	var item := equipped_item("hair_color")
	if item.is_empty():
		return Color("#8a5433")
	return Data.item_color(item)


func equipped_hair_texture() -> String:
	var item := equipped_item("hair_style")
	var style := str(item.get("style", "bob"))
	return "res://assets/characters/hair_%s.png" % style


func equipped_hat_texture() -> String:
	var item := equipped_item("hat")
	if item.is_empty():
		return ""
	var style := str(item.get("style", ""))
	if style == "":
		return ""
	return "res://assets/characters/hat_%s.png" % style


func equipped_staff_texture() -> String:
	var item := equipped_item("staff")
	var style := str(item.get("style", "starter"))
	return "res://assets/characters/staff_%s.png" % style


func equipped_staff_color() -> Color:
	var item := equipped_item("staff")
	if item.is_empty():
		return Color("#7fe6e6")
	return Data.item_color(item)


func current_world_id() -> int:
	if current_level_id >= 51:
		return 11
	return int((current_level_id - 1) / 5) + 1


func progress_summary() -> String:
	var done: int = Save.data["completed"].size()
	var total := 50
	return "Niveli %d/50  •  %d monedha  •  %d kristale  •  %d/%d nivele" % [
		mini(int(Save.data.get("unlocked_level", 1)), 50),
		int(Save.data["coins"]), int(Save.data["crystals"]), done, total]


func format_time(t: float) -> String:
	var m := int(t) / 60
	var s := int(t) % 60
	return "%02d:%02d" % [m, s]
