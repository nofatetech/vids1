# Style - a render-look preset: output resolution/aspect + an optional fullscreen post shader.
# Resolved most-specific-first like mood: episode `style:` -> show/season (--style) -> none.
# Built-ins in StyleLibrary; override via universes/<u>/styles/<id>.tres. See plan-templates.md.
@tool
class_name Style
extends Resource

@export var id: String = ""
## Output size. (0,0) = inherit / leave the project default (1280x720).
@export var resolution: Vector2i = Vector2i(0, 0)
## Fullscreen post effect: "" | "anaglyph" | "bw" | "crt" | "toon" | "silent" | "noir".
@export var shader: String = ""
## Keep captions out of the post effect (blur, pixelation): subtitles draw above it, so they
## stay readable. Off by default: the effect covers everything, as before.
@export var below_captions := false
## 3D only: ink outline width in pixels at 720p (0 = off). Drawn from the depth buffer, so
## sets and actors get the same line. See plan-looks-silent.md §1.
@export var outline := 0.0
## Outline colour.
@export var outline_color := Color(0.06, 0.05, 0.04, 1.0)

func has_resolution() -> bool:
	return resolution.x > 0 and resolution.y > 0
