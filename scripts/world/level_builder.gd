class_name LevelBuilder
extends Node2D
## Procedurally builds every one of the 50 levels from the design data,
## using the original tilesets, props and sprite sheets.

const PlayerScene := preload("res://scenes/player/player.tscn")
const EnemyScene := preload("res://scenes/enemies/enemy.tscn")
const BossScene := preload("res://scenes/bosses/boss.tscn")
const PickupScene := preload("res://scenes/world/pickup.tscn")
const CheckpointScene := preload("res://scenes/world/checkpoint.tscn")
const PortalScene := preload("res://scenes/world/portal.tscn")
const ChestScene := preload("res://scenes/world/chest.tscn")
const NpcScene := preload("res://scenes/world/npc.tscn")
const SignScene := preload("res://scenes/world/sign.tscn")
const MovingPlatformScene := preload("res://scenes/world/moving_platform.tscn")

const GROUND_ROW := 14
const TILE := 16

var level: Dictionary = {}
var theme := "forest"
var palette: Dictionary = {}
var rng := RandomNumberGenerator.new()
var total := 140
var tilemap: TileMapLayer
var spawn_point := Vector2(112, 224)
var portal
var boss
var boss_arena_start := 0
var moving_platforms: Array = []

var runs: Array = []
var gaps: Array = []
var platforms: Array = []
var used_spawn_x: Array = []


func build(level_data: Dictionary) -> void:
	level = level_data
	theme = str(level.get("theme", "forest"))
	palette = Data.palette(theme)
	total = int(level.get("length", 140))
	rng.seed = int(hash("motrat-%d" % int(level.get("id", 1))))
	_build_tileset()
	_generate_ground()
	_draw_ground()
	_generate_platforms()
	_draw_platforms()
	_add_props()
	_add_entities()
	spawn_point = Vector2(7 * TILE, GROUND_ROW * TILE)


func _build_tileset() -> void:
	tilemap = TileMapLayer.new()
	tilemap.z_index = -1
	tilemap.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var ts := TileSet.new()
	ts.tile_size = Vector2i(TILE, TILE)
	var src := TileSetAtlasSource.new()
	src.texture = load("res://assets/tilesets/%s.png" % theme)
	src.texture_region_size = Vector2i(TILE, TILE)
	var cols: int = maxi(1, int(src.texture.get_width() / TILE))
	var rows: int = maxi(1, int(src.texture.get_height() / TILE))
	for i in range(cols * rows):
		src.create_tile(Vector2i(i % cols, i / cols))
	ts.add_source(src, 0)
	tilemap.tile_set = ts
	add_child(tilemap)


func _generate_ground() -> void:
	runs.clear()
	gaps.clear()
	var x := 0
	var first := true
	while x < total:
		var w := 0
		if first:
			w = 14
			first = false
		elif total - x < 50:
			w = total - x
		else:
			w = rng.randi_range(7, 15)
		if x + w > total:
			w = total - x
		runs.append({"x": x, "w": w})
		x += w
		if x >= total:
			break
		var gap := rng.randi_range(2, 4 if int(level.get("world", 1)) >= 4 else 3)
		if total - (x + gap) < 44:
			gap = 0
		if gap > 0:
			gaps.append({"x": x, "w": gap})
			x += gap


func _draw_ground() -> void:
	for run in runs:
		var rx := int(run["x"])
		var rw := int(run["w"])
		for x in range(rx, rx + rw):
			var top := 0 if rng.randf() < 0.78 else 1
			tilemap.set_cell(Vector2i(x, GROUND_ROW), 0, Vector2i(top, 0))
			tilemap.set_cell(Vector2i(x, GROUND_ROW + 1), 0, Vector2i(2 + (x % 2), 0))
			tilemap.set_cell(Vector2i(x, GROUND_ROW + 2), 0, Vector2i(2 + ((x + 1) % 2), 0))
			if rng.randf() < 0.32:
				tilemap.set_cell(Vector2i(x, GROUND_ROW - 1), 0, Vector2i(rng.randi_range(0, 7), 2))
		_add_static_rect(Rect2(rx * TILE, GROUND_ROW * TILE, rw * TILE, 3 * TILE))
		if rng.randf() < 0.55 and rx > 20 and rx + rw < total - 46:
			_add_spikes(rx + rng.randi_range(2, maxi(2, rw - 3)))
	for gap in gaps:
		var gx := int(gap["x"])
		var gw := int(gap["w"])
		var lava := theme in ["castle", "desert"]
		for x in range(gx, gx + gw):
			tilemap.set_cell(Vector2i(x, GROUND_ROW + 1), 0, Vector2i(3 if lava else 1, 1))
			tilemap.set_cell(Vector2i(x, GROUND_ROW + 2), 0, Vector2i(4 if lava else 2, 1))
		_add_hazard_area(Rect2(gx * TILE, (GROUND_ROW + 1) * TILE, gw * TILE, 2 * TILE))


