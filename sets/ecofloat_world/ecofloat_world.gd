# ecofloat_world - the EcoFloat showcase world: one diorama nested in rings around a single
# bottle, so a camera that only pulls back tells the whole story (design note in Vault1:
# EcoFloat - Showcase video (zoom-out)). Greybox: everything is built here from primitives
# out of the tables below; add a boat, operator, shop or place by adding a row.
#   L0 bottle · L1 fleet · L2 park · L3 lake of operators · L4 town, shops, urban renewal
#   L5 network to a shared commons · L6 many places, big and small · L7 society (light only)
# Setups l0..l6 and top are the zoom stops.
extends StageSet

const BOTTLE := Color(0.55, 0.88, 0.97, 0.7)
const WOOD := Color(0.6, 0.43, 0.27)
const WATER := Color(0.1, 0.4, 0.52)
const GRASS := Color(0.4, 0.56, 0.3)
const SAND := Color(0.82, 0.74, 0.55)
const MAP := Color(0.07, 0.11, 0.18)
const CYAN := Color(0.3, 0.95, 1.0)
const GOLD := Color(1.0, 0.78, 0.25)

const LAKE_R := 75.0

# L1: name, length, width, bundles, seats, drive, canopy color (alpha 0 = none), extra
const BOATS := [
	["Solo", 2.2, 1.0, 2, 1, "pedal", Color(0, 0, 0, 0), ""],
	["Kayak racer", 3.0, 0.6, 1, 1, "paddle", Color(0, 0, 0, 0), ""],
	["Duo", 2.6, 1.4, 2, 2, "pedal", Color(0, 0, 0, 0), ""],
	["Family raft", 3.4, 2.4, 3, 4, "pedal", Color(1.0, 0.6, 0.2), ""],
	["Catamaran", 4.2, 2.4, 0, 3, "electric", Color(0, 0, 0, 0), ""],
	["Party barge", 6.0, 3.0, 4, 10, "electric", Color(0.95, 0.3, 0.5), ""],
	["Floating cafe", 4.0, 3.0, 3, 2, "electric", Color(0.3, 0.75, 0.5), "kiosk"],
	["Utility", 4.5, 2.2, 3, 1, "electric", Color(0, 0, 0, 0), "crates"],
	["Bumper boats", 0.0, 0.0, 0, 3, "paddle", Color(0, 0, 0, 0), "bumper"],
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
]

# L6: other places, big and small: name, angle, distance, size, tint.
const PLACES := [
	["City waterfront", 30.0, 400.0, 80.0, Color(0.95, 0.75, 0.3)],
	["River town", 90.0, 340.0, 45.0, Color(0.4, 0.85, 0.6)],
	["Lake Atitlan", 150.0, 380.0, 75.0, Color(0.4, 0.6, 1.0)],
	["Village pond", 210.0, 310.0, 30.0, Color(1.0, 0.55, 0.3)],
	["Coast", 270.0, 400.0, 65.0, Color(0.3, 0.9, 0.95)],
	["School pool", 330.0, 300.0, 22.0, Color(0.95, 0.4, 0.8)],
]

var _mats := {}
var _rng := RandomNumberGenerator.new()

func _ready() -> void:
	_rng.seed = 7
	_environment()
	var world := Node3D.new()
	world.name = "World"
	add_child(world)
	_ground(world)
	_level0(world)
	_level1(world)
	_level2(world)
	var pylons := _level3(world)
	var shop_tops := _level4(world)
	_level5_6(world, pylons, shop_tops)
	_setups()

# --- environment ---

