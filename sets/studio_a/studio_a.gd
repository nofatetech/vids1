# studio_a - a TV studio with a news/talk desk (docs/plan-studio.md §4 slice 1). Built from
# code in real metres, so sizes are easy to change: a 16 x 12 m stage, a 4.8 x 2.7 m LED wall,
# two side screens on stands, a desk with a screen on its front, an anchor chair behind the desk
# and a guest chair beside it, three-point light plus coloured wall washes.
# Camera setups are framed for the render's aspect ratio when the set loads, so the same set
# works wide, vertical and square.
#   Marks:    anchor (seat, behind the desk), guest (seat), wall (standing by the LED wall), center
#   Setups:   master (front, used for its direction), wide, wall, desk, anchor_close, guest_close
#   Surfaces: wall_main, side_l, side_r, desk_front
#   Beacon:   a round light above the LED wall in the accent colour: [cue: beacon on|off|dim]
#             fades on the frame clock (an intro can power it up)
extends "res://domains/studio/studio_set.gd"

const WALL_Z := -3.2
const LED := Vector2(4.8, 2.7)
const LED_BOTTOM := 0.9
const DESK := Vector3(2.6, 0.75, 0.8)       # width, height, depth
const ANCHOR_Z := -0.6
const GUEST := Vector3(1.95, 0, 0.15)

const BEACON_FADE := 1.2         # seconds to power up or down

var _beacon_mat: StandardMaterial3D
var _beacon_light: OmniLight3D
var _beacon := 1.0               # current level 0..1
var _beacon_to := 1.0

func _ready() -> void:
	start_marks = PackedStringArray(["anchor", "guest"])
	max_camera_distance = 9.0
	camera_bounds = AABB(Vector3(-7.5, 0.3, -3.0), Vector3(15, 4.5, 11))
	super._ready()
	_environment()
	_room()
	_desk()
	_chairs()
	_screens()
	_beacon_build()
	_lights()
	_marks()
	_setups()

# --- look ---

func _mat(color: Color, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m

func _box(n: String, size: Vector3, pos: Vector3, mat: Material, rot_y := 0.0, parent: Node = self) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = n
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = deg_to_rad(rot_y)
	parent.add_child(mi)
	return mi

func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.02, 0.02, 0.03)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.32, 0.34, 0.4)
	env.ambient_light_energy = 0.55
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.glow_enabled = true
	env.glow_intensity = 0.35
	env.glow_bloom = 0.04
	env.ssao_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _room() -> void:
	var geo := Node3D.new()
	geo.name = "Room"
	add_child(geo)
	_box("floor", Vector3(16, 0.1, 12), Vector3(0, -0.05, 1.5), _mat(Color(0.07, 0.075, 0.09), 0.28, 0.25), 0, geo)
	_box("riser", Vector3(7.5, 0.12, 4.2), Vector3(0, 0.06, -1.1), _mat(Color(0.13, 0.14, 0.17), 0.5, 0.1), 0, geo)
	_box("back_wall", Vector3(16, 6, 0.2), Vector3(0, 3, WALL_Z - 0.1), _mat(Color(0.09, 0.1, 0.13), 0.9), 0, geo)
	# vertical light slats either side of the LED wall
	for i in 4:
		for side in [-1, 1]:
			var x: float = side * (LED.x * 0.5 + 0.7 + i * 0.75)
			var slat := _box("slat_%d_%d" % [i, side + 1], Vector3(0.12, 3.6, 0.06), Vector3(x, 2.4, WALL_Z + 0.03),
				_glow(accent if i % 2 == 0 else Color(0.25, 0.55, 0.95), 1.6), 0, geo)
			slat.set_meta("dress_accent", i % 2 == 0)
	# ceiling truss
	var truss := _mat(Color(0.2, 0.2, 0.22), 0.6, 0.6)
	_box("truss_front", Vector3(12, 0.18, 0.18), Vector3(0, 5.2, 2.0), truss, 0, geo)
	_box("truss_back", Vector3(12, 0.18, 0.18), Vector3(0, 5.2, -2.2), truss, 0, geo)

