# ShowPack - a show's look and defaults, kept in a folder outside the repo (docs/plan-studio.md
# §4 slice 4). An episode names it in its frontmatter:
#     show: ../pack            (relative to the episode, absolute, or a folder under $VIDS_PACKS)
# The folder holds pack.md, whose frontmatter has:
#   - look:     name, logo (a file in the pack), accent, deep, highlight, panel (colours)
#   - segments: intro, outro (files in the pack, spliced around the episode; `{{title}}` in them
#               becomes the episode's title), intro_portrait: false (skip the intro in vertical)
#   - defaults: any episode frontmatter key (stage, set, cast, language, voices, captions, …);
#               the episode's own value wins
# plus optional media/ (feed files, logo, sounds) and characters/ (CharacterData .tres) folders.
# An episode can say `intro: off` or `outro: off`. The look becomes a [cue: dress …] and a
# [bug: …] at the top of the first scene. Composition is plain text, before parsing, so the
# rest of the pipeline sees an ordinary episode.
class_name ShowPack
extends RefCounted

const LOOK_KEYS := ["name", "logo", "accent", "deep", "highlight", "panel", "intro", "outro",
	"intro_portrait", "outro_portrait", "bug"]

## {text, dir} — the episode with the pack applied, and the pack folder ("" if none).
static func compose(text: String, base_dir: String) -> Dictionary:
	var fm := _front(text)
	if not fm.has("show"):
		return {"text": text, "dir": ""}
	var dir := find(_unquote(fm.show), base_dir)
	if dir == "":
		push_warning("Show pack '%s' not found (relative to the episode, absolute, or under $VIDS_PACKS)" % fm.show)
		return {"text": text, "dir": ""}
	var pack_text := FileAccess.get_file_as_string(dir.path_join("pack.md"))
	var pack := _front(pack_text)
	var lines := text.split("\n")
	var end := _front_end(lines)
	# defaults the episode doesn't set
	var extra := []
	for k in pack:
		if not k in LOOK_KEYS and not fm.has(k):
			extra.append("%s: %s" % [k, pack[k]])
	var head := lines.slice(0, end)
	head.append_array(extra)
	var body := "\n".join(lines.slice(end))   # starts with the closing ---
	var title := _unquote(fm.get("title", pack.get("name", "")))
	var portrait := _portrait()
	var intro := _segment(dir, pack, "intro", fm, portrait, title)
	var outro := _segment(dir, pack, "outro", fm, portrait, title)
	var closing := body.substr(0, body.find("\n") + 1) if body.find("\n") != -1 else body + "\n"
	var rest := body.substr(closing.length())
	var composed := closing + (intro + "\n" if intro != "" else "") + rest.strip_edges(false, true) + "\n"
	if outro != "":
		composed += "\n" + outro + "\n"
	composed = _insert_look(composed, dir, pack)
	return {"text": "\n".join(head) + "\n" + composed, "dir": dir}

## The pack folder for `name`, or "".
static func find(name: String, base_dir: String) -> String:
	var tries := []
	if name.is_absolute_path():
		tries.append(name)
	else:
		tries.append(base_dir.path_join(name))
		for root in OS.get_environment("VIDS_PACKS").split(":", false):
			tries.append(root.path_join(name))
	for t in tries:
		var d: String = str(t).simplify_path()
		if FileAccess.file_exists(d.path_join("pack.md")):
			return d
	return ""

static func _segment(dir: String, pack: Dictionary, key: String, fm: Dictionary, portrait: bool, title: String) -> String:
	if not pack.has(key) or _unquote(fm.get(key, "")).to_lower() == "off":
		return ""
	if portrait and _unquote(pack.get(key + "_portrait", "true")).to_lower() == "false":
		return ""
	var path := dir.path_join(_unquote(pack[key]))
	if not FileAccess.file_exists(path):
		push_warning("Show pack: %s file not found: %s" % [key, path])
		return ""
	var t := FileAccess.get_file_as_string(path)
	var l := t.split("\n")
	if l.size() > 0 and l[0].strip_edges() == "---":   # a segment file may have its own frontmatter
		t = "\n".join(l.slice(_front_end(l) + 1))
	return t.replace("{{title}}", title).strip_edges()

## Put the dress and bug cues right after the first scene heading.
static func _insert_look(body: String, dir: String, pack: Dictionary) -> String:
	var parts := []
	for k in ["name", "accent", "deep", "highlight", "panel"]:
		if pack.has(k):
			parts.append('%s="%s"' % [k, _unquote(pack[k])])
	var logo := ""
	if pack.has("logo"):
		logo = dir.path_join(_unquote(pack.logo))
		parts.append('logo="%s"' % logo)
	var cues := "[cue: dress %s]" % " ".join(parts)
	var bug := _unquote(pack.get("bug", ""))
	if bug == "logo" and logo != "":
		cues += '\n[bug: "%s"]' % logo
	elif bug != "" and bug != "off":
		cues += '\n[bug: "%s"]' % bug
	var lines := body.split("\n")
	for i in range(1, lines.size()):   # line 0 is the closing ---
		if lines[i].begins_with("## "):
			lines.insert(i + 1, cues)
			return "\n".join(lines)
	return body

static func _portrait() -> bool:
	var w := float(ProjectSettings.get_setting("display/window/size/viewport_width", 1280))
	var h := float(ProjectSettings.get_setting("display/window/size/viewport_height", 720))
	return h > 0.0 and w / h < 0.9

## Frontmatter as raw key -> value strings (values unparsed).
static func _front(text: String) -> Dictionary:
	var out := {}
	var lines := text.split("\n")
	if lines.is_empty() or lines[0].strip_edges() != "---":
		return out
	for i in range(1, lines.size()):
		var line := lines[i]
		if line.strip_edges() == "---":
			break
		if line.begins_with("#") or line.begins_with(" ") or line.begins_with("\t"):
			continue
		var c := line.find(":")
		if c > 0:
			out[line.substr(0, c).strip_edges()] = line.substr(c + 1).strip_edges()
	return out

## Index of the closing --- line (or 0 when there's no frontmatter).
static func _front_end(lines: PackedStringArray) -> int:
	if lines.is_empty() or lines[0].strip_edges() != "---":
		return 0
	for i in range(1, lines.size()):
		if lines[i].strip_edges() == "---":
			return i
	return 0

static func _unquote(s: String) -> String:
	s = s.strip_edges()
	if s.length() >= 2 and ((s.begins_with('"') and s.ends_with('"')) or (s.begins_with("'") and s.ends_with("'"))):
		return s.substr(1, s.length() - 2)
	return s