func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.25, 0.45, 0.75)
	sm.sky_horizon_color = Color(0.95, 0.78, 0.6)
	sm.ground_horizon_color = Color(0.9, 0.75, 0.6)
	sm.ground_bottom_color = MAP
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.08
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -35, 0)
	sun.light_color = Color(1.0, 0.9, 0.78)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 900.0
	add_child(sun)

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
	var cap := _cyl(b, Vector3(0, 0.15, 0), 0.015, 0.03, Color(0.2, 0.5, 0.9))
	cap.rotation = Vector3.ZERO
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
		var ang := lerpf(205.0, 335.0, float(i) / (n - 1))
		var pos := _polar(10.0 + float(row[1]) * 0.5, ang)
		var yaw := atan2(pos.x, pos.z)
		var b := Node3D.new()
		w.add_child(b)
		b.position = pos
		b.rotation.y = yaw
		if row[7] == "bumper":
			for k in 3:
				var p := Vector3((k - 1) * 1.8, 0.15, 0)
				_cyl(b, p, 0.75, 0.35, [Color(1, 0.3, 0.3), Color(0.3, 0.6, 1), Color(1, 0.85, 0.2)][k])
				_torus(b, p + Vector3(0, 0.1, 0), 0.7, 0.9, BOTTLE)
				_person(b, p + Vector3(0, 0.3, 0), 0.6, [Color(1, 0.3, 0.3), Color(0.3, 0.6, 1), Color(1, 0.85, 0.2)][k])
		else:
			_boat(b, row)
		var tag := "%s · %d %s · %s" % [row[0], row[4], "person" if int(row[4]) == 1 else "people", row[5]]
		_label(w, tag, pos + Vector3(0, 2.6, 0), 0.32)
	_label(w, "Same parts, different builds", _polar(9.0, 270.0, 6.0), 0.6)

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
	var cols := int(ceil(sqrt(seats * width / maxf(length, 0.1))))
	cols = clampi(cols, 1, 3)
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
		var p := _polar(20.0, ang)
		_platform(w, p, 4.0)
	# trampoline
	var tp := _polar(23.0, 45.0, 0.45)
	_cyl(w, tp, 2.4, 0.3, Color(0.2, 0.35, 0.9))
	_torus(w, tp + Vector3(0, 0.15, 0), 2.2, 2.6, Color(1, 0.4, 0.3))
	_label(w, "Trampoline", tp + Vector3(0, 2, 0), 0.6)
	# balance beams between platforms
	for k in 3:
		var bp := _polar(17.0 + k * 1.4, 55.0 + k * 2.0, 0.6)
		var beam := _box(w, bp, Vector3(0.3, 0.25, 7.0), Color(0.95, 0.95, 0.95))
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
		var hold := _sphere(wall, Vector3(_rng.randf_range(-1.7, 1.7), _rng.randf_range(-2.7, 2.7), 0.3), 0.12, Color.from_hsv(_rng.randf(), 0.8, 1))
		hold.top_level = false
	_label(w, "Climbing wall", cw + Vector3(0, 7.5, 0), 0.6)
	# swim area buoys
	var sw := _polar(21.0, 160.0)
	for k in 24:
		_sphere(w, sw + Vector3(cos(k * TAU / 24.0), 0.1, sin(k * TAU / 24.0)) * 5.0, 0.25, Color(1, 0.35, 0.2))
	_label(w, "Swim area", sw + Vector3(0, 1.5, 0), 0.6)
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
	for p: Vector3 in [_polar(23.0, 45.0, 1.0), _polar(20.0, 75.0, 5.6), _polar(20.0, 135.0, 6.8), _polar(21.0, 160.0, 1.0), _polar(12.0, 250.0, 1.2), _polar(13.0, 300.0, 1.2), _polar(30.0, 0.0, 1.0)]:
		_sphere(w, p, 0.25, CYAN, true)
		_arc(w, p, hub_top, 3.0, 0.05, CYAN)
	# 360 camera on a central platform pole
	var c360 := _polar(20.0, 105.0)
	_box(w, c360 + Vector3(0, 2.5, 0), Vector3(0.15, 4.0, 0.15), Color(0.2, 0.2, 0.2))
	_sphere(w, c360 + Vector3(0, 4.6, 0), 0.35, CYAN, true)
	_label(w, "Every ride = a video", hub_top + Vector3(0, 5.5, 0), 1.0)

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
		var bld := _box(w, land + Vector3(0, 3, 0), Vector3(8, 6, 12), Color(0.93, 0.92, 0.88))
		bld.rotation.y = yaw
		var roof := _box(w, land + Vector3(0, 6.3, 0), Vector3(9, 0.6, 13), col)
		roof.rotation.y = yaw
		var dock := _box(w, _polar(LAKE_R - 2.0, ang, 0.3), Vector3(12, 0.3, 2), WOOD)
		dock.rotation.y = yaw
		# their own mini park on the water
		for k in 5:
			var mp := _polar(LAKE_R - 10.0 - (k % 2) * 3.0, ang + (k - 2) * 3.0, 0.3)
			var m := _box(w, mp, Vector3(2.4, 0.5, 2.4), col.lerp(Color.WHITE, 0.15 * (k % 2)))
			m.rotation.y = yaw
		for k in 2:
			_boat_small(w, _polar(LAKE_R - 18.0, ang + (k * 2 - 1) * 4.0), col)
		var top := land + Vector3(0, 22, 0)
		_cyl(w, land + Vector3(0, 14, 0), 0.25, 16, Color(0.9, 0.9, 0.9))
		_sphere(w, top, 1.0, col, true)
		_label(w, "%s\n%s" % [row[0], row[1]], top + Vector3(0, 4.5, 0), 2.2, col.lightened(0.4))
		tops.append([top, col])
	_label(w, "Same kit. Six different businesses.", Vector3(0, 30, -LAKE_R * 0.35), 3.2)
	return tops

