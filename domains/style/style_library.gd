# StyleLibrary - resolves a style name to a Style. Built-ins cover aspect presets (for
# Shorts/Reels) and post shaders (anaglyph/bw/crt); override via universes/<u>/styles/<id>.tres.
class_name StyleLibrary
extends RefCounted

const UNIVERSES_DIR := "res://universes"

# name -> [resolution, shader, outline px (optional, 3D only), outline colour (optional)]
const BUILTIN := {
	"wide":     [Vector2i(1280, 720),  ""],
	"vertical": [Vector2i(1080, 1920), ""],   # 9:16 — Shorts / Reels / TikTok
	"square":   [Vector2i(1080, 1080), ""],   # 1:1
	"anaglyph": [Vector2i(0, 0),       "anaglyph"],
	"bw":       [Vector2i(0, 0),       "bw"],
	"crt":      [Vector2i(0, 0),       "crt"],
	"ink":      [Vector2i(0, 0),       "",       2.5],   # outlines only
	"toon":     [Vector2i(0, 0),       "toon",   2.5],   # cel bands + ink
	"chalk":    [Vector2i(0, 0),       "toon",   2.5, Color(0.92, 0.9, 0.82, 1)],   # toon + light lines for night
	"silent":   [Vector2i(0, 0),       "silent", 0.0],   # silent film print
	"noir":     [Vector2i(0, 0),       "noir",   0.0],
}

static func get_style(name: String) -> Style:
	if name == "":
		return null
	var path := _tres_path(name)
	if path != "":
		return load(path)
	if BUILTIN.has(name):
		var p: Array = BUILTIN[name]
		var s := Style.new()
		s.id = name
		s.resolution = p[0]
		s.shader = p[1]
		if p.size() > 2:
			s.outline = p[2]
		if p.size() > 3:
			s.outline_color = p[3]
		return s
	push_warning("Unknown style '%s', ignoring" % name)
	return null

static func _tres_path(name: String) -> String:
	var universes := DirAccess.open(UNIVERSES_DIR)
	if universes == null:
		return ""
	universes.list_dir_begin()
	var u := universes.get_next()
	while u != "":
		if universes.current_is_dir() and not u.begins_with("."):
			var candidate := UNIVERSES_DIR.path_join(u).path_join("styles").path_join(name + ".tres")
			if FileAccess.file_exists(candidate):
				universes.list_dir_end()
				return candidate
		u = universes.get_next()
	universes.list_dir_end()
	return ""
