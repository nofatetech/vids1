# Credits - who and what made an episode, gathered from what it actually uses, with licenses.
#
# Groups (docs/plan-media-library.md §7):
#   story    frontmatter based_on / based_on_url / author / license / remix_of / credits extras
#   cast     each speaking role: character, universe, voice model(s) and the voice's license
#   visuals  the set's license notes (LICENSE.txt files, assets.json entries), the 3D actor rigs,
#            per-character art notes (universes/<u>/LICENSES/<id>.md), slides (media/LICENSES/)
#   sound    the sfx / music / ambience names used (procedural for now: ours)
#
# Outputs, all from one build:
#   card_lines()  the rendered end card / roll (EndCredits draws it)
#   write(base)   <base>.credits.json   machine-readable, the link graph (sources, cast, lineage)
#                 <base>.jsonld         schema.org VideoObject for web pages (isBasedOn, citation)
#                 <base>.description.txt  ready-to-paste share text: logline, chapters, credits
#                 <base>.ffmeta         MP4 tags + chapters, muxed in by render.sh, then deleted
# Everything is derived from files in the repo: same episode, same credits.
class_name Credits
extends RefCounted

const TOOL_URL := "https://github.com/nofatetech/vids1"
const SCHEMA := "vids1.credits/1"

## Known Piper voices: training-data license (tools/piper_voice.py checks the MODEL_CARD on
## install and saves it beside the model; that file is read when a voice isn't listed here).
const VOICE_LICENSES := {
	"ljspeech": "Public domain",
	"joe": "CC0",
	"norman": "Public domain",
	"john": "Public domain",
	"alba": "CC BY 4.0",
	"claude": "Apache-2.0",        # es_MX-claude-high
	"daniela": "CC BY-SA 4.0",     # es_AR-daniela-high
	"ryan": "CC BY-NC-SA 4.0",
	"hfc_male": "CC BY-NC-SA 4.0",
	"hfc_female": "CC BY-NC-SA 4.0",
	"lessac": "Blizzard 2013 (research only)",
}

## Kokoro-82M (hexgrad): weights and voice packs are Apache-2.0.
const KOKORO_LICENSE := "Apache-2.0"

var title := ""
var episode := ""
var language := ""
var stage := ""
var set_id := ""
var story := {}        # based_on, based_on_url, author, license, remix_of, description, tags
var extras := {}       # frontmatter credits: { Label: text }
var cast := []         # {role, id, name, universe, voices: [{model, license, commercial}]}
var sources := []      # {kind, id, credit, author, license, url, commercial}
var sounds := {}       # "sfx"/"music"/"ambience" -> [names]
var media := []        # slide names used
var notices := []      # human-readable warnings (non-commercial parts, missing notes)
var script_sha256 := ""

# --- build ---

static func build(script: EpisodeScript, path: String, stage_name: String, set_name: String,
		fallback_lang: String) -> Credits:
	var c := Credits.new()
	c.title = script.title
	c.episode = script.episode
	c.language = script.language if script.language != "" else (fallback_lang if fallback_lang != "" else "en")
	c.stage = stage_name
	c.set_id = set_name
	c.script_sha256 = FileAccess.get_sha256(path) if path != "" else ""
	for k in ["based_on", "based_on_url", "author", "license", "remix_of", "description"]:
		if str(script.get(k)) != "":
			c.story[k] = str(script.get(k))
	if not script.tags.is_empty():
		c.story["tags"] = script.tags.duplicate()
	c.extras = script.credits.duplicate()
	c._gather_cast(script, fallback_lang)
	if stage_name == "3d":
		c._gather_rigs()
		if set_name != "":
			c._gather_set(set_name)
	c._gather_events(script)
	c._check_commercial()
	return c

## The voice model a line is spoken with (the Director's rule: the episode's `voices:` for the
## line's role or cast id, else the character's voice for the line's language).
static func voice_model(script: EpisodeScript, beat: Dictionary, data: CharacterData, fallback_lang: String) -> String:
	var acting: Dictionary = beat.get("acting", {})
	if acting.has("voice"):   # a line's own {voice: …}
		return str(acting.voice)
	for key in [str(beat.get("role", "")), str(beat.get("speaker", ""))]:
		if key != "" and script.voices.has(key):
			return str(script.voices[key])
	return data.voice_for(line_language(script, beat, data, fallback_lang))