func _boat_small(w: Node3D, p: Vector3, col: Color) -> void:
	var h := _cyl(w, p + Vector3(-0.6, 0.2, 0), 0.35, 3.0, BOTTLE)
	h.rotation_degrees = Vector3(90, 0, 0)
	var h2 := _cyl(w, p + Vector3(0.6, 0.2, 0), 0.35, 3.0, BOTTLE)
	h2.rotation_degrees = Vector3(90, 0, 0)
	_box(w, p + Vector3(0, 0.6, 0), Vector3(1.8, 0.12, 2.8), col)

# --- L4: town, shops, flows, urban renewal ---

func _level4(w: Node3D) -> Array:
	var tops := []
	# filler town blocks
	for k in 140:
		var ang := _rng.randf_range(-45.0, 45.0)
		var r := _rng.randf_range(122.0, 190.0)
		var p := _polar(r, ang)
		var h := _rng.randf_range(3.0, 12.0)
		var b := _box(w, p + Vector3(0, h / 2.0 - 0.5, 0), Vector3(_rng.randf_range(5, 9), h, _rng.randf_range(5, 9)), Color(0.82, 0.8, 0.76).darkened(_rng.randf() * 0.25))
		b.rotation.y = -deg_to_rad(ang)
	# shore road
	for ang in range(-45, 46, 3):
		_box(w, _polar(92.0, ang, -0.05), Vector3(4, 0.12, 5.2), Color(0.3, 0.3, 0.32)).rotation.y = -deg_to_rad(float(ang))
	for row in SHOPS:
		var p := _polar(row[2], row[1])
		var yaw := -deg_to_rad(float(row[1]))
		_box(w, p + Vector3(0, 2.5, 0), Vector3(9, 5, 9), Color(0.95, 0.94, 0.9)).rotation.y = yaw
		_box(w, p + Vector3(0, 5.3, 0), Vector3(10, 0.6, 10), row[3]).rotation.y = yaw
		_label(w, row[0], p + Vector3(0, 10, 0), 2.4, (row[3] as Color).lightened(0.4))
		tops.append([p + Vector3(0, 6, 0), row[3]])
	# bottle flow: streets -> collection -> workshop -> water
	var col_p := _polar(112.0, -12.0, 1.0)
	var ws_p := _polar(100.0, 0.0, 1.0)
	var chain := [_polar(160.0, -20.0, 1.0), _polar(140.0, -15.0, 1.0), col_p, ws_p, _polar(LAKE_R - 4.0, 0.0, 1.0), _polar(40.0, 0.0, 1.0)]
	for i in chain.size() - 1:
		for t in 6:
			_sphere(w, (chain[i] as Vector3).lerp(chain[i + 1], t / 6.0), 0.8, CYAN, true)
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
		var c := _box(w, _polar(r, ang, -0.02), Vector3(10.5, 0.1, 10.5), WATER if renewed else Color(0.32, 0.3, 0.22))
		c.rotation.y = yaw
		var side := Vector3(cos(deg_to_rad(ang + 90.0)), 0, sin(deg_to_rad(ang + 90.0)))
		for s: int in [-1, 1]:
			var bp := _polar(r, ang) + side * s * 11.0
			if renewed:
				_box(w, bp + Vector3(0, 1.5, 0), Vector3(6, 3, 6), Color.from_hsv(_rng.randf(), 0.45, 0.95)).rotation.y = yaw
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

# --- L5 network + L6 many places ---

