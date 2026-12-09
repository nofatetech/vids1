# Acting - how a line is performed on local voices (Kokoro, Piper): the voice recipe
# (`@name`), the line's (emote) and its {overrides}, combined into one set of knobs the Tts
# and VoiceFx steps apply. Data lives in res://voices/ (recipes.json, emotes.json,
# pronounce.json) so acting is tuned without code. See docs/voices.md §6.
class_name Acting
extends RefCounted

const RECIPE := "@"
const FORMANTS := ["preserved", "shifted"]

static var _recipes: Dictionary = {}
static var _emotes: Dictionary = {}       # every name and alias (lowercase) -> preset
static var _pronounce: Dictionary = {}
static var _gestures: Array = []         # emotes that are stage directions, not voice
static var _loaded := false

## A voice name -> recipe: {voice, blend, style_gain, speed, pitch, formant, gain_db, fx}.
## `@name` reads voices/recipes.json; any other name is a plain voice with neutral knobs.
## voice is "" when a recipe is unknown.
static func recipe(model: String) -> Dictionary:
	_load()
	var r := {"voice": model, "blend": {}, "style_gain": 1.0, "speed": 1.0, "pitch": 1.0,
		"formant": "preserved", "gain_db": 0.0, "fx": []}
	if not model.begins_with(RECIPE):
		return r
	var d: Variant = _recipes.get(model.trim_prefix(RECIPE))
	if not d is Dictionary:
		r.voice = ""
		return r
	for k in r:
		if d.has(k):
			r[k] = d[k]
	r.voice = str(d.get("voice", ""))
	return r

static func has_recipe(model: String) -> bool:
	_load()
	return _recipes.has(model.trim_prefix(RECIPE))

## The engine voice under a name (`@kid_boy` -> `kokoro:am_puck`; others unchanged).
static func base_voice(model: String) -> String:
	return str(recipe(model).voice) if model.begins_with(RECIPE) else model

static func recipe_names() -> Array:
	_load()
	return _recipes.keys()

## The preset for an emote (by name or alias, case-insensitive), or {} if none.
static func emote(name: String) -> Dictionary:
	_load()
	return _emotes.get(name.strip_edges().to_lower(), {})

static func is_known_emote(name: String) -> bool:
	_load()
	return name.strip_edges() == "" or not emote(name).is_empty() or name.strip_edges().to_lower() in _gestures

## Everything that shapes a line, combined: recipe × emote × line overrides.
## Overrides ({speed: 0.9, pitch: 1.1, gain: -3, fx: phone+echo, style: 1.2, voice: @x}) win
## last and multiply/add like an emote. Returns the recipe's fields plus `end` (punctuation).
static func perform(model: String, emote_name: String, overrides: Dictionary = {}) -> Dictionary:
	var p := recipe(str(overrides.get("voice", model)))
	p["end"] = ""
	_apply(p, emote(emote_name))
	var o := {}
	for k in overrides:
		match k:
			"speed", "pitch": o[k] = float(overrides[k])
			"gain": o["gain_db"] = float(overrides[k])
			"style": o["style_gain"] = float(overrides[k])
			"fx": o["fx"] = str(overrides[k]).split("+", false)
			"end": o["end"] = str(overrides[k])
	_apply(p, o)
	return p

## The text the voice speaks: pronunciation respellings, then the emote's end punctuation.
## Captions keep the script's text.
static func speech_text(text: String, lang: String, p: Dictionary) -> String:
	var out := respell(text, lang)
	var end := str(p.get("end", ""))
	if end != "":
		var t := out.strip_edges()
		while t != "" and t[t.length() - 1] in ".!?…":
			t = t.substr(0, t.length() - 1)
		out = t + end
	return out

## Replace whole words from voices/pronounce.json ("all" + the language's table).
static func respell(text: String, lang: String) -> String:
	_load()
	var table := {}
	table.merge(_pronounce.get("all", {}))
	table.merge(_pronounce.get(lang.split("-")[0].split("_")[0], {}), true)
	var out := text
	for word in table:
		var re := RegEx.create_from_string("(?i)\\b" + _escape(str(word)) + "\\b")
		out = re.sub(out, str(table[word]), true)
	return out

## Problems in a performance for the prep check (unknown fx, bad formant).
static func problems(p: Dictionary) -> Array:
	var out := []
	for f in p.get("fx", []):
		if not VoiceFx.has(str(f)):
			out.append("unknown effect '%s' (known: %s)" % [f, ", ".join(VoiceFx.names())])
	if not str(p.get("formant", "preserved")) in FORMANTS:
		out.append("formant must be preserved or shifted, got '%s'" % p.formant)
	return out

# --- internals ---

static func _apply(p: Dictionary, e: Dictionary) -> void:
	if e.is_empty():
		return
	p.speed = float(p.speed) * float(e.get("speed", 1.0))
	p.pitch = float(p.pitch) * float(e.get("pitch", 1.0))
	p.style_gain = float(p.style_gain) * float(e.get("style_gain", 1.0))
	p.gain_db = float(p.gain_db) + float(e.get("gain_db", 0.0))
	var fx: Array = p.fx.duplicate()
	for f in e.get("fx", []):
		if not f in fx:
			fx.append(f)
	p.fx = fx
	if str(e.get("end", "")) != "":
		p.end = str(e.end)

static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	_recipes = _read("res://voices/recipes.json")
	_recipes.erase("_doc")
	_pronounce = _read("res://voices/pronounce.json")
	_pronounce.erase("_doc")
	var raw := _read("res://voices/emotes.json")
	raw.erase("_doc")
	for g in raw.get("_gestures", []):
		_gestures.append(str(g).to_lower())
	raw.erase("_gestures")
	for name in raw:
		var preset: Dictionary = raw[name]
		_emotes[str(name).to_lower()] = preset
		for a in preset.get("aliases", []):
			_emotes[str(a).to_lower()] = preset

static func _read(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not d is Dictionary:
		push_error("Acting: %s is not a JSON object" % path)
		return {}
	return d

static func _escape(s: String) -> String:
	var out := ""
	for ch in s:
		out += ("\\" + ch) if ch in ".^$*+?()[]{}|\\" else ch
	return out
