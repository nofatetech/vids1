# Tts - local, offline text-to-speech. Two providers, picked by the voice name:
#   "kokoro:<voice>"  Kokoro (open weights, Apache-2.0): natural, the default for new characters
#   "<piper model>"   Piper (no prefix): small and fast, as before
# Each line is cached by provider + voice + delivery + text, so re-renders are free and
# reproducible. Output is 16-bit mono PCM -> AudioStreamWAV, the same format Tone/ClipAmplitude
# use, so the mouth-flap lip-syncs to real speech for free.
#
# Setup (not committed - large binaries live outside the repo):
#   Kokoro: tools/kokoro_tts.py install   -> ~/Apps/kokoro (venv + model; VIDS_KOKORO_DIR overrides)
#   Piper:  ~/Apps/piper/piper (binary, rhasspy/piper releases), voices via tools/piper_voice.py
#           (VIDS_PIPER_BIN overrides the binary path)
class_name Tts
extends RefCounted

const DEFAULT_RATE := 22050
const KOKORO := "kokoro:"
const KOKORO_RATE := 24000
const SENTENCE_SILENCE := 0.05   # s between sentences in one line (Piper's default 0.2 drags)
const TAIL := 0.06               # s kept after the last audible sample (trailing silence trimmed)
const SILENT := 300              # |sample| below this (16-bit) counts as silence

## The Kokoro server: one process per run, started on the first uncached line (model loads once).
static var _kokoro: Dictionary = {}
static var _kokoro_voices: Array = []

## Is any TTS installed? (Used for the "tts on/off" log line.)
static func available() -> bool:
	return piper_available() or kokoro_available()

static func piper_available() -> bool:
	return FileAccess.file_exists(_piper_bin())

static func kokoro_available() -> bool:
	return FileAccess.file_exists(_kokoro_dir() + "/venv/bin/python") \
		and FileAccess.file_exists(_kokoro_dir() + "/voices.txt")

static func is_kokoro(model: String) -> bool:
	return model.begins_with(KOKORO)

## Is this voice's provider installed?
static func provider_available(model: String) -> bool:
	return kokoro_available() if is_kokoro(model) else piper_available()

static func has_voice(model: String) -> bool:
	if model == "":
		return false
	if is_kokoro(model):
		return kokoro_available() and model.trim_prefix(KOKORO) in kokoro_voices()
	return FileAccess.file_exists(_model_path(model))

## Kokoro voice names installed here (tools/kokoro_tts.py install writes the list).
static func kokoro_voices() -> Array:
	if _kokoro_voices.is_empty() and kokoro_available():
		for v in FileAccess.get_file_as_string(_kokoro_dir() + "/voices.txt").split("\n", false):
			_kokoro_voices.append(v.strip_edges())
	return _kokoro_voices

## The command that installs a missing voice (for the prep check).
static func install_hint(model: String) -> String:
	if is_kokoro(model):
		return "tools/kokoro_tts.py install" if not kokoro_available() \
			else "pick one of: tools/kokoro_tts.py --list"
	return "tools/piper_voice.py " + model

## Synthesize text in the given voice. length_scale (>1 slower) and noise_scale
## (expressiveness, Piper default 0.667; Kokoro ignores it) come from the active mood. Returns a
## 16-bit mono AudioStreamWAV, or null if the provider/voice is unavailable (caller falls back to Tone).
static func synth(text: String, model: String, length_scale := 1.0, noise_scale := 0.667) -> AudioStreamWAV:
	var raw := synth_raw(text, model, length_scale, noise_scale)
	return wav_from_raw(raw.path, raw.rate) if not raw.is_empty() else null

## Like synth, but returns the cached raw clip {path, rate} (or {}), so VoiceFx can process it.
## style: {blend: {voice: weight}, style_gain: float} from a recipe/emote (Acting). Kokoro mixes
## voices and scales the style vector; Piper has no blend and reads style_gain as expressiveness.
static func synth_raw(text: String, model: String, length_scale := 1.0, noise_scale := 0.667, style := {}) -> Dictionary:
	if not has_voice(model):
		return {}
	var gain := float(style.get("style_gain", 1.0))
	if is_kokoro(model):
		var path := _kokoro_synth(text, model.trim_prefix(KOKORO), length_scale, style.get("blend", {}), gain)
		return {"path": path, "rate": KOKORO_RATE} if path != "" else {}
	if not piper_available():
		return {}
	var noise := clampf(noise_scale * gain, 0.0, 1.2)
	var cache := _cache_path(text, model, length_scale, noise)
	if not FileAccess.file_exists(cache):
		if not _run(text, model, cache, length_scale, noise):
			return {}
	return {"path": cache, "rate": _model_rate(model)}

# --- internals ---

static func _piper_dir() -> String:
	return OS.get_environment("HOME") + "/Apps/piper"

static func _piper_bin() -> String:
	var env := OS.get_environment("VIDS_PIPER_BIN")
	return env if env != "" else _piper_dir() + "/piper"

static func _model_path(model: String) -> String:
	return _piper_dir() + "/voices/" + model + ".onnx"

