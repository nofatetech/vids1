# StudioSet - a StageSet for TV studios (docs/plan-studio.md): named screens on the set
# (Surfaces/) that show pictures, video and text, a broadcast graphics layer over the picture,
# and a dressing (name and colours) that an episode can change. Set scripts extend it, build
# their own geometry and call add_surface(). Directives, through set cues:
#   [feed: wall_main promo.mp4]               picture or video, kind from the extension
#   [feed: wall_main image chart.png fill]    fill = crop to fill (default: fit, letterboxed)
#   [feed: side_l video clip.mp4 loop sound]  loop; sound = play its audio (default muted)
#   [feed: side_r text "Big words" "small"]   a text slate in the dressing's colours
#   [feed: wall_main off]  /  [feed: all off] back to the idle screen (the show's name)
#   [lower_third: "Ada Lovelace" "Guest"]  [bug: "Channel"]  [ticker: "…"]  [card: "Title" "Sub"]
#   [cue: dress name="Desk Demo" accent=#e94f37 deep=#5a0a0f highlight=#e3fc02 panel=#1f1f21
#         logo=logo.png]   rename and recolour: accent (lights, name bars), deep (text slates),
#         highlight (second lines, ticker edge), panel (idle screens, graphics), logo (idle screens)
#   [bug: logo.png] / [bug: "TEXT"]   the corner mark, a picture or text
#   [cue: play sting.ogg]   play a sound file once (ogg, wav, mp3)
# Files are found next to the episode, in its show pack, in their media/ folders, or in
# res://media (FeedMedia).
extends StageSet

const FeedMedia := preload("res://domains/studio/feed_media.gd")
const Graphics := preload("res://domains/studio/broadcast_graphics.gd")
const PX_PER_M := 420.0         # surface texture resolution
const MAX_PX := 1920

## The show's name on idle screens and the desk front.
@export var show_name := "STUDIO"
@export var accent := Color(0.91, 0.31, 0.22)
@export var screen_bg := Color(0.05, 0.06, 0.09)
## Text slate background ("" look: accent darkened) and second-line colour.
@export var deep := Color(0, 0, 0, 0)
@export var highlight := Color(0, 0, 0, 0)
var logo: Texture2D

var graphics: CanvasLayer
var _surfaces := {}             # name -> {mesh, vp, bg, pic, video, title, sub}

func _ready() -> void:
	graphics = Graphics.new()
	graphics.name = "Graphics"
	graphics.accent = accent
	add_child(graphics)

## Folders to find feed files in: the episode's, then its show pack's.
func media_dirs() -> Array:
	var p := get_parent()
	var out := []
	for k in ["episode_dir", "pack_dir"]:
		if p and p.get(k) != null and str(p.get(k)) != "":
			out.append(str(p.get(k)))
	return out

func is_portrait() -> bool:
	var vp := get_viewport().get_visible_rect().size
	return vp.x / vp.y < 0.9

# --- cues ---

func cue(verb: String, args: String) -> void:
	match verb:
		"feed": _feed(args)
		"dress": _dress(args)
		"play": _play(args)
		"bug":
			var w := _words(args)
			var path: String = FeedMedia.find(w[0], media_dirs()) if w.size() > 0 else ""
			if path != "" and FeedMedia.kind_of(path) == "image":
				graphics.set_bug_image(FeedMedia.image(path))
			else:
				graphics.handle(verb, args)
		_:
			if graphics.handle(verb, args):
				return
			Log.warning("%s: unknown cue '%s'" % [name, verb], "Studio")

func _dress(args: String) -> void:
	var rx := RegEx.create_from_string("(\\w+)=(\"([^\"]*)\"|\\S+)")
	for m in rx.search_all(args):
		var key := m.get_string(1)
		var val := m.get_string(3) if m.get_string(3) != "" else m.get_string(2)
		match key:
			"name":
				show_name = val
			"accent":
				accent = Color.from_string(val, accent)
				graphics.accent = accent
			"panel", "screen":
				screen_bg = Color.from_string(val, screen_bg)
				graphics.panel = Color(screen_bg, 0.9)
			"deep":
				deep = Color.from_string(val, deep)
			"highlight":
				highlight = Color.from_string(val, highlight)
				graphics.highlight = highlight
			"logo":
				var path := FeedMedia.find(val, media_dirs())
				logo = FeedMedia.image(path) if path != "" else null
				graphics.logo = logo
				if path == "":
					Log.warning("dress: logo '%s' not found" % val, "Studio")
	for s in _surfaces:
		if not _surfaces[s].get("busy", false):
			_idle(s)
	_dressed()