static func line_language(script: EpisodeScript, beat: Dictionary, data: CharacterData, fallback_lang: String) -> String:
	if str(beat.get("lang", "")) != "":
		return str(beat.lang)
	if data.language != "":
		return data.language
	if script.language != "":
		return script.language
	return fallback_lang if fallback_lang != "" else "en"

static func voice_license(model: String) -> String:
	model = Acting.base_voice(model)   # a recipe's license is its base voice's
	if Tts.is_kokoro(model):
		return KOKORO_LICENSE
	var parts := model.split("-")
	var key := parts[1] if parts.size() >= 3 else model
	if VOICE_LICENSES.has(key):
		return VOICE_LICENSES[key]
	var card := Tts.model_card_path(model)
	if FileAccess.file_exists(card):
		var lic := license_in(FileAccess.get_file_as_string(card))
		if lic != "":
			return lic
	return "unknown"

func _gather_cast(script: EpisodeScript, fallback_lang: String) -> void:
	var order := []
	var roles := {}
	var models := {}
	var datas := {}
	for b in script.beats:
		if b.get("type") != "say":
			continue
		var id := str(b.speaker)
		if not datas.has(id):
			order.append(id)
			roles[id] = str(b.get("role", id))
			var ch := CastRegistry.create(id)
			datas[id] = (ch.data if ch and ch.data else CharacterData.new())
			if ch:
				ch.free()
			models[id] = []
		var m := voice_model(script, b, datas[id], fallback_lang)
		if m != "" and not m in models[id]:
			models[id].append(m)
	for id in order:
		var data: CharacterData = datas[id]
		var universe := CastRegistry.universe_of(id)
		var voices := []
		for m in models[id]:
			var lic := voice_license(m)
			voices.append({"model": m, "license": lic, "commercial": commercial(lic)})
		cast.append({"role": roles[id], "id": id, "name": data.display_name if data.display_name != "Character" else id.capitalize(),
			"universe": universe, "voices": voices})
		if universe != "":
			var note := "res://universes/%s/LICENSES/%s.md" % [universe, id]
			if FileAccess.file_exists(note):
				_add_note("character", id, note)

func _gather_rigs() -> void:
	for dir in _subdirs("res://actors"):
		for f in ["LICENSE.txt", "LICENSE.md"]:
			if FileAccess.file_exists(dir.path_join(f)):
				_add_note("rig", dir.get_file(), dir.path_join(f))

## A set's notes: committed LICENSE files anywhere under it, plus its assets.json entries
## (fetched assets; their copied LICENSE.txt under fetched/ would repeat them).
func _gather_set(name: String) -> void:
	var root := "res://sets/" + name
	var manifest := root.path_join("assets.json")
	if FileAccess.file_exists(manifest):
		var m: Variant = JSON.parse_string(FileAccess.get_file_as_string(manifest))
		if m is Dictionary:
			for a in m.get("assets", []):
				var credit := str(a.get("credit", a.get("id", "")))
				var lic := str(a.get("license", ""))
				_add({"kind": "set", "id": str(a.get("id", "")), "credit": credit, "author": author_in(credit),
					"license": lic, "url": str(a.get("source", "")), "commercial": commercial(lic)})
	_walk_notes(root)

func _walk_notes(dir: String) -> void:
	for f in ["LICENSE.txt", "LICENSE.md"]:
		if FileAccess.file_exists(dir.path_join(f)):
			_add_note("set", dir.get_file(), dir.path_join(f))
	for sub in _subdirs(dir):
		if sub.get_file() != "fetched":
			_walk_notes(sub)

func _gather_events(script: EpisodeScript) -> void:
	var evs := []
	for b in script.beats:
		evs.append(b)
		evs.append_array(b.get("directives", []))
	for e in evs:
		var t := str(e.get("type"))
		var n := str(e.get("name", ""))
		if n == "" or e.get("action", "start") == "stop":
			continue
		if t in ["sfx", "music", "ambience"]:
			if not sounds.has(t):
				sounds[t] = []
			if not n in sounds[t]:
				sounds[t].append(n)
		elif t == "media" and not n in media:
			media.append(n)
			var note := "res://media/LICENSES/%s.md" % n.get_file().get_basename()
			if FileAccess.file_exists(note):
				_add_note("media", n, note)
			elif MediaLibrary.resolve(n).kind != "missing":
				notices.append("Slide '%s' has no license note (media/LICENSES/%s.md)" % [n, n.get_file().get_basename()])
	if not sound_files().is_empty() and extras.is_empty():
		notices.append("Sound file(s) %s: credit the creator in the frontmatter, credits: { Music: ... }" % ", ".join(sound_files()))