func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var m := _mat(color, 0.4)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m

func _desk() -> void:
	var desk := Node3D.new()
	desk.name = "Desk"
	add_child(desk)
	var y0 := 0.12   # on the riser
	_box("top", Vector3(DESK.x, 0.06, DESK.z), Vector3(0, y0 + DESK.y, 0), _mat(Color(0.85, 0.86, 0.88), 0.25, 0.1), 0, desk)
	_box("front", Vector3(DESK.x - 0.1, DESK.y - 0.04, 0.06), Vector3(0, y0 + DESK.y * 0.5, DESK.z * 0.5 - 0.05), _mat(Color(0.1, 0.11, 0.14), 0.4, 0.3), 0, desk)
	_box("side_l", Vector3(0.06, DESK.y, DESK.z - 0.1), Vector3(-DESK.x * 0.5 + 0.08, y0 + DESK.y * 0.5, 0), _mat(Color(0.1, 0.11, 0.14), 0.4, 0.3), 0, desk)
	_box("side_r", Vector3(0.06, DESK.y, DESK.z - 0.1), Vector3(DESK.x * 0.5 - 0.08, y0 + DESK.y * 0.5, 0), _mat(Color(0.1, 0.11, 0.14), 0.4, 0.3), 0, desk)
	var strip := _box("strip", Vector3(DESK.x - 0.1, 0.03, 0.02), Vector3(0, y0 + 0.08, DESK.z * 0.5 - 0.01), _glow(accent, 2.0), 0, desk)
	strip.set_meta("dress_accent", true)
	# the desk front screen
	add_surface("desk_front", Vector2(DESK.x - 0.5, 0.42),
		Transform3D(Basis(), Vector3(0, y0 + DESK.y * 0.55, DESK.z * 0.5 - 0.015)))
	# a laptop for scale
	_box("laptop", Vector3(0.34, 0.02, 0.24), Vector3(-0.55, y0 + DESK.y + 0.04, -0.12), _mat(Color(0.6, 0.62, 0.66), 0.3, 0.7), 12, desk)

func _chair(n: String, pos: Vector3, yaw_deg: float) -> void:
	var c := Node3D.new()
	c.name = n
	c.position = pos
	c.rotation.y = deg_to_rad(yaw_deg)
	add_child(c)
	var dark := _mat(Color(0.12, 0.12, 0.14), 0.6, 0.2)
	_box("seat", Vector3(0.5, 0.08, 0.5), Vector3(0, 0.47, 0), _mat(Color(0.2, 0.21, 0.25), 0.7), 0, c)
	_box("back", Vector3(0.5, 0.6, 0.06), Vector3(0, 0.82, -0.24), _mat(Color(0.2, 0.21, 0.25), 0.7), 0, c)
	_box("post", Vector3(0.06, 0.4, 0.06), Vector3(0, 0.23, 0), dark, 0, c)
	_box("base", Vector3(0.5, 0.04, 0.5), Vector3(0, 0.03, 0), dark, 45, c)

func _chairs() -> void:
	_chair("chair_anchor", Vector3(0, 0.12, ANCHOR_Z), 0)
	_chair("chair_guest", GUEST + Vector3(0, 0.12, 0), -55)