## Set scripts override this to repaint their own dressed parts (desk front, signs).
func _dressed() -> void:
	pass

# --- surfaces ---

## Add a screen: a quad of `size` metres at `xform` (facing its +Z), named for [feed:].
func add_surface(surface_name: String, size: Vector2, xform: Transform3D, idle_text := "") -> MeshInstance3D:
	var folder := get_node_or_null("Surfaces")
	if folder == null:
		folder = Node3D.new()
		folder.name = "Surfaces"
		add_child(folder)
	var mi := MeshInstance3D.new()
	mi.name = surface_name
	var q := QuadMesh.new()
	q.size = size
	mi.mesh = q
	mi.transform = xform
	folder.add_child(mi)
	var px := Vector2i(mini(int(size.x * PX_PER_M), MAX_PX), mini(int(size.y * PX_PER_M), MAX_PX))
	var scale := minf(float(MAX_PX) / px.x, float(MAX_PX) / px.y)
	if size.x * PX_PER_M > MAX_PX or size.y * PX_PER_M > MAX_PX:
		px = Vector2i(int(size.x * PX_PER_M * scale), int(size.y * PX_PER_M * scale))
	var vp := SubViewport.new()
	vp.size = px
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	vp.disable_3d = true
	mi.add_child(vp)
	var bg := ColorRect.new()
	bg.size = Vector2(px)
	vp.add_child(bg)
	var pic := TextureRect.new()
	pic.size = Vector2(px)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vp.add_child(pic)
	var video := VideoStreamPlayer.new()
	video.size = Vector2(px)
	video.expand = true
	video.visible = false
	vp.add_child(video)
	var box := VBoxContainer.new()
	box.size = Vector2(px)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	var title := Label.new()
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.custom_minimum_size.x = px.x * 0.88
	title.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var sub := Label.new()
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size.x = px.x * 0.84
	sub.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(title)
	box.add_child(sub)
	vp.add_child(box)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_texture = vp.get_texture()
	mi.material_override = mat
	_surfaces[surface_name] = {"mesh": mi, "vp": vp, "bg": bg, "pic": pic, "video": video,
		"title": title, "sub": sub, "px": px, "idle": idle_text}
	_idle(surface_name)
	return mi

func surface_ids() -> Array:
	return _surfaces.keys()

func _feed(args: String) -> void:
	var words := _words(args)
	if words.is_empty():
		Log.warning("feed needs a surface: [feed: <surface> <file|text|off>]", "Studio")
		return
	var target: String = words.pop_front()
	var targets: Array = _surfaces.keys() if target == "all" else [target]
	for t in targets:
		if not _surfaces.has(t):
			Log.warning("feed: no surface '%s' (surfaces: %s)" % [t, ", ".join(_surfaces.keys())], "Studio")
			continue
		_show(t, words.duplicate())

func _show(s: String, words: Array) -> void:
	var flags := []
	for f in ["fill", "loop", "sound"]:
		if f in words:
			flags.append(f)
			words.erase(f)
	if words.is_empty() or words[0] == "off":
		_idle(s)
		return
	var kind: String = words[0]
	if kind in ["image", "video", "text", "picture"]:
		words.pop_front()
	else:
		kind = ""
	if kind == "text":
		_text(s, words[0] if words.size() > 0 else "", words[1] if words.size() > 1 else "", _slate())
		return
	var file: String = words[0] if words.size() > 0 else ""
	var path := FeedMedia.find(file, media_dirs())
	if path == "":
		Log.warning("feed: file '%s' not found (next to the episode, its media/, or res://media)" % file, "Studio")
		_text(s, "missing", file, Color(0.35, 0.05, 0.05))
		return
	if kind == "" or kind == "picture":
		kind = FeedMedia.kind_of(path)
	var d: Dictionary = _surfaces[s]
	_clear(s)
	d.busy = true
	d.bg.color = Color.BLACK
	if kind == "image":
		d.pic.texture = FeedMedia.image(path)
		d.pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED if "fill" in flags else TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		d.pic.visible = true
	elif kind == "video":
		var stream := FeedMedia.video(path)
		if stream == null:
			_text(s, "can't play", file, Color(0.35, 0.05, 0.05))
			return
		var v: VideoStreamPlayer = d.video
		v.stream = stream
		v.loop = "loop" in flags
		v.volume_db = 0.0 if "sound" in flags else -80.0
		v.visible = true
		v.play()
	else:
		_text(s, "unknown file type", file, Color(0.35, 0.05, 0.05))

