class_name SpriteFramesFactory
extends RefCounted
## Builds AnimatedSprite2D frame sets from the generated sprite sheets.


static func from_character(path: String, animations: Array, frame_w: int = 24, frame_h: int = 32) -> SpriteFrames:
	var anims: Dictionary = {}
	for a in animations:
		anims[str(a["name"])] = {
			"start": int(a["start"]), "count": int(a["count"]),
			"fps": float(a["fps"]), "loop": bool(a["loop"]),
		}
	return from_meta(path, frame_w, frame_h, anims)


static func from_meta(path: String, frame_w: int, frame_h: int, anims: Dictionary) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if not ResourceLoader.exists(path):
		return frames
	var tex: Texture2D = load(path)
	var cols := maxi(1, int(tex.get_width() / frame_w))
	for name in anims.keys():
		var raw: Variant = anims[name]
		var start := 0
		var count := 1
		var fps := 8.0
		var loop := true
		if raw is Dictionary:
			var info: Dictionary = raw
			start = int(info.get("start", 0))
			count = int(info.get("count", 1))
			fps = float(info.get("fps", 8))
			loop = bool(info.get("loop", true))
		elif raw is Array:
			var arr: Array = raw
			if arr.size() > 0:
				start = int(arr[0])
			if arr.size() > 1:
				count = int(arr[1])
			if arr.size() > 2:
				fps = float(arr[2])
		if count <= 0:
			count = 1
		if frames.has_animation(name):
			frames.remove_animation(name)
		frames.add_animation(name)
		frames.set_animation_speed(name, fps)
		frames.set_animation_loop(name, loop)
		for i in range(count):
			var index := start + i
			var at := AtlasTexture.new()
			at.atlas = tex
			at.region = Rect2((index % cols) * frame_w, (index / cols) * frame_h, frame_w, frame_h)
			frames.add_frame(name, at)
	if frames.has_animation("default") and frames.get_frame_count("default") == 0:
		frames.remove_animation("default")
	return frames


static func from_enemy_meta(path: String, meta: Dictionary) -> SpriteFrames:
	return from_meta(path, int(meta.get("frame_w", 32)), int(meta.get("frame_h", 32)), meta.get("anims", {}))


static func from_boss_meta(path: String, meta: Dictionary) -> SpriteFrames:
	return from_meta(path, int(meta.get("frame_w", 48)), int(meta.get("frame_h", 56)), meta.get("anims", {}))


static func hair_material(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/hair_tint.gdshader")
	m.set_shader_parameter("target", color)
	m.set_shader_parameter("shade", color.darkened(0.35))
	m.set_shader_parameter("highlight", color.lightened(0.22))
	return m


static func outfit_material(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/outfit_tint.gdshader")
	m.set_shader_parameter("target", color)
	m.set_shader_parameter("shade", color.darkened(0.32))
	m.set_shader_parameter("highlight", color.lightened(0.28))
	return m


static func staff_material(color: Color) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://assets/shaders/staff_tint.gdshader")
	m.set_shader_parameter("target", color)
	m.set_shader_parameter("glow", color.lightened(0.45))
	return m