func _add_spikes(tile_x: int) -> void:
	for i in range(2):
		tilemap.set_cell(Vector2i(tile_x + i, GROUND_ROW - 1), 0, Vector2i(0, 1))
	_add_hazard_area(Rect2(tile_x * TILE, (GROUND_ROW - 1) * TILE + 6, 2 * TILE, 10))


func _generate_platforms() -> void:
	platforms.clear()
	for i in range(runs.size()):
		if i == 0:
			continue
		var run: Dictionary = runs[i]
		var rx := int(run["x"])
		var rw := int(run["w"])
		if rw < 5 or rx + rw > total - 46:
			continue
		if rng.randf() < 0.58:
			var row := rng.randi_range(9, 12)
			var w := rng.randi_range(3, 5)
			var x := rx + rng.randi_range(1, maxi(1, rw - w - 1))
			platforms.append({"x": x, "y": row, "w": w})
	# Secret staircase: two reachable ledges and a chest.
	var secret_tile := _ground_x_at(int(total * 0.54))
	if secret_tile < 0:
		secret_tile = int(total * 0.54)
	var sx := clampi(secret_tile - 2, 18, total - 50)
	platforms.append({"x": sx, "y": 11, "w": 5})
	platforms.append({"x": sx + 3, "y": 8, "w": 5})
	platforms.append({"x": sx - 2, "y": 6, "w": 4, "secret": true})
	# A couple of extra high perches for crystals.
	if runs.size() > 1:
		for i in range(2):
			var run2: Dictionary = runs[rng.randi_range(1, runs.size() - 1)]
			var px := int(run2["x"]) + rng.randi_range(1, maxi(1, int(run2["w"]) - 4))
			platforms.append({"x": px, "y": rng.randi_range(9, 11), "w": 3})


func _draw_platforms() -> void:
	for p in platforms:
		var x := int(p["x"])
		var y := int(p["y"])
		var w := int(p["w"])
		for i in range(w):
			tilemap.set_cell(Vector2i(x + i, y), 0, Vector2i(6, 0))
		_add_static_rect(Rect2(x * TILE, y * TILE, w * TILE, 6))
	if theme in ["snow", "storm", "crystal", "ancient"]:
		_add_moving_platforms()


func _add_moving_platforms() -> void:
	if runs.size() < 2:
		return
	var spots := 1 if theme == "crystal" else 2
	for i in range(spots):
		var run: Dictionary = runs[rng.randi_range(1, maxi(1, runs.size() - 2))]
		var x := int(run["x"]) + rng.randi_range(1, maxi(1, int(run["w"]) - 5))
		var p := MovingPlatformScene.instantiate()
		p.width = 48.0
		p.axis = Vector2.RIGHT if i % 2 == 0 else Vector2.DOWN
		p.distance = 42.0 if i % 2 == 0 else 28.0
		p.speed = 0.7 + i * 0.15
		p.phase = rng.randf() * TAU
		p.theme = theme
		p.position = Vector2(x * TILE, (11 if i % 2 == 0 else 9) * TILE)
		add_child(p)
		moving_platforms.append(p)


func _add_static_rect(rect: Rect2) -> void:
	var body := StaticBody2D.new()
	body.collision_layer = 1
	body.collision_mask = 0
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = rect.position + rect.size * 0.5
	body.add_child(col)
	add_child(body)


func _add_hazard_area(rect: Rect2) -> void:
	var area := Area2D.new()
	area.collision_layer = 16
	area.collision_mask = 2
	area.monitorable = false
	var shape := RectangleShape2D.new()
	shape.size = rect.size
	var col := CollisionShape2D.new()
	col.shape = shape
	col.position = rect.position + rect.size * 0.5
	area.add_child(col)
	area.body_entered.connect(_on_hazard_entered)
	add_child(area)


func _on_hazard_entered(body: Node) -> void:
	if body.has_method("hazard_hit"):
		body.hazard_hit()