func _clear(s: String) -> void:
	var d: Dictionary = _surfaces[s]
	var px: Vector2i = d.px
	d.video.stop()
	d.video.visible = false
	d.pic.visible = false
	d.pic.texture = null
	d.pic.size = Vector2(px)
	d.pic.position = Vector2.ZERO
	d.title.get_parent().alignment = BoxContainer.ALIGNMENT_CENTER
	d.title.text = ""
	d.sub.text = ""
	d.busy = false

func _idle(s: String) -> void:
	var d: Dictionary = _surfaces[s]
	var t: String = d.idle if d.idle != "" else show_name
	_text(s, t, "", screen_bg)
	if logo:   # logo above the name; a wide strip (desk front) shows the logo at its left
		var px: Vector2i = d.px
		d.pic.texture = logo
		d.pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		d.pic.visible = true
		if float(px.x) / px.y > 3.0:
			d.pic.size = Vector2(px.y * 0.9, px.y * 0.9)
			d.pic.position = Vector2(px.x * 0.06, px.y * 0.05)
		else:
			d.pic.size = Vector2(px.x, px.y * 0.6)
			d.pic.position = Vector2(0, px.y * 0.08)
			d.title.get_parent().alignment = BoxContainer.ALIGNMENT_END
	d.busy = false

func _slate() -> Color:
	return deep if deep.a > 0.0 else accent.darkened(0.55)

func _play(args: String) -> void:
	var w := _words(args)
	var path: String = FeedMedia.find(w[0], media_dirs()) if w.size() > 0 else ""
	var stream: AudioStream = FeedMedia.sound(path) if path != "" else null
	if stream == null:
		Log.warning("play: sound '%s' not found or not ogg/wav/mp3" % args, "Studio")
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func _text(s: String, title: String, sub: String, bg: Color) -> void:
	_clear(s)
	var d: Dictionary = _surfaces[s]
	d.busy = true
	d.bg.color = bg
	var px: Vector2i = d.px
	var base := minf(px.x, px.y * 1.6)
	d.title.add_theme_font_size_override("font_size", int(base * (0.085 if title.length() < 40 else 0.06)))
	d.title.add_theme_color_override("font_color", Color(1, 1, 1))
	d.sub.add_theme_font_size_override("font_size", int(base * 0.045))
	d.sub.add_theme_color_override("font_color", highlight if highlight.a > 0.0 else accent.lightened(0.45))
	d.title.text = title
	d.sub.text = sub
	d.sub.visible = sub != ""

## Words of `args`; "quoted text" stays one word.
static func _words(args: String) -> Array:
	var out := []
	var rx := RegEx.create_from_string("\"([^\"]*)\"|(\\S+)")
	for m in rx.search_all(args):
		out.append(m.get_string(1) if m.get_string(0).begins_with("\"") else m.get_string(2))
	return out

# --- camera helpers for set scripts ---

## Place `cam` on the line `dir` (from the camera toward the subject) so a `size` (metres,
## width x height) area around `center` fills the frame with `margin`, at any aspect ratio.
func fit_camera(cam: Camera3D, center: Vector3, size: Vector2, dir: Vector3, margin := 1.1) -> void:
	var vp := get_viewport().get_visible_rect().size
	var vfov := deg_to_rad(cam.fov)
	var hfov := 2.0 * atan(tan(vfov * 0.5) * vp.x / vp.y)
	var d := maxf(size.y * margin * 0.5 / tan(vfov * 0.5), size.x * margin * 0.5 / tan(hfov * 0.5))
	cam.position = center - dir.normalized() * d
	cam.look_at_from_position(cam.position, center, Vector3.UP)
