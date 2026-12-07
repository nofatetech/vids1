# EndCredits - draws Credits.card_lines() after the last beat: one card (default) or a roll.
# Above the style shaders and the grade (layer 110) so the text stays crisp; sizes come from the
# viewport, so wide, vertical and square all fit. Deterministic: fixed durations, no randomness.
class_name EndCredits
extends CanvasLayer

const CARD_SECONDS := 4.0
const ROLL_SPEED := 0.09   # screen heights per second
const BG := Color(0.06, 0.06, 0.09)
const INK := Color(0.93, 0.93, 0.96)
const DIM := Color(0.62, 0.66, 0.76)

## Show the credits and return when done. mode: "card" | "roll".
func play(lines: Array, mode: String, vp: Vector2) -> void:
	layer = 110
	var bg := ColorRect.new()
	bg.color = BG
	bg.size = vp
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	var unit := minf(vp.x, vp.y) / 720.0   # 1.0 at 1280×720
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", int(10 * unit))
	box.size.x = vp.x * 0.86
	box.position.x = vp.x * 0.07
	add_child(box)
	var scale := 1.0
	_fill(box, lines, unit * scale)
	var h := box.get_combined_minimum_size().y
	if mode != "roll":
		while h > vp.y * 0.9 and scale > 0.45:   # a card must fit: shrink the type until it does
			scale -= 0.08
			for ch in box.get_children():
				ch.free()
			_fill(box, lines, unit * scale)
			h = box.get_combined_minimum_size().y
		box.position.y = (vp.y - h) * 0.5
		await get_tree().create_timer(CARD_SECONDS).timeout
	else:
		box.position.y = vp.y
		var dur := (vp.y + h) / (vp.y * ROLL_SPEED)
		create_tween().tween_property(box, "position:y", -h, dur)
		await get_tree().create_timer(dur).timeout

func _fill(box: VBoxContainer, lines: Array, u: float) -> void:
	for pair in lines:
		var kind: String = pair[0]
		var l := Label.new()
		l.text = str(pair[1])
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = box.size.x
		var size := {"title": 46, "head": 20, "line": 24, "foot": 20}.get(kind, 24) as int
		l.add_theme_font_size_override("font_size", int(size * u))
		l.add_theme_color_override("font_color", DIM if kind in ["head", "foot"] else INK)
		if kind == "head" or kind == "foot":
			var gap := Control.new()
			gap.custom_minimum_size.y = 14 * u
			box.add_child(gap)
		l.uppercase = kind == "head"
		box.add_child(l)