func _check_commercial() -> void:
	for c in cast:
		for v in c.voices:
			if not v.commercial:
				notices.append(("Voice %s (%s): license unknown; run tools/piper_voice.py %s to save its MODEL_CARD" % [v.model, c.name, v.model]) if v.license == "unknown"
					else ("Voice %s (%s) is %s: not for client or business videos" % [v.model, c.name, v.license]))
	for s in sources:
		if not s.commercial:
			notices.append("%s (%s) is %s: not for client or business videos" % [s.credit, s.kind, s.license])

## Is a license fine for commercial use? Unknown counts as no (check before client work).
func commercial_ok() -> bool:
	for c in cast:
		for v in c.voices:
			if not v.commercial:
				return false
	for s in sources:
		if not s.commercial:
			return false
	return true

static func commercial(lic: String) -> bool:
	var l := lic.to_lower()
	if l == "" or l.begins_with("unknown") or "-nc" in l or "noncommercial" in l or "non-commercial" in l \
			or "research" in l or "blizzard" in l:
		return false
	return true

# --- license notes ---

## A LICENSE note: first line is the credit ("X by Author, CC0 ..."), then optional
## "License:" and "Source:" lines; a URL anywhere stands in for the source.
func _add_note(kind: String, id: String, path: String) -> void:
	var text := FileAccess.get_file_as_string(path)
	var lines := Array(text.split("\n")).map(func(l): return str(l).strip_edges()).filter(func(l): return l != "" and not l.begins_with("#"))
	if lines.is_empty():
		return
	var credit: String = lines[0].trim_prefix(id + ":").strip_edges().trim_suffix(".")
	# "dining_table by Poly Haven, CC0 1.0 (public domain)" -> "dining_table by Poly Haven"
	credit = RegEx.create_from_string("(?i)[,;]?\\s*(CC[ -]?(0|BY)\\b.*|\\(?public domain\\)?)$").sub(credit, "").strip_edges()
	var url := ""
	for l in lines:
		if l.to_lower().begins_with("source:"):
			url = l.substr(7).strip_edges()
		elif url == "" and l.begins_with("http"):
			url = l
	var lic := license_in(text)
	_add({"kind": kind, "id": id, "credit": credit, "author": author_in(credit),
		"license": lic, "url": url, "commercial": commercial(lic)})

func _add(s: Dictionary) -> void:
	for o in sources:
		if o.credit == s.credit:
			return
	sources.append(s)

## The license named in a note, normalized ("CC0", "CC BY 4.0", "Public domain", …), or "".
static func license_in(text: String) -> String:
	var re := RegEx.create_from_string("(?i)\\bCC[ -]?(BY(?:-NC)?(?:-SA|-ND)?|0)(?:[ -]?(\\d\\.\\d))?")
	var m := re.search(text)
	if m:
		var kind := m.get_string(1).to_upper()
		return "CC0" if kind == "0" else ("CC %s%s" % [kind, (" " + m.get_string(2)) if m.get_string(2) != "" else ""])
	var l := text.to_lower()
	if "public domain" in l:
		return "Public domain"
	if "research" in l or "blizzard" in l:
		return "Research only"
	return ""

## "Car Kit by Kenney (www.kenney.nl)" -> "Kenney"; "dining_table by Poly Haven, CC0" -> "Poly Haven".
static func author_in(credit: String) -> String:
	var i := credit.rfind(" by ")
	if i == -1:
		return ""
	var a := credit.substr(i + 4)
	for stop in [",", "(", ".", ";", " - "]:
		var j := a.find(stop)
		if j > 0:
			a = a.substr(0, j)
	return a.strip_edges()

static func _subdirs(dir: String) -> Array:
	var out := []
	var d := DirAccess.open(dir)
	if d == null:
		return out
	for s in d.get_directories():
		if not s.begins_with("."):
			out.append(dir.path_join(s))
	return out

