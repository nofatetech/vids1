# BroadcastGraphics - the TV graphics layer over a studio set (docs/plan-studio.md §4 slice 3):
#   lower_third "Name" "Role"   a name strap above the captions; `lower_third off` hides it
#   bug "Text"                  the channel's corner mark (top left); `bug off`
#   ticker "Text"               a scrolling strip along the top; `ticker off`
#   card "Title" "Subtitle"     a full-screen title card over the set; `card off`
# Colours come from the set's dressing (accent, ink). Everything moves on the frame clock,
# so renders stay deterministic.
extends CanvasLayer

const SLIDE_TIME := 0.35
const TICKER_SPEED := 0.12      # screen widths per second

var accent := Color(0.91, 0.31, 0.22)
var ink := Color(1, 1, 1)
var panel := Color(0.06, 0.07, 0.1, 0.88)
var highlight := Color(0, 0, 0, 0)      # second lines, ticker edge, card bar ("" = accent / ink)
var logo: Texture2D                     # shown above card titles when set
var _bug_pic: TextureRect
var _card_logo: TextureRect
var _l3_style: StyleBoxFlat
var _l3_role_style: StyleBoxFlat
var _ticker_bar: ColorRect
var _ticker_edge: ColorRect
var _card_bar: ColorRect

var _vp := Vector2(1280, 720)
var _l3: Control
var _l3_name: Label
var _l3_role: Label
var _l3_t := 0.0
var _l3_on := false
var _bug: Label
var _ticker: Control
var _ticker_label: Label
var _card: ColorRect
var _card_title: Label
var _card_sub: Label
var _card_t := 0.0
var _card_on := false

func _ready() -> void:
	layer = 6
	_vp = get_viewport().get_visible_rect().size

func handle(verb: String, args: String) -> bool:
	var words := quoted(args)
	var off := args.strip_edges() == "off"
	match verb:
		"lower_third":
			if off:
				_l3_on = false
			else:
				_ensure_l3()
				_apply_colors()
				_l3_name.text = words[0] if words.size() > 0 else ""
				_l3_role.text = words[1] if words.size() > 1 else ""
				_l3_role.visible = _l3_role.text != ""
				_l3_on = true
				_l3_t = 0.0
		"bug":
			_ensure_bug()
			_bug.visible = not off
			if _bug_pic:
				_bug_pic.visible = false
			if not off:
				_bug.text = words[0] if words.size() > 0 else args
		"ticker":
			_ensure_ticker()
			_apply_colors()
			_ticker.visible = not off
			if not off:
				_ticker_label.text = ("     •     ".join(words) if words.size() > 0 else args) + "     •     "
				_ticker_label.position.x = _vp.x
		"card":
			if off:
				_card_on = false
			else:
				_ensure_card()
				_apply_colors()
				_card_logo.texture = logo
				_card_logo.visible = logo != null
				_card_title.text = words[0] if words.size() > 0 else ""
				_card_sub.text = words[1] if words.size() > 1 else ""
				_card_on = true
				_card_t = 0.0
		_:
			return false
	return true

## A picture as the corner mark (a logo), in place of the text bug.
func set_bug_image(tex: Texture2D) -> void:
	_ensure_bug()
	_bug.visible = false
	if _bug_pic == null:
		var u := _unit()
		_bug_pic = TextureRect.new()
		_bug_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_bug_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_bug_pic.size = Vector2(u * 0.09, u * 0.09)
		_bug_pic.modulate.a = 0.92
		add_child(_bug_pic)
	_bug_pic.position = _bug.position
	_bug_pic.texture = tex
	_bug_pic.visible = tex != null

func _second() -> Color:
	return highlight if highlight.a > 0.0 else ink.darkened(0.1)

func _apply_colors() -> void:
	if _l3_style:
		_l3_style.bg_color = accent
		_l3_role_style.bg_color = panel
		_l3_role.add_theme_color_override("font_color", _second())
	if _ticker_edge:
		_ticker_edge.color = highlight if highlight.a > 0.0 else accent
		_ticker_bar.color = panel
	if _card_bar:
		_card_bar.color = highlight if highlight.a > 0.0 else accent
		_card.color = Color(panel.darkened(0.3), 1.0)

## Quoted strings in `args` ("A" "B"), else the parts split by `|`, else the whole text.
static func quoted(args: String) -> Array:
	var out := []
	var i := 0
	while true:
		var a := args.find("\"", i)
		if a == -1:
			break
		var b := args.find("\"", a + 1)
		if b == -1:
			break
		out.append(args.substr(a + 1, b - a - 1))
		i = b + 1
	if out.is_empty() and args.strip_edges() != "":
		for p in args.split("|"):
			out.append(p.strip_edges())
	return out

