# ecofloat_world - the EcoFloat showcase world: one diorama nested in rings around a single
# bottle, so a camera that only pulls back tells the whole story (design note in Vault1:
# EcoFloat - Showcase video (zoom-out)). Greybox: everything is built here from primitives
# out of the tables below; add a boat, operator, shop, place or park piece by adding a row.
#   L0 bottle · L1 fleet · L2 park · L3 lake of operators, regatta · L4 town, shops, build-off,
#   urban renewal · L5 network to a shared commons · L6 many places · L7 content halo
# Setups l0_bottle..l7_world and top are the zoom stops; `zoom` is the camera the cues move.
#
# Set cues (all advance on the frame clock, so renders stay deterministic):
#   [cue: zoom l3_lake 6]     glide the `zoom` setup to a stop over 6 s (0 = cut). The distance
#                             changes geometrically, so a 1000x pull-back reads as one move.
#   [cue: light dusk 4]       morning | day | golden | dusk | night | dawn, over 4 s. Windows,
#                             boat lights and stage lights come on as it gets dark.
#   [cue: hide]               hide every level's labels, beams, arcs and flows
#   [cue: show 3]             fade in level 3's (several: `show 5 6`; `show all`)
# Labels also fade by themselves when they get too small on screen, so far zooms stay clean.
extends StageSet

const BOTTLE := Color(0.55, 0.88, 0.97, 0.7)
const WOOD := Color(0.6, 0.43, 0.27)
const WATER := Color(0.1, 0.4, 0.52)
const GRASS := Color(0.4, 0.56, 0.3)
const SAND := Color(0.82, 0.74, 0.55)
const MAP := Color(0.07, 0.11, 0.18)
const CYAN := Color(0.3, 0.95, 1.0)
const GOLD := Color(1.0, 0.78, 0.25)
const NONE := Color(0, 0, 0, 0)

const LAKE_R := 75.0

# L1, smallest to largest: name, length, width, bundles (0 = catamaran), seats, drive,
# canopy color (NONE = no canopy), extra
const BOATS := [
	["Solo", 2.2, 1.0, 2, 1, "pedal", NONE, ""],
	["Kayak racer", 3.0, 0.6, 1, 1, "paddle", NONE, ""],
	["Duo", 2.6, 1.4, 2, 2, "pedal", NONE, ""],
	["Swan pedal boat", 2.8, 1.6, 2, 2, "pedal", NONE, "swan"],
	["Fishing boat", 3.2, 1.6, 2, 2, "electric", NONE, "rods"],
	["Family raft", 3.4, 2.4, 3, 4, "pedal", Color(1.0, 0.6, 0.2), ""],
	["Night LED boat", 3.4, 2.0, 2, 4, "electric", NONE, "led"],
	["Catamaran", 4.2, 2.4, 0, 3, "electric", NONE, ""],
	["Glass-bottom boat", 4.0, 2.4, 0, 6, "electric", Color(0.3, 0.6, 1.0), "glass"],
	["Floating cafe", 4.0, 3.0, 3, 2, "electric", Color(0.3, 0.75, 0.5), "kiosk"],
	["Utility", 4.5, 2.2, 3, 1, "electric", NONE, "crates"],
	["Party barge", 6.0, 3.0, 4, 10, "electric", Color(0.95, 0.3, 0.5), ""],
	["School-trip boat", 5.4, 2.8, 4, 12, "electric", Color(1.0, 0.85, 0.2), ""],
	["Bumper boats", 0.0, 0.0, 0, 3, "paddle", NONE, "bumper"],
]

# L3: operators around the shore, each with its own color and take.
const OPERATORS := [
	["Hotel", "spa deck · sunset cruises", Color(0.98, 0.82, 0.35), 200.0],
	["Family business", "birthdays · snacks", Color(1.0, 0.5, 0.15), 160.0],
	["Hostel", "races · leaderboard", Color(1.0, 0.25, 0.75), 120.0],
	["Cooperative", "rentals · school trips", Color(0.3, 0.85, 0.4), 240.0],
	["Lake house", "one private build", Color(0.3, 0.55, 1.0), 280.0],
	["Retreat center", "team build-offs", Color(0.62, 0.42, 1.0), 85.0],
]

# L4: shops on the town side: name, angle, radius, roof color.
const SHOPS := [
	["Hardware store · build hub", -24.0, 100.0, Color(0.95, 0.75, 0.2)],
	["Bottle collection · paid per kg", -12.0, 112.0, Color(0.3, 0.8, 0.95)],
	["Workshop · repairs", 0.0, 100.0, Color(0.85, 0.45, 0.25)],
	["Video studio · editors", 12.0, 112.0, Color(0.9, 0.3, 0.6)],
	["Food stalls", 22.0, 98.0, Color(0.95, 0.55, 0.3)],
	["Guides · lifeguards", -34.0, 116.0, Color(0.35, 0.7, 0.95)],
	["Recycled-plastic souvenirs", 30.0, 116.0, Color(0.5, 0.85, 0.5)],
	["Training school", -44.0, 104.0, Color(0.55, 0.5, 0.95)],
	["Lighting & electronics", -18.0, 132.0, Color(0.3, 0.95, 1.0)],
	["Safety & insurance", -4.0, 140.0, Color(0.95, 0.35, 0.3)],
	["Transport · lake shuttle", 8.0, 132.0, Color(0.95, 0.9, 0.4)],
]

# L6: other places, big and small: name, angle, distance, size, tint.
const PLACES := [
	["City waterfront", 30.0, 400.0, 80.0, Color(0.95, 0.75, 0.3)],
	["River town", 90.0, 340.0, 45.0, Color(0.4, 0.85, 0.6)],
	["Lake Atitlán", 150.0, 380.0, 75.0, Color(0.4, 0.6, 1.0)],
	["Village pond", 210.0, 310.0, 30.0, Color(1.0, 0.55, 0.3)],
	["Coast", 270.0, 400.0, 65.0, Color(0.3, 0.9, 0.95)],
	["School pool", 330.0, 300.0, 22.0, Color(0.95, 0.4, 0.8)],
]

# Lighting: sun pitch, sun energy, sun color, sky top, sky horizon, ambient, night (0..1 lights)
const LIGHTS := {
	"morning": [-18.0, 0.9, Color(1.0, 0.85, 0.7), Color(0.35, 0.5, 0.75), Color(0.95, 0.82, 0.72), 0.8, 0.0],
	"day": [-42.0, 1.15, Color(1.0, 0.9, 0.78), Color(0.25, 0.45, 0.75), Color(0.95, 0.78, 0.6), 1.0, 0.0],
	"golden": [-14.0, 1.1, Color(1.0, 0.68, 0.4), Color(0.3, 0.38, 0.65), Color(1.0, 0.62, 0.38), 0.7, 0.25],
	"dusk": [-6.0, 0.45, Color(1.0, 0.5, 0.35), Color(0.12, 0.16, 0.35), Color(0.8, 0.42, 0.35), 0.45, 0.85],
	"night": [-40.0, 0.06, Color(0.6, 0.7, 1.0), Color(0.02, 0.03, 0.08), Color(0.07, 0.09, 0.18), 0.25, 1.0],
	"dawn": [-8.0, 0.75, Color(1.0, 0.75, 0.6), Color(0.25, 0.35, 0.62), Color(1.0, 0.72, 0.55), 0.65, 0.35],
}

