# FeedMedia - finds and loads what a studio surface shows ([feed:], docs/plan-studio.md §4).
# A name is looked up as an absolute path, next to the episode (and its media/ folder), then
# in res://media. Images load from anywhere (png, jpg, webp, svg). Godot plays only Ogg Theora,
# so any other video (mp4, webm, mov, gif) is transcoded once with ffmpeg into a cache keyed by
# the file's path, size and date; renders after the first reuse it.
extends RefCounted

const IMAGE_EXTS := ["png", "jpg", "jpeg", "webp", "svg"]
const VIDEO_EXTS := ["ogv", "mp4", "webm", "mov", "mkv", "gif", "m4v"]
const CACHE_DIR := "user://feed_cache"

## The full path of `name`, or "" if it isn't found. `dirs`: folders to look in first (the
## episode's, a show pack's), each also with its media/ subfolder; then res://media.
static func find(name: String, dirs: Array) -> String:
	if name == "":
		return ""
	var tries := []
	if name.begins_with("res://") or name.begins_with("user://") or name.is_absolute_path():
		tries.append(name)
	else:
		for d in dirs:
			if str(d) != "":
				tries.append(str(d).path_join(name))
				tries.append(str(d).path_join("media").path_join(name))
		tries.append("res://media".path_join(name))
	for t in tries:
		if t.begins_with("res://") and ResourceLoader.exists(t):
			return t
		if FileAccess.file_exists(t):
			return t
	return ""

static func kind_of(path: String) -> String:
	var ext := path.get_extension().to_lower()
	if ext in IMAGE_EXTS:
		return "image"
	if ext in VIDEO_EXTS:
		return "video"
	return ""

static func sound(path: String) -> AudioStream:
	match path.get_extension().to_lower():
		"ogg": return AudioStreamOggVorbis.load_from_file(path)
		"wav": return AudioStreamWAV.load_from_file(path)
		"mp3": return AudioStreamMP3.load_from_file(path)
	return null

static func image(path: String) -> Texture2D:
	if path.begins_with("res://") and ResourceLoader.exists(path):
		return load(path) as Texture2D
	var img := Image.load_from_file(path)
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)

## A Theora stream for `path`, transcoding first if needed. Null if ffmpeg fails.
static func video(path: String) -> VideoStream:
	var ogv := path
	if path.get_extension().to_lower() != "ogv":
		ogv = _transcode(path)
		if ogv == "":
			return null
	var s := VideoStreamTheora.new()
	s.file = ogv if ogv.begins_with("res://") else ProjectSettings.globalize_path(ogv)
	return s

static func _transcode(path: String) -> String:
	var src := ProjectSettings.globalize_path(path)
	var stamp := "%s|%d|%d" % [src, FileAccess.get_size(src) if FileAccess.file_exists(src) else 0,
		FileAccess.get_modified_time(src)]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(CACHE_DIR))
	var out := ProjectSettings.globalize_path(CACHE_DIR.path_join(stamp.md5_text() + ".ogv"))
	if FileAccess.file_exists(out):
		return out
	# Even dimensions, 30 fps, a silent track if the source has none is fine (Theora + Vorbis).
	var args := ["-y", "-loglevel", "error", "-i", src, "-vf", "scale=trunc(iw/2)*2:trunc(ih/2)*2,fps=30",
		"-c:v", "libtheora", "-q:v", "7", "-c:a", "libvorbis", "-q:a", "4", out]
	var log := []
	var code := OS.execute("ffmpeg", args, log, true)
	if code != 0 or not FileAccess.file_exists(out):
		Log.error("Feed: ffmpeg could not convert %s (%s)" % [src, "".join(log).strip_edges()], "Studio")
		return ""
	Log.info("Feed: converted %s -> %s" % [src.get_file(), out.get_file()], "Studio")
	return out