func _process(delta: float) -> void:
	if _l3:
		_l3_t = minf(_l3_t + delta, SLIDE_TIME) if _l3_on else maxf(_l3_t - delta, 0.0)
		var k := smoothstep(0.0, 1.0, _l3_t / SLIDE_TIME)
		_l3.modulate.a = k
		_l3.position.x = _margin() - (1.0 - k) * _vp.x * 0.25
	if _card:
		_card_t = minf(_card_t + delta, SLIDE_TIME) if _card_on else maxf(_card_t - delta, 0.0)
		_card.modulate.a = smoothstep(0.0, 1.0, _card_t / SLIDE_TIME)
		_card.visible = _card_t > 0.0
	if _ticker and _ticker.visible:
		_ticker_label.position.x -= delta * TICKER_SPEED * _vp.x
		if _ticker_label.position.x < -_ticker_label.size.x * 0.5:
			_ticker_label.position.x += _ticker_label.size.x * 0.5

# --- layout ---

func _portrait() -> bool:
	return _vp.x / _vp.y < 0.9

func _margin() -> float:
	return _vp.x * (0.05 if _portrait() else 0.04)

## Font size the director uses for captions; the lower third sits above them.
func _caption_top() -> float:
	var font := clampi(int(roundf(_vp.x * (0.052 if _portrait() else 0.030))), 30, 72)
	return _vp.y - (font * 2.6 + 16.0)

func _unit() -> float:
	return minf(_vp.x, _vp.y)

func _label(size: float, color: Color, bold := true) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", int(size))
	l.add_theme_color_override("font_color", color)
	if bold:
		l.add_theme_constant_override("outline_size", 0)
	return l

func _ensure_l3() -> void:
	if _l3:
		return
	var u := _unit()
	_l3 = VBoxContainer.new()
	_l3.add_theme_constant_override("separation", 0)
	var top := PanelContainer.new()
	var s1 := StyleBoxFlat.new()
	_l3_style = s1
	s1.bg_color = accent
	s1.content_margin_left = u * 0.03
	s1.content_margin_right = u * 0.04
	s1.content_margin_top = u * 0.008
	s1.content_margin_bottom = u * 0.008
	top.add_theme_stylebox_override("panel", s1)
	_l3_name = _label(u * 0.05, ink)
	top.add_child(_l3_name)
	var bottom := PanelContainer.new()
	var s2 := StyleBoxFlat.new()
	_l3_role_style = s2
	s2.bg_color = panel
	s2.content_margin_left = u * 0.03
	s2.content_margin_right = u * 0.04
	s2.content_margin_top = u * 0.006
	s2.content_margin_bottom = u * 0.008
	bottom.add_theme_stylebox_override("panel", s2)
	bottom.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	_l3_role = _label(u * 0.032, ink.darkened(0.1), false)
	bottom.add_child(_l3_role)
	_l3.add_child(top)
	_l3.add_child(bottom)
	top.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	add_child(_l3)
	_l3.position = Vector2(_margin(), _caption_top() - u * 0.16)
	_l3.modulate.a = 0.0

func _ensure_bug() -> void:
	if _bug:
		return
	var u := _unit()
	_bug = _label(u * 0.034, ink)
	_bug.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	_bug.add_theme_constant_override("outline_size", int(u * 0.006))
	_bug.position = Vector2(_margin(), _vp.y * 0.03 + (u * 0.06 if _ticker else 0.0))
	add_child(_bug)

func _ensure_ticker() -> void:
	if _ticker:
		return
	var u := _unit()
	var h := u * 0.06
	var bar := ColorRect.new()
	bar.color = panel
	bar.size = Vector2(_vp.x, h)
	bar.position = Vector2(0, 0)
	bar.clip_contents = true
	var edge := ColorRect.new()
	_ticker_edge = edge
	_ticker_bar = bar
	edge.color = accent
	edge.size = Vector2(_vp.x, u * 0.006)
	edge.position = Vector2(0, h - u * 0.006)
	bar.add_child(edge)
	_ticker_label = _label(h * 0.55, ink, false)
	_ticker_label.position = Vector2(_vp.x, h * 0.12)
	bar.add_child(_ticker_label)
	_ticker = bar
	add_child(bar)
	if _bug:
		_bug.position.y = _vp.y * 0.03 + h

func _ensure_card() -> void:
	if _card:
		return
	var u := _unit()
	_card = ColorRect.new()
	_card.color = panel.darkened(0.3)
	_card.color.a = 1.0
	_card.size = _vp
	var box := VBoxContainer.new()
	box.size = _vp
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	_card_title = _label(u * 0.12, ink)
	_card_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_title.custom_minimum_size.x = _vp.x * 0.86
	var bar := ColorRect.new()
	_card_bar = bar
	bar.color = accent
	bar.custom_minimum_size = Vector2(u * 0.18, u * 0.012)
	bar.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_card_sub = _label(u * 0.055, ink.darkened(0.15), false)
	_card_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_sub.custom_minimum_size.x = _vp.x * 0.8
	_card_logo = TextureRect.new()
	_card_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_card_logo.custom_minimum_size = Vector2(u * 0.22, u * 0.22)
	_card_logo.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_card_logo.visible = false
	box.add_child(_card_logo)
	box.add_child(_card_title)
	box.add_child(bar)
	box.add_child(_card_sub)
	box.position = Vector2.ZERO
	_card.add_child(box)
	_card.visible = false
	add_child(_card)
	_card_title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_card_sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