var _mats := {}
var _rng := RandomNumberGenerator.new()
var _lvl := 0                     # level the builder is on: what _label/_arc/_dots register to
var _reveal := {}                 # level -> [nodes]
var _alpha := {}                  # node -> [shown, target]
var _labels: Array[Label3D] = []
var _stops := {}                  # stop id -> [pos, target, fov]
var _zoom: Camera3D
var _zoom_from := []              # [pos, target, fov]
var _zoom_to := []
var _zoom_t := 1.0
var _zoom_len := 0.0
var _cam_target := Vector3.ZERO
var _env: Environment
var _sky: ProceduralSkyMaterial
var _sun: DirectionalLight3D
var _night_mat: StandardMaterial3D
var _light_from := []
var _light_to := []
var _light_t := 1.0
var _light_len := 0.0

func _ready() -> void:
	_rng.seed = 7
	_environment()
	_night_mat = StandardMaterial3D.new()
	_night_mat.albedo_color = Color(0.55, 0.62, 0.7)
	_night_mat.emission_enabled = true
	_night_mat.emission = Color(1.0, 0.8, 0.45)
	var world := Node3D.new()
	world.name = "World"
	add_child(world)
	_ground(world)
	_lvl = 0
	_level0(world)
	_lvl = 1
	_level1(world)
	_lvl = 2
	_level2(world)
	_lvl = 3
	var pylons := _level3(world)
	_lvl = 4
	var shop_tops := _level4(world)
	_level5_6(world, pylons, shop_tops)
	_setups()
	_apply_light(LIGHTS["day"])

# --- cues ---

func cue(verb: String, args: String) -> void:
	var w := args.split(" ", false)
	match verb:
		"zoom":
			if w.is_empty() or not _stops.has(w[0]):
				Log.warning("ecofloat_world: zoom needs a stop: %s" % ", ".join(_stops.keys()), "Set")
				return
			_zoom_from = [_zoom.global_position, _cam_target, _zoom.fov]
			_zoom_to = _stops[w[0]]
			_zoom_len = float(w[1]) if w.size() > 1 else 5.0
			_zoom_t = 0.0
			if _zoom_len <= 0.0:
				_zoom_t = 1.0
				_place_zoom(_zoom_to[0], _zoom_to[1], _zoom_to[2])
		"light":
			if w.is_empty() or not LIGHTS.has(w[0]):
				Log.warning("ecofloat_world: light is one of %s" % ", ".join(LIGHTS.keys()), "Set")
				return
			_light_from = _current_light()
			_light_to = LIGHTS[w[0]]
			_light_len = float(w[1]) if w.size() > 1 else 3.0
			_light_t = 0.0
			if _light_len <= 0.0:
				_light_t = 1.0
				_apply_light(_light_to)
		"hide":
			for lv in _reveal:
				for n in _reveal[lv]:
					_alpha[n] = [0.0, 0.0]
					_set_alpha(n, 0.0)
		"show":
			for lv in _reveal:
				if "all" in w or str(lv) in w:
					for n in _reveal[lv]:
						_alpha[n][1] = 1.0
		_:
			Log.warning("ecofloat_world: unknown cue '%s'" % verb, "Set")

func _process(delta: float) -> void:
	if _zoom_t < 1.0:
		_zoom_t = minf(_zoom_t + delta / _zoom_len, 1.0)
		var e := smoothstep(0.0, 1.0, _zoom_t)
		var off0: Vector3 = _zoom_from[0] - _zoom_from[1]
		var off1: Vector3 = _zoom_to[0] - _zoom_to[1]
		var d0 := off0.length()
		var d1 := off1.length()
		var d := exp(lerpf(log(d0), log(d1), e))
		# the target follows the distance, so a big pull-back doesn't swing the view early
		var k := e if absf(d1 - d0) < 0.01 else clampf((d - d0) / (d1 - d0), 0.0, 1.0)
		var target: Vector3 = (_zoom_from[1] as Vector3).lerp(_zoom_to[1], k)
		var dir := off0.normalized().slerp(off1.normalized(), e)
		_place_zoom(target + dir * d, target, lerpf(_zoom_from[2], _zoom_to[2], e))
	if _light_t < 1.0:
		_light_t = minf(_light_t + delta / _light_len, 1.0)
		var e := smoothstep(0.0, 1.0, _light_t)
		var mix := []
		for i in _light_to.size():
			mix.append(lerp(_light_from[i], _light_to[i], e))
		_apply_light(mix)
	for n in _alpha:
		var a: Array = _alpha[n]
		if a[0] != a[1]:
			a[0] = move_toward(a[0], a[1], delta / 1.2)
			_set_alpha(n, a[0])
	# labels fade when they get too small on screen
	var cam := get_viewport().get_camera_3d()
	if cam:
		for l in _labels:
			var h: float = l.get_meta("h")
			var ratio := h / maxf(cam.global_position.distance_to(l.global_position), 0.001)
			var size_a := clampf((ratio - 0.004) / 0.006, 0.0, 1.0)
			var rev: float = (_alpha[l] as Array)[0] if _alpha.has(l) else 1.0
			l.modulate.a = size_a * rev
			l.outline_modulate.a = 0.85 * size_a * rev

func _place_zoom(pos: Vector3, target: Vector3, fov: float) -> void:
	_cam_target = target
	var d := pos.distance_to(target)
	_zoom.near = maxf(0.01, d * 0.004)
	_zoom.far = maxf(5000.0, d * 10.0)
	_zoom.fov = fov
	_zoom.look_at_from_position(pos, target)

func _current_light() -> Array:
	return [_sun.rotation_degrees.x, _sun.light_energy, _sun.light_color, _sky.sky_top_color,
		_sky.sky_horizon_color, _env.ambient_light_energy, _night_mat.emission_energy_multiplier / 4.0]

func _apply_light(p: Array) -> void:
	_sun.rotation_degrees.x = p[0]
	_sun.light_energy = p[1]
	_sun.light_color = p[2]
	_sky.sky_top_color = p[3]
	_sky.sky_horizon_color = p[4]
	_sky.ground_horizon_color = p[4]
	_env.ambient_light_energy = p[5]
	_night_mat.emission_energy_multiplier = float(p[6]) * 4.0