func _screens() -> void:
	# LED wall with a frame
	var c := Vector3(0, LED_BOTTOM + LED.y * 0.5, WALL_Z + 0.05)
	_box("led_frame", Vector3(LED.x + 0.16, LED.y + 0.16, 0.08), c - Vector3(0, 0, 0.04), _mat(Color(0.02, 0.02, 0.025), 0.5, 0.4))
	add_surface("wall_main", LED, Transform3D(Basis(), c + Vector3(0, 0, 0.01)))
	# side screens on stands, turned toward the desk
	for side in [-1, 1]:
		var n := "side_l" if side < 0 else "side_r"
		var pos := Vector3(side * 3.6, 1.95, -2.0)
		var basis := Basis(Vector3.UP, deg_to_rad(-side * 28.0))
		var stand := Node3D.new()
		stand.name = n + "_stand"
		stand.position = pos
		stand.basis = basis
		add_child(stand)
		_box("frame", Vector3(1.78, 1.04, 0.06), Vector3(0, 0, -0.04), _mat(Color(0.02, 0.02, 0.025), 0.5, 0.4), 0, stand)
		_box("pole", Vector3(0.08, 1.5, 0.08), Vector3(0, -1.2, -0.08), _mat(Color(0.2, 0.2, 0.22), 0.5, 0.6), 0, stand)
		_box("foot", Vector3(0.6, 0.04, 0.6), Vector3(0, -1.93, -0.08), _mat(Color(0.2, 0.2, 0.22), 0.5, 0.6), 0, stand)
		add_surface(n, Vector2(1.6, 0.9), Transform3D(basis, pos))

func _beacon_build() -> void:
	var b := Node3D.new()
	b.name = "Beacon"
	b.position = Vector3(0, LED_BOTTOM + LED.y + 0.75, WALL_Z + 0.05)
	add_child(b)
	_box("plate", Vector3(0.9, 0.9, 0.08), Vector3.ZERO, _mat(Color(0.16, 0.17, 0.19), 0.45, 0.7), 0, b)
	var ring := MeshInstance3D.new()
	var rc := CylinderMesh.new()
	rc.top_radius = 0.34
	rc.bottom_radius = 0.34
	rc.height = 0.06
	ring.mesh = rc
	ring.rotation.x = PI * 0.5
	ring.position.z = 0.05
	ring.material_override = _mat(Color(0.3, 0.31, 0.34), 0.35, 0.8)
	b.add_child(ring)
	var lens := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.27
	sm.height = 0.54
	lens.mesh = sm
	lens.scale = Vector3(1, 1, 0.35)
	lens.position.z = 0.09
	_beacon_mat = _glow(accent, 3.0)
	_beacon_mat.roughness = 0.2
	lens.material_override = _beacon_mat
	lens.set_meta("dress_accent", true)
	b.add_child(lens)
	_beacon_light = OmniLight3D.new()
	_beacon_light.light_color = accent
	_beacon_light.omni_range = 3.5
	_beacon_light.position.z = 0.6
	_beacon_light.set_meta("dress_accent", true)
	b.add_child(_beacon_light)
	_beacon_apply()

func cue(verb: String, args: String) -> void:
	if verb != "beacon":
		super.cue(verb, args)
		return
	match args.strip_edges():
		"off": _beacon_to = 0.0
		"dim": _beacon_to = 0.35
		"on": _beacon_to = 1.0
		"now off":
			_beacon = 0.0
			_beacon_to = 0.0
			_beacon_apply()
		_: Log.warning("studio_a: beacon takes on, off, dim or 'now off'", "Studio")

func _process(delta: float) -> void:
	if not is_equal_approx(_beacon, _beacon_to):
		_beacon = move_toward(_beacon, _beacon_to, delta / BEACON_FADE)
		_beacon_apply()

func _beacon_apply() -> void:
	var k := smoothstep(0.0, 1.0, _beacon)
	_beacon_mat.emission_energy_multiplier = 0.05 + 3.2 * k
	_beacon_mat.albedo_color = accent.darkened(0.8 - 0.8 * k)
	_beacon_light.light_energy = 2.4 * k