func _add_props() -> void:
	# The ruined family house frames the opening level.
	if int(level.get("id", 0)) == 1:
		_add_prop("res://assets/props/common/house.png", 1, 0, 0)
	var folder := "res://assets/props/%s/" % theme
	var prop_names := ["tree0.png", "tree1.png", "bush.png", "crystal.png", "statue.png", "grave.png", "torch.png"]
	for run in runs:
		var rx := int(run["x"])
		var rw := int(run["w"])
		var count := maxi(1, int(rw / 9))
		for i in range(count):
			var tx := rx + rng.randi_range(1, maxi(1, rw - 2))
			var prop_name: String = prop_names[rng.randi_range(0, prop_names.size() - 1)]
			var path := folder + prop_name
			if not ResourceLoader.exists(path):
				continue
			_add_prop(path, tx, rng.randi_range(0, 1), -2)


func _add_prop(path: String, tile_x: int, variant: int, z: int) -> void:
	var tex: Texture2D = load(path)
	if tex == null:
		return
	var s := Sprite2D.new()
	s.texture = tex
	s.centered = false
	s.position = Vector2(tile_x * TILE, GROUND_ROW * TILE - tex.get_height())
	s.z_index = z
	s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if variant == 1:
		s.flip_h = true
	add_child(s)


func _add_entities() -> void:
	var mid := int(total * 0.45)
	var cx := _ground_x_at(mid)
	_add_checkpoint(cx)
	_add_portal_and_boss()
	_add_npcs()
	_add_collectibles()
	_add_enemies()
	_add_animals()
	_add_signs()
	_add_chests()


func _add_checkpoint(tile_x: int) -> void:
	var cp := CheckpointScene.instantiate()
	cp.position = Vector2(tile_x * TILE, GROUND_ROW * TILE)
	add_child(cp)


func _add_portal_and_boss() -> void:
	var portal_x := total - 5
	portal = PortalScene.instantiate()
	portal.position = Vector2(portal_x * TILE, GROUND_ROW * TILE)
	add_child(portal)
	if level.get("boss", null) != null:
		portal.locked = true
		boss_arena_start = (total - 40) * TILE
		boss = BossScene.instantiate()
		boss.boss_id = str(level["boss"])
		boss.minion_ids = level.get("enemies", [])
		boss.arena_left = (total - 42) * TILE
		boss.arena_right = (total - 4) * TILE
		boss.position = Vector2((total - 14) * TILE, GROUND_ROW * TILE)
		add_child(boss)


func _add_npcs() -> void:
	var q: Dictionary = Data.quest_for_level(int(level.get("id", 1)))
	var used := {}
	if not q.is_empty():
		var qx := _ground_x_at(int(total * 0.34))
		var npc := NpcScene.instantiate()
		npc.kind = "quest"
		npc.npc_name = str(q.get("npc", "Fshatar"))
		npc.quest = q
		npc.level_id = int(level.get("id", 1))
		npc.sprite_path = _quest_npc_sprite(str(q.get("id", "")))
		npc.portrait_name = _quest_portrait(str(q.get("id", "")))
		npc.position = Vector2(qx * TILE, GROUND_ROW * TILE)
		add_child(npc)
		used[qx] = true
	var shop := Data.shop_for_level(int(level.get("id", 1)))
	if not shop.is_empty():
		var sx := _ground_x_at(int(total * 0.62))
		var npc2 := NpcScene.instantiate()
		npc2.kind = "shop"
		npc2.npc_name = str(shop.get("name", "Tregtar"))
		npc2.level_id = int(level.get("id", 1))
		npc2.sprite_path = "res://assets/npcs/merchant.png"
		npc2.portrait_name = "merchant"
		npc2.position = Vector2(sx * TILE, GROUND_ROW * TILE)
		add_child(npc2)
		used[sx] = true
	if q.is_empty() and shop.is_empty() and rng.randf() < 0.5:
		var keys := ["nona", "bariu", "mesuesja", "plaku", "kopshtari", "gjuetari", "fanorja", "shpirti"]
		var key: String = keys[rng.randi_range(0, keys.size() - 1)]
		var data: Dictionary = Data.story.get("npcs", {}).get(key, {})
		if not data.is_empty():
			var lx := _ground_x_at(int(total * 0.5))
			var npc3 := NpcScene.instantiate()
			npc3.kind = "lore"
			npc3.npc_name = str(data.get("name", "Udhëtar"))
			npc3.portrait_name = str(data.get("portrait", "villager_a"))
			npc3.lines = data.get("lines", [])
			npc3.sprite_path = "res://assets/npcs/%s.png" % str(data.get("portrait", "villager_a"))
			if not ResourceLoader.exists(npc3.sprite_path):
				npc3.sprite_path = "res://assets/npcs/villager_a.png"
			npc3.position = Vector2(lx * TILE, GROUND_ROW * TILE)
			add_child(npc3)