func _register(n: Node) -> void:
	if not _reveal.has(_lvl):
		_reveal[_lvl] = []
	_reveal[_lvl].append(n)
	_alpha[n] = [1.0, 1.0]

func _set_alpha(n: Node, a: float) -> void:
	if n is Label3D:
		return	# labels are set every frame in _process
	if n is GeometryInstance3D:
		(n as GeometryInstance3D).transparency = 1.0 - a
		(n as Node3D).visible = a > 0.0
	for c in n.get_children():
		_set_alpha(c, a)

# --- environment ---

func _environment() -> void:
	_env = Environment.new()
	_env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	_sky = ProceduralSkyMaterial.new()
	_sky.ground_bottom_color = MAP
	sky.sky_material = _sky
	_env.sky = sky
	_env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	_env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	_env.glow_enabled = true
	_env.glow_intensity = 0.9
	_env.glow_bloom = 0.08
	_env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = _env
	add_child(we)
	_sun = DirectionalLight3D.new()
	_sun.rotation_degrees = Vector3(-42, -35, 0)
	_sun.shadow_enabled = true
	_sun.directional_shadow_max_distance = 900.0
	add_child(_sun)

# --- ground: home region (lake + town) on an abstract map ---

func _ground(w: Node3D) -> void:
	_box(w, Vector3(0, -3, 0), Vector3(4000, 1, 4000), MAP)
	_disc(w, Vector3(0, -0.6, 0), 200.0, 1.0, GRASS)
	_disc(w, Vector3(0, -0.05, 0), LAKE_R + 4.0, 0.1, SAND)
	_water(w, Vector3(0, 0, 0), LAKE_R)

# --- L0: one bottle, one hull module ---

func _level0(w: Node3D) -> void:
	var b := _cyl(w, Vector3(0, 0.06, 0), 0.04, 0.26, BOTTLE)
	b.rotation_degrees = Vector3(90, 30, 0)
	_cyl(b, Vector3(0, 0.15, 0), 0.015, 0.03, Color(0.2, 0.5, 0.9))
	# a hull module: a strapped bundle of bottles
	for i in 7:
		var off := Vector3.ZERO if i == 0 else Vector3(cos(i * TAU / 6.0), sin(i * TAU / 6.0), 0) * 0.085
		var c := _cyl(w, Vector3(0.6 + off.x, 0.1 + off.y, 0.1), 0.042, 0.9, BOTTLE)
		c.rotation_degrees = Vector3(90, 0, 0)
	for z: float in [-0.25, 0.0, 0.25]:
		var strap := _torus(w, Vector3(0.6, 0.1, 0.1 + z), 0.12, 0.14, Color(0.15, 0.15, 0.15))
		strap.rotation_degrees = Vector3(90, 0, 0)
	_label(w, "1 bottle", Vector3(0, 0.3, 0), 0.06)
	_label(w, "1 hull module", Vector3(0.6, 0.45, 0.1), 0.07)

# --- L1: the fleet, 1 to 12 people ---

func _level1(w: Node3D) -> void:
	var n := BOATS.size()
	for i in n:
		var row: Array = BOATS[i]
		var ang := lerpf(185.0, 355.0, float(i) / (n - 1))
		var pos := _polar(13.0 + float(row[1]) * 0.5, ang)
		var b := Node3D.new()
		w.add_child(b)
		b.position = pos
		b.rotation.y = atan2(pos.x, pos.z)
		if row[7] == "bumper":
			var cols := [Color(1, 0.3, 0.3), Color(0.3, 0.6, 1), Color(1, 0.85, 0.2)]
			for k in 3:
				var p := Vector3((k - 1) * 1.8, 0.15, 0)
				_cyl(b, p, 0.75, 0.35, cols[k])
				_torus(b, p + Vector3(0, 0.1, 0), 0.7, 0.9, BOTTLE)
				_person(b, p + Vector3(0, 0.3, 0), 0.6, cols[k])
		else:
			_boat(b, row)
		var tag := "%s\n%d %s · %s" % [row[0], row[4], "person" if int(row[4]) == 1 else "people", row[5]]
		_label(w, tag, pos + Vector3(0, 2.8, 0), 0.32)
	_label(w, "Same parts, different builds", _polar(11.0, 270.0, 6.0), 0.7)

func _boat(b: Node3D, row: Array) -> void:
	var length: float = row[1]
	var width: float = row[2]
	var bundles: int = row[3]
	var xs: Array = []
	if bundles == 0:	# catamaran: two hulls at the edges
		xs = [-width * 0.4, width * 0.4]
	else:
		for i in bundles:
			xs.append(-width / 2.0 + width / bundles * (i + 0.5))
	var r := minf(width / maxf(xs.size(), 1) * 0.42, 0.32)
	for x: float in xs:
		var h := _cyl(b, Vector3(x, 0.12, 0), r, length, BOTTLE)
		h.rotation_degrees = Vector3(90, 0, 0)
	_box(b, Vector3(0, 0.12 + r + 0.05, 0), Vector3(width, 0.1, length * 0.92), WOOD)
	var deck_y := 0.12 + r + 0.1
	var seats: int = row[4]
	var cols := clampi(int(ceil(sqrt(seats * width / maxf(length, 0.1)))), 1, 3)
	var rows := int(ceil(float(seats) / cols))
	for i in seats:
		var cx := (i % cols - (cols - 1) / 2.0) * (width / (cols + 0.5))
		var cz := (i / cols - (rows - 1) / 2.0) * (length * 0.8 / maxf(rows, 1))
		_person(b, Vector3(cx, deck_y, cz), 0.8, Color.from_hsv(_rng.randf(), 0.6, 0.95))
	var canopy: Color = row[6]
	if canopy.a > 0:
		for sx: int in [-1, 1]:
			for sz: int in [-1, 1]:
				_box(b, Vector3(sx * width * 0.45, deck_y + 0.8, sz * length * 0.4), Vector3(0.06, 1.6, 0.06), Color(0.9, 0.9, 0.9))
		_box(b, Vector3(0, deck_y + 1.62, 0), Vector3(width * 1.02, 0.06, length * 0.85), canopy)
	match row[7]:
		"kiosk": _box(b, Vector3(0, deck_y + 0.5, -length * 0.25), Vector3(width * 0.6, 1.0, 1.0), Color(0.95, 0.9, 0.8))
		"crates":
			for k in 4:
				_box(b, Vector3((k % 2 - 0.5) * 0.7, deck_y + 0.25, (k / 2 - 0.5) * 0.9 - 0.5), Vector3(0.6, 0.5, 0.6), Color(0.75, 0.6, 0.35))
		"swan":
			_box(b, Vector3(0, deck_y + 0.7, length * 0.42), Vector3(0.22, 1.4, 0.22), Color(1, 1, 1))
			_sphere(b, Vector3(0, deck_y + 1.45, length * 0.47), 0.22, Color(1, 1, 1))
			_box(b, Vector3(0, deck_y + 1.42, length * 0.47 + 0.25), Vector3(0.1, 0.1, 0.25), Color(1, 0.5, 0.1))
			for sx: int in [-1, 1]:
				_box(b, Vector3(sx * width * 0.5, deck_y + 0.35, -0.2), Vector3(0.1, 0.6, length * 0.6), Color(1, 1, 1))
		"rods":
			for sx: int in [-1, 1]:
				var rod := _box(b, Vector3(sx * width * 0.45, deck_y + 0.9, -length * 0.3), Vector3(0.04, 2.2, 0.04), Color(0.2, 0.2, 0.2))
				rod.rotation_degrees = Vector3(-30, 0, sx * 25)
		"glass":
			_glow_box(b, Vector3(0, deck_y + 0.02, 0), Vector3(width * 0.45, 0.04, length * 0.5), Color(0.2, 0.6, 0.9))
		"led":
			for sx: int in [-1, 1]:
				_glow_box(b, Vector3(sx * width * 0.52, deck_y - 0.05, 0), Vector3(0.06, 0.08, length * 0.9), Color(1, 0.3, 0.9))
			_glow_box(b, Vector3(0, deck_y - 0.05, length * 0.46), Vector3(width, 0.08, 0.06), Color(0.3, 0.9, 1))
	# drive at the stern
	if row[5] == "electric":
		_box(b, Vector3(0, deck_y + 0.15, -length * 0.48), Vector3(0.3, 0.5, 0.3), Color(0.15, 0.15, 0.18))
	elif row[5] == "pedal":
		_cyl(b, Vector3(0, 0.25, -length * 0.5), 0.22, 0.06, Color(0.25, 0.25, 0.28)).rotation_degrees = Vector3(90, 0, 0)