func _lights() -> void:
	var rig := Node3D.new()
	rig.name = "Rig"
	add_child(rig)
	var key := SpotLight3D.new()
	key.name = "key"
	key.light_energy = 6.0
	key.spot_range = 12.0
	key.spot_angle = 34.0
	key.shadow_enabled = true
	key.light_color = Color(1.0, 0.96, 0.9)
	rig.add_child(key)
	key.look_at_from_position(Vector3(-2.6, 3.6, 3.2), Vector3(0, 1.1, -0.4), Vector3.UP)
	var fill := SpotLight3D.new()
	fill.name = "fill"
	fill.light_energy = 2.5
	fill.spot_range = 12.0
	fill.spot_angle = 45.0
	fill.light_color = Color(0.85, 0.9, 1.0)
	rig.add_child(fill)
	fill.look_at_from_position(Vector3(3.2, 2.8, 3.0), Vector3(0.5, 1.0, -0.2), Vector3.UP)
	var back := SpotLight3D.new()
	back.name = "back"
	back.light_energy = 4.0
	back.spot_range = 8.0
	back.spot_angle = 40.0
	back.light_color = Color(0.8, 0.85, 1.0)
	rig.add_child(back)
	back.look_at_from_position(Vector3(0.5, 4.2, -2.6), Vector3(0.6, 1.2, 0.0), Vector3.UP)
	for side in [-1, 1]:
		var wash := OmniLight3D.new()
		wash.name = "wash_%s" % ("l" if side < 0 else "r")
		wash.light_color = accent if side < 0 else Color(0.25, 0.5, 0.95)
		wash.light_energy = 2.2
		wash.omni_range = 5.0
		wash.position = Vector3(side * 5.0, 0.6, WALL_Z + 0.8)
		wash.set_meta("dress_accent", side < 0)
		rig.add_child(wash)

func _marks() -> void:
	var m := Node3D.new()
	m.name = "Marks"
	add_child(m)
	var add := func(n: String, pos: Vector3, yaw: float, seat: bool) -> void:
		var mk := Marker3D.new()
		mk.name = n
		mk.position = pos
		mk.rotation.y = deg_to_rad(yaw)
		if seat:
			mk.set_meta("seat", true)
		m.add_child(mk)
	add.call("anchor", Vector3(0, 0.12, ANCHOR_Z), 0.0, true)
	add.call("guest", GUEST + Vector3(0, 0.12, 0), -55.0, true)
	add.call("wall", Vector3(-1.7, 0.12, -2.3), 20.0, false)
	add.call("center", Vector3(0, 0.12, 1.4), 0.0, false)

func _setups() -> void:
	var s := Node3D.new()
	s.name = "Setups"
	add_child(s)
	var cam := func(n: String, fov: float) -> Camera3D:
		var c := Camera3D.new()
		c.name = n
		c.fov = fov
		s.add_child(c)
		return c
	var portrait := is_portrait()
	var master: Camera3D = cam.call("master", 38.0)
	master.look_at_from_position(Vector3(0, 1.7, 5.0), Vector3(0, 1.15, ANCHOR_Z), Vector3.UP)
	var fwd := Vector3(0, -0.12, -1)
	# wide: in vertical, the anchor with the LED wall above; else the whole set
	fit_camera(cam.call("wide", 40.0), Vector3(0, 1.9, -1.4), Vector2(5.4, 4.2) if portrait else Vector2(10, 4.6), fwd, 1.0)
	fit_camera(cam.call("wall", 36.0), Vector3(0, LED_BOTTOM + LED.y * 0.5, WALL_Z), LED, Vector3(0, -0.02, -1), 1.08)
	fit_camera(cam.call("desk", 36.0), Vector3(0, 1.05, -0.1), Vector2(3.0, 1.9), fwd, 1.0)
	fit_camera(cam.call("anchor_close", 30.0), Vector3(0, 1.2, ANCHOR_Z), Vector2(1.2, 1.0) if not portrait else Vector2(1.0, 1.6), fwd, 1.0)
	var gdir := Vector3(-0.55, -0.1, -1)
	fit_camera(cam.call("guest_close", 30.0), GUEST + Vector3(0, 1.2, 0), Vector2(1.2, 1.0) if not portrait else Vector2(1.0, 1.6), gdir, 1.0)

func _dressed() -> void:
	for n in find_children("*", "MeshInstance3D", true, false):
		if n.get_meta("dress_accent", false):
			var m := n.material_override as StandardMaterial3D
			if m:
				m.albedo_color = accent
				if m.emission_enabled:
					m.emission = accent
	if _beacon_mat:
		_beacon_apply()
	for n in find_children("*", "OmniLight3D", true, false):
		if n.get_meta("dress_accent", false):
			n.light_color = accent