func _quest_npc_sprite(qid: String) -> String:
	match qid:
		"karotat": return "res://assets/npcs/elder.png"
		"macja": return "res://assets/npcs/villager_b.png"
		"letra": return "res://assets/npcs/elder.png"
		"familja": return "res://assets/npcs/elder.png"
		"kopshti": return "res://assets/npcs/hermit.png"
		"dhelpra": return "res://assets/npcs/villager_c.png"
		"dritat": return "res://assets/npcs/villager_a.png"
		"kujtimi": return "res://assets/npcs/ghost.png"
	return "res://assets/npcs/villager_a.png"


func _quest_portrait(qid: String) -> String:
	match qid:
		"macja": return "villager_b"
		"dhelpra": return "villager_c"
		"dritat": return "villager_a"
		"kopshti": return "hermit"
		"kujtimi": return "ghost"
	return "elder"


func _add_collectibles() -> void:
	var spots: Array = []
	for run in runs:
		var rx := int(run["x"])
		var rw := int(run["w"])
		for x in range(rx + 2, rx + rw - 1, 4):
			spots.append(Vector2(x * TILE, GROUND_ROW * TILE - 22))
	for gap in gaps:
		var gx := int(gap["x"])
		var gw := int(gap["w"])
		for i in range(3):
			var t := float(i + 1) / 4.0
			spots.append(Vector2((gx + t * gw) * TILE, GROUND_ROW * TILE - 38 - sin(t * PI) * 16))
	for p in platforms:
		var px := int(p["x"])
		var py := int(p["y"])
		var pw := int(p["w"])
		for i in range(1, pw):
			spots.append(Vector2((px + i) * TILE, py * TILE - 20))
	spots.shuffle()
	var coin_count := int(level.get("coins", 40))
	for i in range(mini(coin_count, spots.size())):
		var pos: Vector2 = spots[i]
		_add_pickup("coin", pos, {"amount": 1})
	# Crystals on high, out-of-the-way perches.
	var high: Array = []
	for p in platforms:
		if int(p["y"]) <= 11:
			high.append(p)
	high.shuffle()
	for i in range(mini(3, high.size())):
		var p: Dictionary = high[i]
		var x := (int(p["x"]) + int(p["w"]) / 2) * TILE
		_add_pickup("crystal", Vector2(x, int(p["y"]) * TILE - 22), {})
	# Secret chest, page and a heart.
	var secret_platform := {}
	for p in platforms:
		if p.has("secret"):
			secret_platform = p
			break
	if not secret_platform.is_empty():
		var sx := (int(secret_platform["x"]) + int(secret_platform["w"]) / 2) * TILE
		var sy := int(secret_platform["y"]) * TILE
		var chest := ChestScene.instantiate()
		chest.secret = true
		chest.reward = 30
		chest.position = Vector2(sx, sy)
		add_child(chest)
		if int(level.get("id", 0)) in [4, 9, 14, 19, 24, 29, 34, 39, 44, 49]:
			_add_pickup("page", Vector2(sx + 18, sy - 20), {})
		_add_pickup("heart", Vector2(sx - 18, sy - 20), {})
	# Quest items.
	var q: Dictionary = Data.quest_for_level(int(level.get("id", 1)))
	if not q.is_empty() and Save.quest_state(str(q["id"])).get("state", "new") != "done":
		var need := int(q.get("need", 1))
		var qspots := _quest_spots(need)
		for i in range(qspots.size()):
			_add_pickup("quest", qspots[i], {"item_name": str(q.get("item_name", "objekt")), "quest": q})


func _quest_spots(count: int) -> Array:
	var out: Array = []
	var tries := 0
	while out.size() < count and tries < 120:
		tries += 1
		var tx := rng.randi_range(18, total - 8)
		var x := _ground_x_at(tx)
		if x < 0:
			continue
		var pos := Vector2(x * TILE + rng.randf_range(-10, 10), GROUND_ROW * TILE - 22)
		var ok := true
		for o in out:
			if o.distance_to(pos) < 64:
				ok = false
		if ok:
			out.append(pos)
	return out