# --- L2: the floating park + camera layer ---

func _level2(w: Node3D) -> void:
	# a ring of floating paths around fleet and park
	var a := 0.0
	while a < 360.0:
		if not (a > 80.0 and a < 100.0):
			var p := _polar(30.0, a, 0.2)
			var m := _box(w, p, Vector3(2.4, 0.35, 1.4), [Color(0.95, 0.85, 0.3), Color(0.3, 0.7, 0.95)][int(a / 6.0) % 2])
			m.rotation.y = -deg_to_rad(a)
		a += 6.0
	_label(w, "Floating paths · add, move, remove modules", _polar(30.0, 20.0, 3.0), 1.0)
	var hub := _polar(34.0, 90.0)
	# drum-and-pallet platforms
	for ang: float in [30.0, 75.0, 105.0, 135.0]:
		_platform(w, _polar(20.0, ang), 4.0)
	# trampoline
	var tp := _polar(23.0, 45.0, 0.45)
	_cyl(w, tp, 2.4, 0.3, Color(0.2, 0.35, 0.9))
	_torus(w, tp + Vector3(0, 0.15, 0), 2.2, 2.6, Color(1, 0.4, 0.3))
	_label(w, "Trampoline", tp + Vector3(0, 2, 0), 0.6)
	# balance beams between platforms
	for k in 3:
		var beam := _box(w, _polar(17.0 + k * 1.4, 55.0 + k * 2.0, 0.6), Vector3(0.3, 0.25, 7.0), Color(0.95, 0.95, 0.95))
		beam.rotation.y = deg_to_rad(-55.0)
	_label(w, "Balance beams", _polar(18.0, 58.0, 2.0), 0.6)
	# slide
	var sp := _polar(20.0, 75.0)
	_box(w, sp + Vector3(0, 2.8, 0), Vector3(1.6, 5.0, 1.6), Color(1, 0.55, 0.2))
	var ramp := _box(w, sp + Vector3(2.4, 2.0, 0), Vector3(5.5, 0.2, 1.2), Color(0.2, 0.75, 0.95))
	ramp.rotation_degrees = Vector3(0, -75, -38)
	_label(w, "Slide", sp + Vector3(0, 6.5, 0), 0.6)
	# climbing wall
	var cw := _polar(20.0, 135.0)
	var wall := _box(w, cw + Vector3(0, 3.5, 0), Vector3(4.0, 6.0, 0.5), Color(0.55, 0.35, 0.85))
	wall.rotation.y = deg_to_rad(-135.0)
	for k in 14:
		_sphere(wall, Vector3(_rng.randf_range(-1.7, 1.7), _rng.randf_range(-2.7, 2.7), 0.3), 0.12, Color.from_hsv(_rng.randf(), 0.8, 1))
	_label(w, "Climbing wall", cw + Vector3(0, 7.5, 0), 0.6)
	# swim area buoys
	var sw := _polar(21.0, 160.0)
	for k in 24:
		_sphere(w, sw + Vector3(cos(k * TAU / 24.0), 0.1, sin(k * TAU / 24.0)) * 5.0, 0.25, Color(1, 0.35, 0.2))
	_label(w, "Swim area", sw + Vector3(0, 1.5, 0), 0.6)
	# tunnel
	var tu := _polar(25.0, 98.0, 0.9)
	var tube := _cyl(w, tu, 1.2, 6.0, Color(0.3, 0.85, 0.55))
	tube.rotation = Vector3(deg_to_rad(90), -deg_to_rad(98.0), 0)
	_label(w, "Tunnel", tu + Vector3(0, 2.5, 0), 0.6)
	# floating cinema
	var ci := _polar(23.0, 8.0)
	_platform(w, ci, 6.0)
	var screen := _glow_box(w, ci + Vector3(0, 3.6, 0), Vector3(0.3, 3.6, 6.0), Color(0.85, 0.88, 0.95))
	screen.rotation.y = -deg_to_rad(8.0)
	_label(w, "Floating cinema", ci + Vector3(0, 6.5, 0), 0.6)
	# events stage with lights that come on at night
	var st := _polar(26.0, 120.0)
	_platform(w, st, 6.0)
	var back := _box(w, st + Vector3(0, 2.5, 0) + _polar(2.6, 120.0), Vector3(0.3, 3.5, 6.0), Color(0.15, 0.15, 0.2))
	back.rotation.y = -deg_to_rad(120.0)
	for k in 5:
		var lamp := _box(w, st + Vector3(0, 4.4, 0) + _polar(2.4, 120.0) + _polar((k - 2) * 1.2, 210.0), Vector3(0.35, 0.35, 0.35), Color.WHITE)
		lamp.material_override = _night_mat
	_label(w, "Events stage", st + Vector3(0, 6.0, 0), 0.6)
	# dock station: rentals, lifeguard, camera hub
	_box(w, hub + Vector3(0, 0.3, 0), Vector3(10, 0.4, 5), WOOD)
	_box(w, hub + Vector3(-2, 1.8, 0), Vector3(4, 2.6, 3.5), Color(0.95, 0.95, 0.92))
	_box(w, hub + Vector3(-2, 3.2, 0), Vector3(4.6, 0.25, 4.2), Color(0.1, 0.55, 0.65))
	_box(w, hub + Vector3(3, 2.5, 0), Vector3(0.3, 4.0, 0.3), Color(0.9, 0.2, 0.2))
	_box(w, hub + Vector3(3, 4.5, 0), Vector3(1.4, 0.2, 1.4), Color(0.9, 0.2, 0.2))
	var hub_top := hub + Vector3(-2, 4.2, 0)
	_sphere(w, hub_top, 0.5, CYAN, true)
	_label(w, "Dock station · rentals · lifeguard · camera hub", hub + Vector3(0, 7, 0), 0.8)
	# cameras: dots on boats and attractions, beams to the hub
	for p: Vector3 in [_polar(23.0, 45.0, 1.0), _polar(20.0, 75.0, 5.6), _polar(20.0, 135.0, 6.8), _polar(21.0, 160.0, 1.0), _polar(15.0, 250.0, 1.2), _polar(16.0, 300.0, 1.2), _polar(30.0, 0.0, 1.0), _polar(23.0, 8.0, 5.0)]:
		_sphere(w, p, 0.25, CYAN, true)
		_arc(w, p, hub_top, 3.0, 0.05, CYAN)
	# 360 camera on a central platform pole
	var c360 := _polar(20.0, 105.0)
	_box(w, c360 + Vector3(0, 2.5, 0), Vector3(0.15, 4.0, 0.15), Color(0.2, 0.2, 0.2))
	_sphere(w, c360 + Vector3(0, 4.6, 0), 0.35, CYAN, true)
	_label(w, "Every ride = a video", hub_top + Vector3(0, 5.5, 0), 1.0)
	# the guest's phone at the dock
	var phone := Node3D.new()
	w.add_child(phone)
	phone.position = hub + Vector3(2.5, 2.6, 2.6)
	phone.rotation_degrees = Vector3(-30, -15, 0)
	phone.scale = Vector3.ONE * 1.8
	_box(phone, Vector3.ZERO, Vector3(1.0, 1.8, 0.08), Color(0.06, 0.06, 0.08))
	_glow_box(phone, Vector3(0, 0.05, 0.05), Vector3(0.85, 1.45, 0.02), CYAN.darkened(0.2))
	_label(w, "Your highlight video, before you're dry", hub + Vector3(2.5, 4.2, 2.6), 0.6, CYAN)

