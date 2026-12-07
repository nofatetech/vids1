# Tts - local, offline text-to-speech via Piper. Deterministic (same text+voice -> same
# audio), so renders stay reproducible. Outputs 16-bit mono PCM -> AudioStreamWAV, the same
# format Tone/ClipAmplitude use, so the mouth-flap lip-syncs to real speech for free.
#
# Setup (not committed - large binaries live outside the repo):
#   ~/Apps/piper/piper                      (binary, from rhasspy/piper releases)
#   ~/Apps/piper/voices/<model>.onnx(.json) (voice models, from rhasspy/piper-voices)
# Override the binary path with the VIDS_PIPER_BIN env var.
class_name Tts
extends RefCounted

const DEFAULT_RATE := 22050
const SENTENCE_SILENCE := 0.05   # s between sentences in one line (Piper's default 0.2 drags)
const TAIL := 0.06               # s kept after the last audible sample (trailing silence trimmed)
const SILENT := 300              # |sample| below this (16-bit) counts as silence

static func available() -> bool:
	return FileAccess.file_exists(_piper_bin())

static func has_voice(model: String) -> bool:
	return model != "" and FileAccess.file_exists(_model_path(model))

## Synthesize text in the given voice model. length_scale (>1 slower) and noise_scale
## (expressiveness, Piper default 0.667) come from the active mood. Returns a 16-bit mono
## AudioStreamWAV, or null if Piper/the voice is unavailable (caller falls back to Tone).
static func synth(text: String, model: String, length_scale := 1.0, noise_scale := 0.667) -> AudioStreamWAV:
	if not available() or not has_voice(model):
		return null
	var rate := _model_rate(model)
	var cache := _cache_path(text, model, length_scale, noise_scale)
	if not FileAccess.file_exists(cache):
		if not _run(text, model, cache, length_scale, noise_scale):
			return null
	return _wav_from_raw(cache, rate)

# --- internals ---

static func _piper_dir() -> String:
	return OS.get_environment("HOME") + "/Apps/piper"

static func _piper_bin() -> String:
	var env := OS.get_environment("VIDS_PIPER_BIN")
	return env if env != "" else _piper_dir() + "/piper"

static func _model_path(model: String) -> String:
	return _piper_dir() + "/voices/" + model + ".onnx"

## The voice's MODEL_CARD (training-data license), saved beside the model by tools/piper_voice.py.
static func model_card_path(model: String) -> String:
	return _model_path(model) + ".MODEL_CARD"

static func _cache_dir() -> String:
	var d := OS.get_user_data_dir() + "/tts_cache"
	DirAccess.make_dir_recursive_absolute(d)
	return d

static func _cache_path(text: String, model: String, length_scale: float, noise_scale: float) -> String:
	var key := "%s|%.3f|%.3f|%.3f|%s" % [model, length_scale, noise_scale, SENTENCE_SILENCE, text]
	return "%s/%s_%s.raw" % [_cache_dir(), model, key.sha256_text().substr(0, 16)]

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

static func _wav_from_raw(path: String, rate: int) -> AudioStreamWAV:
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