# --- views ---

## Visual sources grouped by author and license: "Poly Haven (CC0)", "Kenney (CC0)".
func visual_groups() -> Array:
	var out := []
	for s in sources:
		var who: String = s.author if s.author != "" else s.credit
		var g := "%s (%s)" % [who, s.license if s.license != "" else "license unknown"]
		if not g in out:
			out.append(g)
	return out

func sound_line() -> String:
	var names := []
	for k in ["music", "ambience", "sfx"]:
		for n in sounds.get(k, []):
			if str(n).get_extension() == "":   # files are credited by the episode's credits: line
				names.append(n)
	return "" if names.is_empty() else "procedural, made by Vids1 (%s)" % ", ".join(names)

## Sound files the episode plays (a real track, "[music: groove.mp3]"): not ours, so the
## episode must credit them in `credits:`.
func sound_files() -> Array:
	var out := []
	for k in ["music", "ambience", "sfx"]:
		for n in sounds.get(k, []):
			if str(n).get_extension() != "":
				out.append(n)
	return out

## Lines for the end card / roll: [kind, text]; kind is "title", "head", "line" or "foot".
func card_lines() -> Array:
	var out := [["title", title if title != "" else episode]]
	if story.has("based_on"):
		out.append(["line", "Based on " + story.based_on])
	if story.has("author"):
		out.append(["line", "Written by " + story.author])
	if not cast.is_empty():
		out.append(["head", "Cast"])
		for c in cast:
			var vs := []
			for v in c.voices:
				vs.append("%s, %s" % [v.model, v.license if v.license != "unknown" else "license unknown"])
			out.append(["line", "%s  ·  voice %s" % [c.name, "; ".join(vs) if not vs.is_empty() else "tone"]])
	var vis := visual_groups()
	if not vis.is_empty():
		out.append(["head", "Sets, models & art"])
		out.append(["line", " · ".join(vis)])
	if sound_line() != "":
		out.append(["head", "Sound"])
		out.append(["line", sound_line()])
	for k in extras:
		out.append(["head", str(k)])
		out.append(["line", str(extras[k])])
	if story.has("license"):
		out.append(["line", "This video: " + story.license])
	out.append(["foot", "Made with Vids1  ·  " + TOOL_URL.trim_prefix("https://")])
	return out

## Which TTS engines spoke this episode, e.g. "Kokoro TTS, Piper TTS".
func _tts_engines() -> String:
	var names := []
	for c in cast:
		for v in c.voices:
			var n := "Kokoro TTS" if Tts.is_kokoro(Acting.base_voice(str(v.model))) else "Piper TTS"
			if not n in names:
				names.append(n)
	names.sort()
	return ", ".join(names)

func to_dict(chapters: Array = [], duration := 0.0) -> Dictionary:
	var d := {
		"schema": SCHEMA, "episode": episode, "title": title, "language": language, "stage": stage,
		"set": set_id, "story": story, "credits": extras, "cast": cast, "sources": sources,
		"sounds": sounds, "media": media, "commercial_use": commercial_ok(), "notices": notices,
		"made_with": {"tool": "Vids1", "url": TOOL_URL, "engine": "Godot Engine", "voices": _tts_engines()},
		"script_sha256": script_sha256,
	}
	if duration > 0.0:
		d["duration"] = snappedf(duration, 0.01)
		d["chapters"] = chapters
	return d

## schema.org VideoObject: lets a web page say what the video is based on and what it cites.
func to_jsonld(chapters: Array = [], duration := 0.0) -> Dictionary:
	var d := {"@context": "https://schema.org", "@type": "VideoObject", "name": title,
		"inLanguage": language, "isAccessibleForFree": true,
		"description": story.get("description", ""),
		"character": cast.map(func(c): return {"@type": "Person", "name": c.name}),
		"citation": sources.map(func(s): return {"@type": "CreativeWork", "name": s.credit,
			"author": s.author, "license": s.license, "url": s.url}),
		"contributor": {"@type": "SoftwareApplication", "name": "Vids1", "url": TOOL_URL}}
	if story.has("based_on"):
		d["isBasedOn"] = {"@type": "CreativeWork", "name": story.based_on, "url": story.get("based_on_url", "")}
	if story.has("author"):
		d["creator"] = {"@type": "Person", "name": story.author}
	if story.has("license"):
		d["license"] = story.license
	if story.has("tags"):
		d["keywords"] = ", ".join(story.tags)
	if duration > 0.0:
		d["duration"] = "PT%dS" % roundi(duration)
		d["hasPart"] = chapters.map(func(c): return {"@type": "Clip", "name": c.title,
			"startOffset": roundi(c.start), "endOffset": roundi(c.end)})
	return d