func _add_enemies() -> void:
	var ids: Array = level.get("enemies", [])
	if ids.is_empty():
		return
	var count := int(level.get("enemy_count", 6))
	var placed := 0
	var tries := 0
	while placed < count and tries < 200:
		tries += 1
		var tx := rng.randi_range(22, maxi(23, total - 20))
		if tx > total - 46 and level.get("boss", null) != null:
			continue
		var x := _ground_x_at(tx)
		if x < 0:
			continue
		var id: String = str(ids[rng.randi_range(0, ids.size() - 1)])
		var meta: Dictionary = Data.enemies.get(id, {})
		var behavior := str(meta.get("behavior", "walker"))
		var y := GROUND_ROW * TILE
		if behavior == "flyer":
			y = rng.randi_range(8, 11) * TILE
		var pos := Vector2(x * TILE + rng.randf_range(-6, 6), y)
		var ok := true
		for ux in used_spawn_x:
			if absf(float(ux) - pos.x) < 54:
				ok = false
		if not ok:
			continue
		used_spawn_x.append(pos.x)
		var e := EnemyScene.instantiate()
		e.enemy_id = id
		e.position = pos
		add_child(e)
		placed += 1


func _add_animals() -> void:
	var animals := [
		{"name": "Bretkosa", "id": "bretkosa", "portrait": "elara_happy"},
		{"name": "Korbi", "id": "korbi", "portrait": "elara_neutral"},
		{"name": "Bleta", "id": "bleta", "portrait": "elara_happy"},
	]
	for i in range(2):
		var a: Dictionary = animals[rng.randi_range(0, animals.size() - 1)]
		var tx := rng.randi_range(16, total - 12)
		var x := _ground_x_at(tx)
		if x < 0:
			continue
		var npc := NpcScene.instantiate()
		npc.kind = "animal"
		npc.animal = true
		npc.npc_name = str(a["name"])
		npc.portrait_name = str(a["portrait"])
		npc.sprite_path = Data.enemy_texture(str(a["id"]))
		npc.position = Vector2(x * TILE, GROUND_ROW * TILE)
		add_child(npc)


func _add_signs() -> void:
	if int(level.get("id", 1)) == 1:
		var tutorial: Array = Data.story.get("tutorial", [])
		for i in range(mini(3, tutorial.size())):
			var sign := SignScene.instantiate()
			sign.title = "Kontrollat"
			sign.text = str(tutorial[i])
			sign.position = Vector2((5 + i * 13) * TILE, GROUND_ROW * TILE)
			add_child(sign)
	elif int(level.get("id", 1)) % 5 == 1:
		var sign2 := SignScene.instantiate()
		sign2.title = "Udhëtari"
		sign2.text = Data.level_story(int(level.get("id", 1)), "intro")
		sign2.position = Vector2(16 * TILE, GROUND_ROW * TILE)
		add_child(sign2)


func _add_chests() -> void:
	for i in range(2):
		var tx := rng.randi_range(20, total - 20)
		var x := _ground_x_at(tx)
		if x < 0:
			continue
		var chest := ChestScene.instantiate()
		chest.secret = false
		chest.reward = rng.randi_range(12, 24)
		chest.position = Vector2(x * TILE, GROUND_ROW * TILE)
		add_child(chest)


func _add_pickup(kind: String, pos: Vector2, extra: Dictionary) -> void:
	var p := PickupScene.instantiate()
	p.kind = kind
	p.amount = int(extra.get("amount", 1))
	p.item_name = str(extra.get("item_name", ""))
	p.quest_data = extra.get("quest", {})
	p.position = pos
	add_child(p)


func _ground_x_at(tile_x: int) -> int:
	var tx := clampi(tile_x, 0, total - 1)
	for run in runs:
		var rx := int(run["x"])
		var rw := int(run["w"])
		if tx >= rx and tx < rx + rw:
			return tx
	# nearest run edge
	var best := -1
	var best_dist := 99999
	for run in runs:
		var rx2 := int(run["x"])
		var rw2 := int(run["w"])
		var d := 0
		if tx < rx2:
			d = rx2 - tx
		elif tx >= rx2 + rw2:
			d = tx - (rx2 + rw2 - 1)
		else:
			d = 0
		if d < best_dist:
			best_dist = d
			best = clampi(tx, rx2 + 1, rx2 + rw2 - 2)
	return best