## The voice's MODEL_CARD (training-data license), saved beside the model by tools/piper_voice.py.
## (Piper only; Kokoro's license is known: see Credits.voice_license.)
static func model_card_path(model: String) -> String:
	return _model_path(model) + ".MODEL_CARD"

static func _cache_dir() -> String:
	var d := OS.get_user_data_dir() + "/tts_cache"
	DirAccess.make_dir_recursive_absolute(d)
	return d

static func _cache_path(text: String, model: String, length_scale: float, noise_scale: float) -> String:
	var key := "%s|%.3f|%.3f|%.3f|%s" % [model, length_scale, noise_scale, SENTENCE_SILENCE, text]
	var name := model.split("|")[0].replace(":", "_")   # readable prefix; the hash covers the rest
	return "%s/%s_%s.raw" % [_cache_dir(), name, key.sha256_text().substr(0, 16)]

# --- Kokoro ---

static func _kokoro_dir() -> String:
	var env := OS.get_environment("VIDS_KOKORO_DIR")
	return env if env != "" else OS.get_environment("HOME") + "/Apps/kokoro"

## Kokoro's speed range is 0.5-2.0; slower/faster than that is clamped.
static func _kokoro_synth(text: String, voice: String, length_scale: float, blend: Dictionary, style_gain: float) -> String:
	var speed := clampf(1.0 / maxf(length_scale, 0.1), 0.5, 2.0)
	var req := {"text": text, "voice": voice, "speed": speed}
	var tag := KOKORO + voice
	if not blend.is_empty():
		req["blend"] = blend
		tag += "|" + JSON.stringify(blend, "", true)
	if absf(style_gain - 1.0) > 0.001:
		req["style_gain"] = style_gain
		tag += "|g%.3f" % style_gain
	var cache := _cache_path(text, tag, length_scale, 0.0)
	if not FileAccess.file_exists(cache):
		req["out"] = cache
		var reply := _kokoro_request(req)
		if not reply.get("ok", false):
			push_error("kokoro failed for '%s': %s" % [voice, reply.get("error", "no reply")])
			return ""
	return cache

## One request to the Kokoro server (started on first use). Blocks until the line is written:
## fine, renders run on Movie Maker's fixed clock, so a slow line never shifts the timeline.
static func _kokoro_request(req: Dictionary) -> Dictionary:
	if _kokoro.is_empty() or not OS.is_process_running(int(_kokoro.pid)):
		var tool := ProjectSettings.globalize_path("res://tools/kokoro_tts.py")
		var py := _kokoro_dir() + "/venv/bin/python"
		# ONNX logs go to a file: an undrained stderr pipe could fill up and stall the server.
		var log_path := _cache_dir() + "/kokoro.log"
		var cmd := "VIDS_KOKORO_LOG='%s' exec '%s' -I '%s' serve" % [log_path, py, tool]
		_kokoro = OS.execute_with_pipe("bash", ["-c", cmd], true)
		if _kokoro.is_empty():
			return {"ok": false, "error": "could not start " + tool}
		Log.info("Kokoro voice server started (first line loads the model)", "Tts")
	var io: FileAccess = _kokoro.stdio
	io.store_line(JSON.stringify(req))
	io.flush()
	var line := io.get_line()
	var data: Variant = JSON.parse_string(line)
	return data if data is Dictionary else {"ok": false, "error": "bad reply: " + line}

static func _model_rate(model: String) -> int:
	var jpath := _model_path(model) + ".json"
	if FileAccess.file_exists(jpath):
		var data: Variant = JSON.parse_string(FileAccess.get_file_as_string(jpath))
		if data is Dictionary and data.has("audio") and data.audio.has("sample_rate"):
			return int(data.audio.sample_rate)
	return DEFAULT_RATE

static func _run(text: String, model: String, out_raw: String, length_scale: float, noise_scale: float) -> bool:
	var infile := _cache_dir() + "/_in.txt"
	var f := FileAccess.open(infile, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(text)
	f.close()
	# cd into the piper dir so it resolves its libs ($ORIGIN rpath) and espeak-ng-data.
	var cmd := "cd '%s' && ./piper -m '%s' --length_scale %.3f --noise_scale %.3f --sentence_silence %.3f --output-raw < '%s' > '%s'" % [
		_piper_dir(), _model_path(model), length_scale, noise_scale, SENTENCE_SILENCE, infile, out_raw]
	var output := []
	var code := OS.execute("bash", ["-lc", cmd], output, true)
	if code != 0:
		push_error("piper failed (%d): %s" % [code, "\n".join(output)])
		return false
	return FileAccess.file_exists(out_raw)

static func wav_from_raw(path: String, rate: int) -> AudioStreamWAV:
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.stereo = false
	wav.data = _trim_tail(FileAccess.get_file_as_bytes(path), rate)
	return wav

## Drop trailing silence (Piper pads the end), keeping a short natural tail, so the next line
## doesn't wait on dead air. Dialogue is the clock: this tightens every exchange.
static func _trim_tail(pcm: PackedByteArray, rate: int) -> PackedByteArray:
	var n := pcm.size() / 2
	var last := n - 1
	while last > 0 and absi(pcm.decode_s16(last * 2)) < SILENT:
		last -= 1
	var keep := mini(n, last + 1 + int(TAIL * rate))
	return pcm.slice(0, keep * 2)
