# VoiceFx - post-processing for a spoken clip (any engine): pitch (rubberband, speed kept),
# named effects and gain, via ffmpeg on the raw 16-bit mono PCM. Cached next to the TTS
# cache by input + chain, so a re-render runs nothing. Without ffmpeg the clip plays dry.
# Effects are listed in docs/voices.md §6.
class_name VoiceFx
extends RefCounted

## name -> ffmpeg filter chain
const EFFECTS := {
	"phone": "highpass=f=300,lowpass=f=3400,acompressor=threshold=0.1:ratio=4",
	"radio": "highpass=f=450,lowpass=f=2800,acompressor=threshold=0.08:ratio=8,volume=2dB",
	"whisper": "afftfilt=real='hypot(re,im)*cos((random(0)*2-1)*PI)':imag='hypot(re,im)*sin((random(1)*2-1)*PI)':win_size=512:overlap=0.75,highpass=f=400",
	"muffled": "lowpass=f=1200",
	"echo": "aecho=0.8:0.7:60:0.35",
	"hall": "aecho=0.8:0.6:90|180:0.35|0.2",
	"robot": "afftfilt=real='hypot(re,im)':imag='0':win_size=512:overlap=0.75",
	"tremble": "vibrato=f=6:d=0.25",
	"tremble_light": "vibrato=f=5:d=0.1",
}

static var _ffmpeg := -1   # -1 unknown, 0 missing, 1 present

static func has(name: String) -> bool:
	return EFFECTS.has(name)

static func names() -> Array:
	return EFFECTS.keys()

static func available() -> bool:
	if _ffmpeg == -1:
		_ffmpeg = 1 if OS.execute("bash", ["-c", "command -v ffmpeg"], [], false) == 0 else 0
	return _ffmpeg == 1

## Does this performance need any processing?
static func needed(p: Dictionary) -> bool:
	return absf(float(p.get("pitch", 1.0)) - 1.0) > 0.001 or absf(float(p.get("gain_db", 0.0))) > 0.01 \
		or not (p.get("fx", []) as Array).is_empty()

## The ffmpeg -af chain for a performance ("" = nothing to do).
static func chain(p: Dictionary) -> String:
	var parts := []
	var pitch := float(p.get("pitch", 1.0))
	if absf(pitch - 1.0) > 0.001:
		parts.append("rubberband=pitch=%.4f:formant=%s" % [pitch, str(p.get("formant", "preserved"))])
	for f in p.get("fx", []):
		if EFFECTS.has(str(f)):
			parts.append(EFFECTS[str(f)])
	var gain := float(p.get("gain_db", 0.0))
	if absf(gain) > 0.01:
		parts.append("volume=%.2fdB" % gain)
		if gain > 0.0:
			parts.append("alimiter=limit=0.95")
	return ",".join(parts)

## Process a raw clip; returns the processed raw path (or the input if nothing to do/failed).
static func process(raw_path: String, rate: int, p: Dictionary) -> String:
	var af := chain(p)
	if af == "" or not available():
		return raw_path
	var key := ("%s|%d|%s" % [raw_path.get_file(), rate, af]).sha256_text().substr(0, 16)
	var out := raw_path.get_base_dir() + "/fx_" + key + ".raw"
	if FileAccess.file_exists(out):
		return out
	var tmp := out + ".part"
	var args := ["-v", "error", "-y", "-f", "s16le", "-ar", str(rate), "-ac", "1", "-i", raw_path,
		"-af", af, "-f", "s16le", "-ar", str(rate), "-ac", "1", tmp]
	var output := []
	if OS.execute("ffmpeg", args, output, true) != 0 or not FileAccess.file_exists(tmp):
		push_error("VoiceFx: ffmpeg failed (%s): %s" % [af, "\n".join(output)])
		return raw_path
	DirAccess.rename_absolute(tmp, out)
	return out