## Share text for a video page or post: logline, chapters, credits, tool link, hashtags.
func description(chapters: Array = []) -> String:
	var out := PackedStringArray([title])
	if story.has("description"):
		out.append(story.description)
	if story.has("based_on"):
		out.append("Based on " + story.based_on + ((" " + story.based_on_url) if story.has("based_on_url") else ""))
	if _youtube_chapters_ok(chapters):
		out.append("")
		out.append("Chapters")
		for c in chapters:
			out.append("%s %s" % [timestamp(c.start), c.title])
	out.append("")
	out.append("Credits")
	for c in cast:
		out.append("%s: voice %s" % [c.name, ", ".join(c.voices.map(func(v): return "%s (%s)" % [v.model, v.license])) if not c.voices.is_empty() else "tone"])
	for s in sources:
		out.append("%s (%s)%s" % [s.credit, s.license if s.license != "" else "license unknown", (" " + s.url) if s.url != "" else ""])
	if sound_line() != "":
		out.append("Sound: " + sound_line())
	for k in extras:
		out.append("%s: %s" % [k, extras[k]])
	if story.has("license"):
		out.append("This video: " + story.license)
	out.append("")
	out.append("Made with Vids1, open source: " + TOOL_URL)
	var tags := PackedStringArray()
	for t in story.get("tags", []):
		tags.append("#" + str(t).replace(" ", ""))
	tags.append("#MadeWithVids1")
	out.append(" ".join(tags))
	return "\n".join(out) + "\n"

## YouTube shows chapters only when the first starts at 0:00, there are 3+, each 10 s or more.
static func _youtube_chapters_ok(chapters: Array) -> bool:
	if chapters.size() < 3 or float(chapters[0].start) > 0.5:
		return false
	for c in chapters:
		if float(c.end) - float(c.start) < 10.0:
			return false
	return true

static func timestamp(t: float) -> String:
	var s := int(t)
	return "%d:%02d:%02d" % [s / 3600, (s / 60) % 60, s % 60] if s >= 3600 else "%d:%02d" % [s / 60, s % 60]

## FFMETADATA1 for ffmpeg: container tags + chapters (render.sh muxes it into the MP4).
func ffmetadata(chapters: Array) -> String:
	var out := PackedStringArray([";FFMETADATA1"])
	var tags := {"title": title, "artist": story.get("author", "Vids1"), "show": episode,
		"comment": "Made with Vids1 " + TOOL_URL, "description": story.get("description", ""),
		"synopsis": description(chapters), "copyright": story.get("license", "")}
	for k in tags:
		if str(tags[k]) != "":
			out.append("%s=%s" % [k, _ffescape(str(tags[k]))])
	for c in chapters:
		out.append("[CHAPTER]")
		out.append("TIMEBASE=1/1000")
		out.append("START=%d" % roundi(c.start * 1000.0))
		out.append("END=%d" % roundi(c.end * 1000.0))
		out.append("title=" + _ffescape(str(c.title)))
	return "\n".join(out) + "\n"

static func _ffescape(s: String) -> String:
	for ch in ["\\", "=", ";", "#", "\n"]:
		s = s.replace(ch, "\\" + ch)
	return s

## Write every sidecar next to `base` (an absolute path without extension).
func write(base: String, chapters: Array = [], duration := 0.0) -> void:
	_save(base + ".credits.json", JSON.stringify(to_dict(chapters, duration), "  ", false))
	_save(base + ".jsonld", JSON.stringify(to_jsonld(chapters, duration), "  ", false))
	_save(base + ".description.txt", description(chapters))
	if duration > 0.0:
		_save(base + ".ffmeta", ffmetadata(chapters))

static func _save(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		Log.error("Credits: can't write %s" % path, "Credits")
		return
	f.store_string(text)