func _platform(w: Node3D, p: Vector3, s: float) -> void:
	for dx: int in [-1, 1]:
		for dz: int in [-1, 1]:
			var d := _cyl(w, p + Vector3(dx * s * 0.28, 0.15, dz * s * 0.28), 0.45, 1.1, Color(0.2, 0.45, 0.8))
			d.rotation_degrees = Vector3(90, 0, 0)
	_box(w, p + Vector3(0, 0.7, 0), Vector3(s, 0.18, s), WOOD)

# --- L3: one lake, many takes ---

func _level3(w: Node3D) -> Array:
	var tops := []
	for row in OPERATORS:
		var ang: float = row[3]
		var col: Color = row[2]
		var land := _polar(LAKE_R + 12.0, ang)
		var yaw := -deg_to_rad(ang)
		_box(w, land + Vector3(0, 3, 0), Vector3(8, 6, 12), Color(0.93, 0.92, 0.88)).rotation.y = yaw
		_window_band(w, land + Vector3(0, 3.6, 0), Vector3(8.1, 0.9, 12.1), yaw)
		_box(w, land + Vector3(0, 6.3, 0), Vector3(9, 0.6, 13), col).rotation.y = yaw
		_box(w, _polar(LAKE_R - 2.0, ang, 0.3), Vector3(12, 0.3, 2), WOOD).rotation.y = yaw
		# their own mini park on the water
		for k in 5:
			var mp := _polar(LAKE_R - 10.0 - (k % 2) * 3.0, ang + (k - 2) * 3.0, 0.3)
			_box(w, mp, Vector3(2.4, 0.5, 2.4), col.lerp(Color.WHITE, 0.15 * (k % 2))).rotation.y = yaw
		for k in 2:
			_boat_small(w, _polar(LAKE_R - 18.0, ang + (k * 2 - 1) * 4.0), col)
		var top := land + Vector3(0, 22, 0)
		_cyl(w, land + Vector3(0, 14, 0), 0.25, 16, Color(0.9, 0.9, 0.9))
		_sphere(w, top, 1.0, col, true)
		_label(w, "%s\n%s" % [row[0], row[1]], top + Vector3(0, 4.5, 0), 2.2, col.lightened(0.4))
		tops.append([top, col])
	_label(w, "Same kit. Six different businesses.", Vector3(0, 30, -LAKE_R * 0.35), 3.2)
	# regatta: start line, buoys, racing boats
	var rc := _polar(50.0, 318.0)
	var across := _polar(1.0, 318.0 + 90.0)
	for s: int in [-1, 1]:
		_box(w, rc + across * s * 7.0 + Vector3(0, 2.5, 0), Vector3(0.3, 5.0, 0.3), Color(0.95, 0.95, 0.95))
	var banner := _box(w, rc + Vector3(0, 4.6, 0), Vector3(14.0, 0.9, 0.15), Color(1, 0.3, 0.3))
	banner.rotation.y = -deg_to_rad(318.0 + 90.0)
	for k in 8:
		_sphere(w, _polar(50.0 - 6.0 - k * 4.0, 318.0 + sin(k) * 6.0, 0.3), 0.5, Color(1, 0.55, 0.1))
	for k in 4:
		_boat_small(w, rc + across * (k - 1.5) * 3.2 + _polar(2.0, 318.0 + 180.0), Color.from_hsv(k * 0.22, 0.75, 1.0))
	_label(w, "Regatta weekend", rc + Vector3(0, 8.0, 0), 2.0)
	return tops

func _boat_small(w: Node3D, p: Vector3, col: Color) -> void:
	var h := _cyl(w, p + Vector3(-0.6, 0.2, 0), 0.35, 3.0, BOTTLE)
	h.rotation_degrees = Vector3(90, 0, 0)
	var h2 := _cyl(w, p + Vector3(0.6, 0.2, 0), 0.35, 3.0, BOTTLE)
	h2.rotation_degrees = Vector3(90, 0, 0)
	_box(w, p + Vector3(0, 0.6, 0), Vector3(1.8, 0.12, 2.8), col)
	var led := _box(w, p + Vector3(0, 0.5, 0), Vector3(1.9, 0.06, 2.9), Color.WHITE)
	led.material_override = _night_mat

# --- L4: town, shops, flows, build-off, urban renewal ---