func _level5_6(w: Node3D, pylons: Array, shops: Array) -> void:
	var commons := Vector3(0, 55, 0)
	_sphere(w, commons, 4.0, Color(1, 1, 1), true)
	_torus(w, commons, 6.0, 6.6, CYAN, true)
	_label(w, "Commons: shared designs · training · bookings · content · community", commons + Vector3(0, 9, 0), 4.0, CYAN)
	for p in pylons:
		_arc(w, p[0], commons, 18.0, 0.35, p[1])
	for s in shops:
		_arc(w, s[0], commons, 25.0, 0.3, s[1])
	_label(w, "One improvement → every operator", Vector3(55, 70, 40), 4.0)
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
			_box(w, c + _polar(size * 0.4, a, 0.9), Vector3(size * 0.05 + 1, 0.4, size * 0.05 + 1), BOTTLE)
		if row[0] == "City waterfront":
			for k in 30:
				var p := c + _polar(_rng.randf_range(size * 0.62, size * 0.95), _rng.randf_range(0, 360), 0)
				var h := _rng.randf_range(6, 30)
				_box(w, p + Vector3(0, h / 2.0, 0), Vector3(5, h, 5), Color(0.8, 0.8, 0.85))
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
	_label(w, "Our lake", Vector3(0, 0, 0) + Vector3(-LAKE_R, 40, LAKE_R), 8.0)
	_torus(w, Vector3(0, 0.5, 0), 205.0, 207.0, Color(0.85, 0.9, 0.95), false)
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
		var ang := i * 360.0 / n
		var p := _polar(halo_r, ang, halo_y + sin(i * 1.7) * 18.0)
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
		var from: Vector3 = cards[(i * 6 + 3) % n]
		_dots(w, from, targets[i], 80.0, 2.2, GOLD)
	_label(w, "The world watching: every place is a channel", Vector3(0, halo_y + 70.0, -halo_r), 26.0, CYAN)
	_label(w, "ride → video → shared → seen → visit → ride", Vector3(0, halo_y + 40.0, 0), 22.0, GOLD)
	_label(w, "content out", _polar(300.0, 120.0, 130.0), 16.0, CYAN)
	_label(w, "visitors & bookings in", _polar(300.0, 300.0, 120.0), 16.0, GOLD)
	# local scale: the guest's phone at the dock, and the park's clips going to the video studio
	var hub := _polar(34.0, 90.0)
	var phone := Node3D.new()
	w.add_child(phone)
	phone.position = hub + Vector3(2.5, 2.6, 2.6)
	phone.rotation_degrees = Vector3(-30, -15, 0)
	phone.scale = Vector3.ONE * 1.8
	_box(phone, Vector3.ZERO, Vector3(1.0, 1.8, 0.08), Color(0.06, 0.06, 0.08))
	_glow_box(phone, Vector3(0, 0.05, 0.05), Vector3(0.85, 1.45, 0.02), CYAN.darkened(0.2))
	_label(w, "Your highlight video, before you're dry", hub + Vector3(2.5, 4.2, 2.6), 0.6, CYAN)
	var studio := _polar(112.0, 12.0, 6.0)
	_dots(w, hub + Vector3(-2, 4.2, 0), studio, 25.0, 0.3, CYAN)
	_label(w, "Clips → editors & creators → channels", studio + Vector3(0, 16, 0), 2.4, CYAN)

# --- camera setups: the zoom stops ---

func _setups() -> void:
	_setup("l0_bottle", Vector3(1.4, 0.7, 2.0), Vector3(0.3, 0.05, 0), 45)
	_setup("l1_fleet", Vector3(0, 16, 20), Vector3(0, 0, -10), 50)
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

func _setup(id: String, pos: Vector3, target: Vector3, fov: float) -> void:
	var c := Camera3D.new()
	c.name = id
	c.fov = fov
	c.near = 0.02 if pos.length() < 5.0 else 0.2
	c.far = 5000.0
	$Setups.add_child(c)
	c.look_at_from_position(pos, target)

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

# A glowing arc from a to b, bulging up by `lift`, as tube segments.
func _arc(parent: Node3D, a: Vector3, b: Vector3, lift: float, r: float, col: Color) -> void:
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
			var mi := _mesh(parent, m, (p + prev) / 2.0, col, true)
			var y := d / seg_len
			var x := y.cross(Vector3.RIGHT if absf(y.dot(Vector3.UP)) > 0.95 else Vector3.UP).normalized()
			mi.basis = Basis(x, y, x.cross(y).normalized()).orthonormalized()
			mi.position = (p + prev) / 2.0
		prev = p

func _glow_box(parent: Node3D, pos: Vector3, size: Vector3, col: Color) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = size
	return _mesh(parent, m, pos, col, true)

# A dotted arc (spheres), for flows that aren't the network: visitors, clips.
func _dots(parent: Node3D, a: Vector3, b: Vector3, lift: float, r: float, col: Color) -> void:
	var mid := (a + b) / 2.0 + Vector3(0, lift, 0)
	var count := clampi(int(a.distance_to(b) / (r * 6.0)), 6, 40)
	for i in range(1, count):
		var t := float(i) / count
		_sphere(parent, a.lerp(mid, t).lerp(mid.lerp(b, t), t), r, col, true)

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
	parent.add_child(l)