func _level4(w: Node3D) -> Array:
	var tops := []
	# filler town blocks, with windows that light up at night
	for k in 140:
		var ang := _rng.randf_range(-45.0, 45.0)
		var r := _rng.randf_range(122.0, 190.0)
		var p := _polar(r, ang)
		var h := _rng.randf_range(3.0, 12.0)
		var size := Vector3(_rng.randf_range(5, 9), h, _rng.randf_range(5, 9))
		var yaw := -deg_to_rad(ang)
		_box(w, p + Vector3(0, h / 2.0 - 0.5, 0), size, Color(0.82, 0.8, 0.76).darkened(_rng.randf() * 0.25)).rotation.y = yaw
		_window_band(w, p + Vector3(0, h * 0.6, 0), Vector3(size.x + 0.1, minf(h * 0.18, 1.2), size.z + 0.1), yaw)
	# shore road
	for ang in range(-45, 46, 3):
		_box(w, _polar(92.0, ang, -0.05), Vector3(4, 0.12, 5.2), Color(0.3, 0.3, 0.32)).rotation.y = -deg_to_rad(float(ang))
	for row in SHOPS:
		var p := _polar(row[2], row[1])
		var yaw := -deg_to_rad(float(row[1]))
		_box(w, p + Vector3(0, 2.5, 0), Vector3(9, 5, 9), Color(0.95, 0.94, 0.9)).rotation.y = yaw
		_window_band(w, p + Vector3(0, 2.8, 0), Vector3(9.1, 0.9, 9.1), yaw)
		_box(w, p + Vector3(0, 5.3, 0), Vector3(10, 0.6, 10), row[3]).rotation.y = yaw
		_label(w, row[0], p + Vector3(0, 10, 0), 2.4, (row[3] as Color).lightened(0.4))
		tops.append([p + Vector3(0, 6, 0), row[3]])
	# build-off weekend at the hardware store: a tent and boats half built
	var bo := _polar(86.0, -24.0)
	for k in 2:
		var tent := _cyl(w, bo + _polar(4.0, -24.0 + 90.0 * (k * 2 - 1), 2.0), 0.0, 4.0, Color(1, 0.85, 0.3) if k == 0 else Color(1, 0.4, 0.3), 4)
		(tent.mesh as CylinderMesh).bottom_radius = 3.2
	for k in 3:
		var hb := _cyl(w, bo + _polar(2.5, -24.0 + 180.0 + (k - 1) * 30.0, 0.4), 0.35, 3.0, BOTTLE)
		hb.rotation = Vector3(deg_to_rad(90), -deg_to_rad(-24.0 + 90.0), 0)
	_label(w, "Build-off weekend", bo + Vector3(0, 7.0, 0), 2.0, GOLD)
	# bottle flow: streets -> collection -> workshop -> water
	var chain := [_polar(160.0, -20.0, 1.0), _polar(140.0, -15.0, 1.0), _polar(112.0, -12.0, 1.0), _polar(100.0, 0.0, 1.0), _polar(LAKE_R - 4.0, 0.0, 1.0), _polar(40.0, 0.0, 1.0)]
	var flow := Node3D.new()
	w.add_child(flow)
	for i in chain.size() - 1:
		for t in 6:
			_sphere(flow, (chain[i] as Vector3).lerp(chain[i + 1], t / 6.0), 0.8, CYAN, true)
	_register(flow)
	_label(w, "Bottles in → boats out", _polar(130.0, -5.0, 14.0), 3.0, CYAN)
	_label(w, "Upsells: highlight video · drone · night LED ride · named boat", _polar(LAKE_R - 6.0, 20.0, 16.0), 2.2)
	_label(w, "Up-builds: canopy → motor → lights → sound → glass bottom", _polar(LAKE_R - 6.0, -25.0, 16.0), 2.2)
	_renewal(w)
	return tops

func _renewal(w: Node3D) -> void:
	var ang := 50.0
	var yaw := -deg_to_rad(ang)
	# canal: renewed half near the lake, grey half further out
	for k in 10:
		var r := LAKE_R + 6.0 + k * 10.0
		var renewed := k < 5
		_box(w, _polar(r, ang, -0.02), Vector3(10.5, 0.1, 10.5), WATER if renewed else Color(0.32, 0.3, 0.22)).rotation.y = yaw
		var side := Vector3(cos(deg_to_rad(ang + 90.0)), 0, sin(deg_to_rad(ang + 90.0)))
		for s: int in [-1, 1]:
			var bp := _polar(r, ang) + side * s * 11.0
			if renewed:
				_box(w, bp + Vector3(0, 1.5, 0), Vector3(6, 3, 6), Color.from_hsv(_rng.randf(), 0.45, 0.95)).rotation.y = yaw
				_window_band(w, bp + Vector3(0, 1.8, 0), Vector3(6.1, 0.6, 6.1), yaw)
				_sphere(w, bp + side * s * -3.5 + Vector3(0, 1.0, 0), 1.2, Color(0.25, 0.65, 0.3))
			else:
				var d := _box(w, bp + Vector3(0, 2.5, 0), Vector3(7, 5, 7), Color(0.35, 0.34, 0.33))
				d.rotation = Vector3(0, yaw, deg_to_rad(_rng.randf_range(-4, 4)))
		if renewed:
			# floating gardens and a walkway
			_disc(w, _polar(r, ang, 0.2) + side * 2.5, 1.8, 0.3, Color(0.3, 0.7, 0.3))
			_box(w, _polar(r, ang, 0.25) - side * 2.5, Vector3(2.0, 0.2, 9.5), WOOD).rotation.y = yaw
			if k % 2 == 0:
				_box(w, _polar(r, ang, 1.0), Vector3(2.5, 1.6, 2.5), Color.from_hsv(_rng.randf(), 0.7, 1.0)).rotation.y = yaw
		elif k == 7:
			var pier := _box(w, _polar(r, ang, 0.3), Vector3(3, 0.3, 8), Color(0.3, 0.25, 0.2))
			pier.rotation = Vector3(deg_to_rad(8), yaw, deg_to_rad(6))
	_label(w, "Urban renewal: the forgotten waterfront comes back", _polar(LAKE_R + 30.0, ang, 18.0), 3.0, Color(0.6, 1.0, 0.6))
	_label(w, "before", _polar(LAKE_R + 78.0, ang, 10.0), 2.5, Color(0.7, 0.7, 0.7))
	_label(w, "after", _polar(LAKE_R + 14.0, ang, 10.0), 2.5, Color(0.6, 1.0, 0.6))

func _window_band(w: Node3D, pos: Vector3, size: Vector3, yaw: float) -> void:
	var b := _box(w, pos, size, Color.WHITE)
	b.material_override = _night_mat
	b.rotation.y = yaw

# --- L5 network + L6 many places ---

func _level5_6(w: Node3D, pylons: Array, shops: Array) -> void:
	_lvl = 5
	var commons := Vector3(0, 55, 0)
	var core := Node3D.new()
	w.add_child(core)
	_sphere(core, commons, 4.0, Color(1, 1, 1), true)
	_torus(core, commons, 6.0, 6.6, CYAN, true)
	_register(core)
	_label(w, "Commons: shared designs · training · bookings · content · community", commons + Vector3(0, 9, 0), 4.0, CYAN)
	for p in pylons:
		_arc(w, p[0], commons, 18.0, 0.35, p[1])
	for s in shops:
		_arc(w, s[0], commons, 25.0, 0.3, s[1])
	_label(w, "One improvement → every operator", Vector3(55, 70, 40), 4.0)
	_lvl = 6
	var hubs := []
	for row in PLACES:
		var c := _polar(row[2], row[1])
		var size: float = row[3]
		var tint: Color = row[4]
		var hex := _cyl(w, c + Vector3(0, -1.0, 0), size, 3.0, GRASS.lerp(tint, 0.15), 6)
		hex.rotation.y = deg_to_rad(_rng.randf_range(0, 60))
		_water(w, c + Vector3(0, 0.55, 0), size * 0.55)
		# operators on its shore
		var n := int(clampf(size / 10.0, 2, 8))
		for k in n:
			var a := k * 360.0 / n + _rng.randf_range(-10, 10)
			var p := c + _polar(size * 0.72, a, 0.5)
			var h := size * 0.06 + 1.5
			_box(w, p + Vector3(0, h / 2.0, 0), Vector3(size * 0.08 + 2, h, size * 0.08 + 2), Color.from_hsv(_rng.randf(), 0.55, 0.95))
			_window_band(w, p + Vector3(0, h * 0.6, 0), Vector3(size * 0.08 + 2.1, h * 0.2, size * 0.08 + 2.1), 0.0)
			_box(w, c + _polar(size * 0.4, a, 0.9), Vector3(size * 0.05 + 1, 0.4, size * 0.05 + 1), BOTTLE)
		if row[0] == "City waterfront":
			for k in 30:
				var p := c + _polar(_rng.randf_range(size * 0.62, size * 0.95), _rng.randf_range(0, 360), 0)
				var h := _rng.randf_range(6, 30)
				_box(w, p + Vector3(0, h / 2.0, 0), Vector3(5, h, 5), Color(0.8, 0.8, 0.85))
				_window_band(w, p + Vector3(0, h * 0.6, 0), Vector3(5.1, h * 0.3, 5.1), 0.0)
		# self-governed: a council ring; connected: a hub up high
		var hub := c + Vector3(0, 40.0 + size * 0.2, 0)
		_torus(w, c + Vector3(0, 3.0, 0), size * 1.02, size * 1.06, tint, true)
		_sphere(w, hub, 2.5, tint, true)
		_label(w, "%s\nself-governed · connected" % row[0], hub + Vector3(0, 12, 0), 9.0, tint.lightened(0.3))
		_arc(w, hub, commons, 60.0, 0.9, tint)
		hubs.append([hub, tint])
	for i in hubs.size():
		var a: Array = hubs[i]
		var b: Array = hubs[(i + 1) % hubs.size()]
		_arc(w, a[0], b[0], 50.0, 0.6, (a[1] as Color).lerp(b[1], 0.5))
	_label(w, "Our lake", Vector3(-LAKE_R, 40, LAKE_R), 8.0)
	_torus(w, Vector3(0, 0.5, 0), 205.0, 207.0, Color(0.85, 0.9, 0.95), false)
	_lvl = 7
	_content(w, hubs, commons)

# --- L7 content: ride → video → shared → seen → visit → ride ---
# A halo of phone cards above everything is the world watching. Cyan (content) rises from every
# place to the halo; gold dots (visitors, bookings) come back down to the water.

func _content(w: Node3D, hubs: Array, commons: Vector3) -> void:
	var n := 36
	var halo_r := 560.0
	var halo_y := 190.0
	var cards := []
	var tints := [CYAN, GOLD, Color(1.0, 0.35, 0.7), Color(0.4, 0.9, 0.5), Color(0.6, 0.45, 1.0), Color(1.0, 0.55, 0.2)]
	for i in n:
		var p := _polar(halo_r, i * 360.0 / n, halo_y + sin(i * 1.7) * 18.0)
		var card := Node3D.new()
		w.add_child(card)
		card.position = p
		card.look_at(Vector3(0, halo_y - 60.0, 0))
		var tint: Color = tints[i % tints.size()]
		_box(card, Vector3.ZERO, Vector3(18, 32, 1.0), Color(0.06, 0.06, 0.08))
		for side: float in [-1.0, 1.0]:	# double-sided, so the near cards read too
			_glow_box(card, Vector3(0, 1.5, 0.6 * side), Vector3(15.5, 24, 0.3), tint.darkened(0.25))
			_glow_box(card, Vector3(0, 1.5, 0.8 * side), Vector3(4, 4, 0.3), Color(1, 1, 1))	# play button
			_glow_box(card, Vector3(-3, -12.5, 0.6 * side), Vector3(9, 1.2, 0.3), Color(0.9, 0.9, 0.9))	# caption bar
			_glow_box(card, Vector3(5.5, -12.5, 0.6 * side), Vector3(2, 2, 0.3), Color(1, 0.3, 0.4))	# like
		_register(card)
		cards.append(p)
	# content up: every place, and our commons, posts to the world
	var sources := [commons]
	for h in hubs:
		sources.append(h[0])
	for s: Vector3 in sources:
		var best := 0
		for i in n:
			if (cards[i] as Vector3).distance_to(s) < (cards[best] as Vector3).distance_to(s):
				best = i
		for k in [-1, 0, 1]:
			_arc(w, s, cards[(best + k + n) % n], 40.0, 0.7, CYAN)
	# visitors and bookings down: dotted gold arcs from the halo to the water of each place
	var targets := [_polar(LAKE_R + 10.0, 200.0, 1.0)]	# our lake: the hotel's dock
	for h in hubs:
		targets.append(Vector3((h[0] as Vector3).x, 3, (h[0] as Vector3).z))
	for i in targets.size():
		_dots(w, cards[(i * 6 + 3) % n], targets[i], 80.0, 2.2, GOLD)
	_label(w, "The world watching: every place is a channel", Vector3(0, halo_y + 70.0, -halo_r), 26.0, CYAN)
	_label(w, "ride → video → shared → seen → visit → ride", Vector3(0, halo_y + 40.0, 0), 22.0, GOLD)
	_label(w, "content out", _polar(300.0, 120.0, 130.0), 16.0, CYAN)
	_label(w, "visitors & bookings in", _polar(300.0, 300.0, 120.0), 16.0, GOLD)
	# the park's clips going to the town's video studio
	var studio := _polar(112.0, 12.0, 6.0)
	_dots(w, _polar(34.0, 90.0, 4.2) + Vector3(-2, 0, 0), studio, 25.0, 0.3, CYAN)
	_label(w, "Clips → editors & creators → channels", studio + Vector3(0, 16, 0), 2.4, CYAN)

# --- camera setups: the zoom stops ---

func _setups() -> void:
	_setup("l0_bottle", Vector3(1.4, 0.7, 2.0), Vector3(0.3, 0.05, 0), 45)
	_setup("l1_fleet", Vector3(0, 11, 13), Vector3(0, 0, -11), 52)
	_setup("l2_park", Vector3(-10, 40, 62), Vector3(0, 0, 8), 50)
	_setup("l3_lake", Vector3(-30, 120, 175), Vector3(0, 0, 0), 50)
	_setup("l4_town", Vector3(-80, 170, 230), Vector3(55, 0, 15), 50)
	_setup("l5_network", Vector3(-120, 280, 360), Vector3(20, 25, 0), 50)
	_setup("l6_places", Vector3(-250, 650, 820), Vector3(0, 0, 0), 50)
	_setup("l7_world", Vector3(-380, 820, 1350), Vector3(0, 90, 0), 50)
	var top := Camera3D.new()
	top.name = "top"
	top.projection = Camera3D.PROJECTION_ORTHOGONAL
	top.size = 1300.0
	top.far = 5000.0
	$Setups.add_child(top)
	top.look_at_from_position(Vector3(0, 1500, 0), Vector3.ZERO, Vector3(0, 0, -1))
	_zoom = Camera3D.new()
	_zoom.name = "zoom"
	$Setups.add_child(_zoom)
	var s0: Array = _stops["l0_bottle"]
	_place_zoom(s0[0], s0[1], s0[2])

func _setup(id: String, pos: Vector3, target: Vector3, fov: float) -> void:
	var c := Camera3D.new()
	c.name = id
	c.fov = fov
	c.near = 0.02 if pos.length() < 5.0 else 0.2
	c.far = 5000.0
	$Setups.add_child(c)
	c.look_at_from_position(pos, target)
	_stops[id] = [pos, target, fov]

# --- primitives ---

func _polar(r: float, deg: float, y := 0.0) -> Vector3:
	return Vector3(cos(deg_to_rad(deg)) * r, y, sin(deg_to_rad(deg)) * r)

func _mat(col: Color, glow := false) -> StandardMaterial3D:
	var key := "%s%s" % [col.to_html(), glow]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 0.75
	if col.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.15
		m.metallic_specular = 0.9
	if glow:
		m.emission_enabled = true
		m.emission = col
		m.emission_energy_multiplier = 2.5
	_mats[key] = m
	return m

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, col: Color, glow := false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = _mat(col, glow)
	mi.position = pos
	parent.add_child(mi)
	return mi

func _box(parent: Node3D, pos: Vector3, size: Vector3, col: Color) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mesh(parent, m, pos, col)

func _glow_box(parent: Node3D, pos: Vector3, size: Vector3, col: Color) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mesh(parent, m, pos, col, true)

func _cyl(parent: Node3D, pos: Vector3, r: float, h: float, col: Color, segs := 24) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = r
	m.bottom_radius = r
	m.height = h
	m.radial_segments = segs
	m.rings = 1
	return _mesh(parent, m, pos, col)

func _disc(parent: Node3D, pos: Vector3, r: float, h: float, col: Color) -> MeshInstance3D:
	return _cyl(parent, pos, r, h, col, 96)

func _sphere(parent: Node3D, pos: Vector3, r: float, col: Color, glow := false) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = r
	m.height = r * 2.0
	m.radial_segments = 16
	m.rings = 8
	return _mesh(parent, m, pos, col, glow)

func _torus(parent: Node3D, pos: Vector3, inner: float, outer: float, col: Color, glow := false) -> MeshInstance3D:
	var m := TorusMesh.new()
	m.inner_radius = inner
	m.outer_radius = outer
	m.rings = 96
	m.ring_segments = 8
	return _mesh(parent, m, pos, col, glow)

func _water(parent: Node3D, pos: Vector3, r: float) -> void:
	var mi := _disc(parent, pos, r, 0.1, WATER)
	var m := StandardMaterial3D.new()
	m.albedo_color = WATER
	m.roughness = 0.08
	m.metallic = 0.35
	mi.material_override = m

func _person(parent: Node3D, pos: Vector3, scale_: float, col: Color) -> void:
	_cyl(parent, pos + Vector3(0, 0.3 * scale_, 0), 0.14 * scale_, 0.6 * scale_, col, 10)
	_sphere(parent, pos + Vector3(0, 0.72 * scale_, 0), 0.13 * scale_, Color(0.85, 0.66, 0.5))

# A glowing arc from a to b, bulging up by `lift`, as tube segments (one node, for reveal).
func _arc(parent: Node3D, a: Vector3, b: Vector3, lift: float, r: float, col: Color) -> void:
	var arc := Node3D.new()
	parent.add_child(arc)
	var mid := (a + b) / 2.0 + Vector3(0, lift, 0)
	var segs := 16
	var prev := a
	for i in range(1, segs + 1):
		var t := float(i) / segs
		var p := a.lerp(mid, t).lerp(mid.lerp(b, t), t)
		var d := p - prev
		var seg_len := d.length()
		if seg_len > 0.001:
			var m := CylinderMesh.new()
			m.top_radius = r
			m.bottom_radius = r
			m.height = seg_len
			m.radial_segments = 6
			m.rings = 1
			var mi := _mesh(arc, m, (p + prev) / 2.0, col, true)
			var y := d / seg_len
			var x := y.cross(Vector3.RIGHT if absf(y.dot(Vector3.UP)) > 0.95 else Vector3.UP).normalized()
			mi.basis = Basis(x, y, x.cross(y).normalized()).orthonormalized()
			mi.position = (p + prev) / 2.0
		prev = p
	_register(arc)

# A dotted arc (spheres), for flows that aren't the network: visitors, clips.
func _dots(parent: Node3D, a: Vector3, b: Vector3, lift: float, r: float, col: Color) -> void:
	var dots := Node3D.new()
	parent.add_child(dots)
	var mid := (a + b) / 2.0 + Vector3(0, lift, 0)
	var count := clampi(int(a.distance_to(b) / (r * 6.0)), 6, 40)
	for i in range(1, count):
		var t := float(i) / count
		_sphere(dots, a.lerp(mid, t).lerp(mid.lerp(b, t), t), r, col, true)
	_register(dots)

func _label(parent: Node3D, text: String, pos: Vector3, height: float, col := Color.WHITE) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = 96
	l.outline_size = 22
	l.outline_modulate = Color(0, 0, 0, 0.85)
	l.modulate = col
	l.pixel_size = height / 96.0
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.position = pos
	l.set_meta("h", height)
	parent.add_child(l)
	_labels.append(l)
	_register(l)
