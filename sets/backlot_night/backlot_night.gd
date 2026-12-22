# backlot_night - a night backlot: separate locations in one set, far enough apart that a camera
# in one never sees another, so an episode can move between places and cross-cut phone calls.
# Each scene places its cast in its zone with [place: …]; anyone not in the scene waits at
# `offstage`. `zone_radius` keeps the editor's framing inside the speaker's zone.
# Built from code in real metres (grey-box first, dressed later). Every zone faces +Z toward
# the master's direction, so the same coverage rules work in each.
#   Zone A, street + car (x = 0):  car with an open cabin, road, street lamps, a bus stop
#   Zone B, the room (x = 40):     two chairs, a low table, two monitors on the back wall, a window
#   Zone C, facility (x = -40):    gate booth, a corridor, a server room with racks and a wall screen
#   Zone D, office (x = 80):       a manager's desk and chair (memories, calls)
#   Marks:    driver, passenger (seats), bus_stop, ch_left, ch_right (seats), room_door,
#             bus_stop_2, gate, booth (guard), corridor, badge, server, server_door, office_chair (seat), office_left,
#             office_right, offstage, offstage_2 … offstage_6
#   Setups:   master, street_wide, car_front (two-shot through the windshield), car_driver,
#             car_passenger, car_rear (over both, the road ahead), car_side, room_wide, room_monitors,
#             bus_stop_two, door_close, gate_wide, corridor, server_wide, server_screen, office_wide, office_close
#   Props:    drive (the USB drive in the rack, for [shot: insert drive])
#   Surfaces: monitor_l, monitor_r, server_screen, booth_monitor, door_panel
#   Cues:     [cue: drive on|off]  lamps and road marks slide past the car as if it drives
extends "res://domains/studio/studio_set.gd"

const ROOM_X := 40.0
const OFF_X := -90.0
const FAC_X := -40.0
const OFFICE_X := 80.0
const SEAT_Z := -0.15
const DRIVE_SPEED := 11.0      # m/s the street slides past when driving
const LAMP_GAP := 14.0
const LAMP_COUNT := 6
const DASH_GAP := 4.0
const DASH_COUNT := 16

var _driving := false
var _drive_speed := 0.0
var _rolling: Array[Node3D] = []   # lamps and road dashes that slide while driving
var _roll_span := {}               # node -> loop length
var _leds: Array[MeshInstance3D] = []
var _clock := 0.0

func _ready() -> void:
	show_name = "OPEN"
	screen_bg = Color(0.02, 0.04, 0.05)
	accent = Color(0.2, 0.85, 0.75)
	start_marks = PackedStringArray(["driver", "passenger", "ch_left", "ch_right"])
	max_camera_distance = 7.0
	nav_cell_size = 0.1
	zone_radius = 12.0
	super._ready()
	_environment()
	_street()
	_car()
	_room()
	_facility()
	_office()
	_marks()
	_setups()

func _process(delta: float) -> void:
	_clock += delta
	for i in _leds.size():   # rack lights blink, each on its own beat (frame clock: deterministic)
		_leds[i].visible = fmod(_clock * (0.7 + float(i % 5) * 0.35) + float(i) * 0.37, 1.0) < 0.6
	var target := DRIVE_SPEED if _driving else 0.0
	_drive_speed = move_toward(_drive_speed, target, DRIVE_SPEED * delta * 0.6)
	if _drive_speed <= 0.0:
		return
	for n in _rolling:
		var span: float = _roll_span[n]
		n.position.z -= _drive_speed * delta
		if n.position.z < -span * 0.5:
			n.position.z += span

func cue(verb: String, args: String) -> void:
	match verb:
		"drive": _driving = args.strip_edges() != "off"
		_: super.cue(verb, args)

# --- look ---

func _mat(color: Color, rough := 0.8, metal := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	return m

func _glow(color: Color, energy: float) -> StandardMaterial3D:
	var m := _mat(color, 0.4)
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m

func _box(n: String, size: Vector3, pos: Vector3, mat: Material, parent: Node = self, rot_y := 0.0) -> MeshInstance3D:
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

func _group(n: String, pos := Vector3.ZERO) -> Node3D:
	var g := Node3D.new()
	g.name = n
	g.position = pos
	add_child(g)
	return g

func _environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.015, 0.02, 0.04)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.25, 0.3, 0.45)
	env.ambient_light_energy = 0.45
	env.tonemap_mode = Environment.TONE_MAPPER_AGX
	env.glow_enabled = true
	env.glow_intensity = 0.5
	env.glow_bloom = 0.06
	env.fog_enabled = true
	env.fog_light_color = Color(0.06, 0.08, 0.14)
	env.fog_density = 0.012
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.name = "moon"
	moon.light_color = Color(0.55, 0.65, 0.95)
	moon.light_energy = 0.25
	moon.shadow_enabled = true
	add_child(moon)
	moon.rotation_degrees = Vector3(-38, -25, 0)

# --- zone A: street + car ---

func _street() -> void:
	var g := _group("Street")
	_box("road", Vector3(9, 0.1, 70), Vector3(0, -0.05, 0), _mat(Color(0.05, 0.05, 0.06), 0.55), g)
	for side in [-1, 1]:
		_box("walk_%d" % (side + 1), Vector3(4, 0.25, 70), Vector3(side * 6.5, 0.0, 0), _mat(Color(0.16, 0.16, 0.17), 0.9), g)
		# a dark row of buildings with a few lit windows
		for i in 7:
			var h := 7.0 + float((i * 37) % 9)
			var z := -30.0 + i * 10.0
			var b := _box("bldg_%d_%d" % [side + 1, i], Vector3(5, h, 9), Vector3(side * 11.5, h * 0.5, z), _mat(Color(0.07, 0.075, 0.09), 0.9), g)
			for w in 3:
				_box("win_%d" % w, Vector3(0.05, 0.9, 1.3), Vector3(-side * 2.53, 1.5 + w * 2.2 - h * 0.5, -2.5 + ((i + w) % 3) * 2.4), _glow(Color(1.0, 0.78, 0.45), 1.2), b)
	# road dashes and lamps loop past the car while driving
	var dashes := _group("Dashes")
	for i in DASH_COUNT:
		var d := _box("dash_%d" % i, Vector3(0.15, 0.02, 1.8), Vector3(-1.6, 0.01, -DASH_COUNT * DASH_GAP * 0.5 + i * DASH_GAP), _glow(Color(0.9, 0.85, 0.6), 0.4), dashes)
		_rolling.append(d)
		_roll_span[d] = DASH_COUNT * DASH_GAP
	var lamps := _group("Lamps")
	for i in LAMP_COUNT:
		for side in [-1, 1]:
			var lamp := Node3D.new()
			lamp.name = "lamp_%d_%d" % [i, side + 1]
			lamp.position = Vector3(side * 4.9, 0, -LAMP_COUNT * LAMP_GAP * 0.5 + i * LAMP_GAP + (LAMP_GAP * 0.5 if side > 0 else 0.0))
			lamps.add_child(lamp)
			_box("pole", Vector3(0.14, 5.5, 0.14), Vector3(0, 2.75, 0), _mat(Color(0.2, 0.2, 0.22), 0.5, 0.6), lamp)
			_box("arm", Vector3(1.3, 0.1, 0.12), Vector3(-side * 0.6, 5.45, 0), _mat(Color(0.2, 0.2, 0.22), 0.5, 0.6), lamp)
			_box("bulb", Vector3(0.45, 0.08, 0.25), Vector3(-side * 1.1, 5.37, 0), _glow(Color(1.0, 0.8, 0.5), 4.0), lamp)
			var l := OmniLight3D.new()
			l.light_color = Color(1.0, 0.78, 0.5)
			l.light_energy = 2.4
			l.omni_range = 9.0
			l.position = Vector3(-side * 1.1, 5.0, 0)
			lamp.add_child(l)
			_rolling.append(lamp)
			_roll_span[lamp] = LAMP_COUNT * LAMP_GAP
	# bus stop (cold open), behind the car on the right
	var stop := _group("BusStop", Vector3(-6.2, 0.12, -9.0))
	_box("roof", Vector3(2.6, 0.08, 1.3), Vector3(0, 2.4, 0), _mat(Color(0.25, 0.27, 0.3), 0.5, 0.4), stop)
	_box("back", Vector3(2.6, 2.0, 0.05), Vector3(0, 1.3, -0.6), _mat(Color(0.5, 0.65, 0.75, 1), 0.2), stop)
	_box("sign", Vector3(0.05, 0.8, 1.0), Vector3(1.3, 1.6, 0), _glow(Color(0.85, 0.9, 1.0), 1.5), stop)
	var stop_light := OmniLight3D.new()   # the shelter's own light: faces readable at the cold open
	stop_light.light_color = Color(0.8, 0.88, 1.0)
	stop_light.light_energy = 2.6
	stop_light.omni_range = 5.0
	stop_light.position = Vector3(0.6, 2.25, 0.6)
	stop.add_child(stop_light)

func _car() -> void:
	var car := _group("Car")
	var paint := _mat(Color(0.12, 0.16, 0.22), 0.35, 0.5)
	var dark := _mat(Color(0.04, 0.04, 0.05), 0.6)
	# cabin floor at ground level; the body is a shell around open seats (cutaway, no roof)
	_box("floor", Vector3(1.8, 0.06, 2.0), Vector3(0, 0.03, -0.2), dark, car)
	for side in [-1, 1]:
		_box("door_%d" % (side + 1), Vector3(0.08, 0.75, 2.2), Vector3(side * 0.92, 0.42, -0.2), paint, car)
		_box("pillar_%d" % (side + 1), Vector3(0.07, 0.75, 0.07), Vector3(side * 0.84, 1.15, 0.85), paint, car)
	_box("hood", Vector3(1.84, 0.62, 1.5), Vector3(0, 0.38, 1.65), paint, car)
	_box("trunk", Vector3(1.84, 0.7, 0.9), Vector3(0, 0.42, -1.65), paint, car)
	_box("dash", Vector3(1.7, 0.3, 0.35), Vector3(0, 0.82, 0.75), dark, car)
	_box("windshield_top", Vector3(1.7, 0.07, 0.07), Vector3(0, 1.52, 0.85), paint, car)
	# no glass: an open frame keeps the windshield setups clear (and previs grey-box solid)
	_box("wheel_drive", Vector3(0.36, 0.36, 0.05), Vector3(0.42, 1.0, 0.45), dark, car)
	for i in 4:
		var x := 0.85 if i % 2 == 0 else -0.85
		var z := 1.35 if i < 2 else -1.45
		var w := MeshInstance3D.new()
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.33
		cyl.bottom_radius = 0.33
		cyl.height = 0.24
		w.mesh = cyl
		w.material_override = dark
		w.position = Vector3(x, 0.33, z)
		w.rotation.z = PI * 0.5
		car.add_child(w)
	for side in [-1, 1]:
		_box("headlight_%d" % (side + 1), Vector3(0.35, 0.12, 0.05), Vector3(side * 0.6, 0.55, 2.41), _glow(Color(1, 0.97, 0.85), 3.0), car)
		_box("taillight_%d" % (side + 1), Vector3(0.35, 0.1, 0.05), Vector3(side * 0.6, 0.6, -2.11), _glow(Color(1, 0.1, 0.08), 2.5), car)
	# seats (the actors sit on the marks)
	for side in [-1, 1]:
		_box("seat_%d" % (side + 1), Vector3(0.55, 0.12, 0.55), Vector3(side * 0.42, 0.42, SEAT_Z), _mat(Color(0.15, 0.13, 0.12), 0.8), car)
		_box("seatback_%d" % (side + 1), Vector3(0.55, 0.75, 0.1), Vector3(side * 0.42, 0.85, SEAT_Z - 0.3), _mat(Color(0.15, 0.13, 0.12), 0.8), car)
	var dash_light := OmniLight3D.new()
	dash_light.light_color = Color(0.3, 0.8, 0.9)
	dash_light.light_energy = 1.2
	dash_light.omni_range = 2.2
	dash_light.position = Vector3(0, 1.05, 0.6)
	car.add_child(dash_light)

# --- zone B: the room ---

func _room() -> void:
	var g := _group("Room", Vector3(ROOM_X, 0, 0))
	var wall := _mat(Color(0.2, 0.18, 0.17), 0.9)
	_box("floor", Vector3(7, 0.1, 6), Vector3(0, -0.05, 0.5), _mat(Color(0.22, 0.16, 0.12), 0.7), g)
	_box("back_wall", Vector3(7, 3.2, 0.15), Vector3(0, 1.6, -2.2), wall, g)
	_box("left_wall", Vector3(0.15, 3.2, 6), Vector3(-3.5, 1.6, 0.5), wall, g)
	_box("right_wall", Vector3(0.15, 3.2, 6), Vector3(3.5, 1.6, 0.5), wall, g)
	# window on the left wall: city glow
	_box("window", Vector3(0.05, 1.2, 1.6), Vector3(-3.42, 1.7, 0.2), _glow(Color(0.25, 0.35, 0.7), 1.3), g)
	# shelves of old hardware behind the chairs
	for side in [-1, 1]:
		var sx: float = side * 2.6
		_box("shelf_%d" % (side + 1), Vector3(1.2, 2.2, 0.4), Vector3(sx, 1.1, -1.9), _mat(Color(0.12, 0.09, 0.07), 0.8), g)
		for r in 4:
			for c in 3:
				var col: Color = [Color(0.7, 0.2, 0.2), Color(0.2, 0.4, 0.7), Color(0.75, 0.7, 0.6), Color(0.15, 0.15, 0.15)][(r + c + side) % 4]
				_box("item_%d_%d" % [r, c], Vector3(0.3, 0.28, 0.3), Vector3(sx - 0.38 + c * 0.38, 0.4 + r * 0.5, -1.82), _mat(col, 0.6), g)
	# two monitors on the back wall, between the shelves
	for side in [-1, 1]:
		var n := "monitor_l" if side < 0 else "monitor_r"
		var c := Vector3(ROOM_X + side * 0.8, 1.75, -2.08)
		_box(n + "_frame", Vector3(1.5, 0.92, 0.06), Vector3(side * 0.8, 1.75, -2.12), _mat(Color(0.02, 0.02, 0.025), 0.5, 0.4), g)
		add_surface(n, Vector2(1.4, 0.8), Transform3D(Basis(), c))
	# chairs and a low table
	for side in [-1, 1]:
		var ch := Node3D.new()
		ch.name = "chair_%d" % (side + 1)
		ch.position = Vector3(side * 0.6, 0, -0.3)
		g.add_child(ch)
		_box("seat", Vector3(0.6, 0.12, 0.6), Vector3(0, 0.42, 0), _mat(Color(0.3, 0.2, 0.15), 0.8), ch)
		_box("back", Vector3(0.6, 0.6, 0.1), Vector3(0, 0.75, -0.3), _mat(Color(0.3, 0.2, 0.15), 0.8), ch)
	_box("table", Vector3(1.2, 0.4, 0.6), Vector3(0, 0.2, 0.9), _mat(Color(0.18, 0.13, 0.1), 0.7), g)
	_box("pager", Vector3(0.12, 0.03, 0.07), Vector3(0.2, 0.415, 0.85), _glow(Color(0.4, 1.0, 0.6), 1.5), g)
	var glow := OmniLight3D.new()
	glow.light_color = Color(0.35, 0.65, 1.0)
	glow.light_energy = 1.6
	glow.omni_range = 4.5
	glow.position = Vector3(0, 1.8, -1.4)
	g.add_child(glow)
	var lamp := OmniLight3D.new()
	lamp.light_color = Color(1.0, 0.72, 0.42)
	lamp.light_energy = 1.4
	lamp.omni_range = 5.0
	lamp.position = Vector3(2.4, 1.6, 1.2)
	g.add_child(lamp)

# --- zone C: facility ---

func _facility() -> void:
	var g := _group("Facility", Vector3(FAC_X, 0, 0))
	var concrete := _mat(Color(0.32, 0.33, 0.35), 0.95)
	var wall := _mat(Color(0.55, 0.57, 0.6), 0.85)
	_box("forecourt", Vector3(14, 0.1, 8), Vector3(0, -0.05, 5), concrete, g)
	# front of the building with the entrance gap, the gate barrier and the booth
	_box("front_l", Vector3(5.8, 5, 0.3), Vector3(-4.1, 2.5, 1.2), _mat(Color(0.18, 0.19, 0.22), 0.7), g)
	_box("front_r", Vector3(5.8, 5, 0.3), Vector3(4.1, 2.5, 1.2), _mat(Color(0.18, 0.19, 0.22), 0.7), g)
	_box("lintel", Vector3(2.4, 1.6, 0.3), Vector3(0, 4.2, 1.2), _mat(Color(0.18, 0.19, 0.22), 0.7), g)
	_box("logo", Vector3(3.0, 0.4, 0.05), Vector3(0, 4.3, 1.37), _glow(accent, 1.8), g).set_meta("dress_accent", true)
	_box("barrier", Vector3(2.6, 0.08, 0.08), Vector3(1.6, 1.0, 4.0), _mat(Color(0.9, 0.2, 0.15), 0.5), g)
	var booth := Node3D.new()
	booth.name = "booth"
	booth.position = Vector3(-2.6, 0, 4.2)
	g.add_child(booth)
	_box("floor", Vector3(1.8, 0.1, 1.8), Vector3(0, 0.05, 0), concrete, booth)
	_box("roof", Vector3(2.0, 0.12, 2.0), Vector3(0, 2.6, 0), _mat(Color(0.25, 0.26, 0.3), 0.6), booth)
	_box("back", Vector3(1.8, 2.5, 0.08), Vector3(0, 1.3, -0.9), wall, booth)
	_box("side", Vector3(0.08, 2.5, 1.8), Vector3(-0.9, 1.3, 0), wall, booth)
	_box("counter", Vector3(0.5, 1.0, 1.4), Vector3(0.65, 0.5, 0), wall, booth)
	add_surface("booth_monitor", Vector2(0.5, 0.3), Transform3D(Basis(Vector3.UP, deg_to_rad(-60)), Vector3(FAC_X - 2.3, 1.25, 3.9)))
	var booth_light := OmniLight3D.new()
	booth_light.light_color = Color(0.85, 0.95, 1.0)
	booth_light.light_energy = 1.5
	booth_light.omni_range = 3.5
	booth_light.position = Vector3(0, 2.3, 0)
	booth.add_child(booth_light)
	# corridor (no ceiling; walls on both sides, ceiling strip lights)
	_box("corridor_floor", Vector3(2.6, 0.1, 9), Vector3(0, -0.05, -3.4), _mat(Color(0.4, 0.42, 0.45), 0.4, 0.1), g)
	for side in [-1, 1]:
		# walls stop short of the server room so its wide setup sees the whole room
		_box("corridor_wall_%d" % (side + 1), Vector3(0.2, 3.0, 6.6), Vector3(side * 1.4, 1.5, -2.2), wall, g)
	for i in 4:
		_box("strip_%d" % i, Vector3(0.12, 0.05, 1.4), Vector3(0, 3.0, 0.2 - i * 2.4), _glow(Color(0.85, 0.95, 1.0), 2.5), g)
		var l := OmniLight3D.new()
		l.light_color = Color(0.85, 0.95, 1.0)
		l.light_energy = 2.2
		l.omni_range = 4.0
		l.position = Vector3(0, 2.8, 0.2 - i * 2.4)
		g.add_child(l)
	# server room: 8 x 7, open toward the corridor end, racks in two rows, a screen on the left wall
	var dark := _mat(Color(0.14, 0.15, 0.18), 0.45, 0.4)
	_box("server_floor", Vector3(8, 0.1, 7), Vector3(0, -0.05, -11.4), _mat(Color(0.12, 0.13, 0.15), 0.4, 0.2), g)
	_box("server_back", Vector3(8, 3.4, 0.2), Vector3(0, 1.7, -14.9), _mat(Color(0.1, 0.11, 0.13), 0.8), g)
	_box("server_left", Vector3(0.2, 3.4, 7), Vector3(-4.0, 1.7, -11.4), _mat(Color(0.1, 0.11, 0.13), 0.8), g)
	_box("server_right", Vector3(0.2, 3.4, 7), Vector3(4.0, 1.7, -11.4), _mat(Color(0.1, 0.11, 0.13), 0.8), g)
	for row in 2:
		for i in 4:
			var rx := 0.6 + i * 0.75
			var rz := -10.6 - row * 2.6
			var rack := _box("rack_%d_%d" % [row, i], Vector3(0.65, 2.1, 0.9), Vector3(rx, 1.05, rz), dark, g)
			for led in 6:
				var col := Color(0.2, 1.0, 0.5) if (led + i + row) % 4 else Color(1.0, 0.45, 0.1)
				var lm := _box("led_%d" % led, Vector3(0.04, 0.025, 0.01), Vector3(-0.2 + (led % 3) * 0.12, -0.6 + int(led / 3) * 0.7, 0.455), _glow(col, 4.0), rack)
				_leds.append(lm)
	add_surface("server_screen", Vector2(2.4, 1.35), Transform3D(Basis(Vector3.UP, deg_to_rad(90)), Vector3(FAC_X - 3.88, 1.75, -11.2)))
	_box("server_screen_frame", Vector3(0.06, 1.47, 2.52), Vector3(-3.92, 1.75, -11.2), _mat(Color(0.02, 0.02, 0.025), 0.5, 0.4), g)
	# a badge reader on a post at the server room door: [feed: door_panel text "" "" ] or a colour
	_box("badge_post", Vector3(0.12, 1.4, 0.12), Vector3(1.1, 0.7, -7.6), _mat(Color(0.2, 0.2, 0.22), 0.5, 0.6), g)
	add_surface("door_panel", Vector2(0.22, 0.3), Transform3D(Basis(Vector3.UP, deg_to_rad(-90)), Vector3(FAC_X + 1.03, 1.3, -7.6)))
	# the USB drive, in the nearest rack's front (a prop: [shot: insert drive])
	var props := Node3D.new()
	props.name = "Props"
	add_child(props)
	var drive := MeshInstance3D.new()
	drive.name = "drive"
	var db := BoxMesh.new()
	db.size = Vector3(0.05, 0.018, 0.07)
	drive.mesh = db
	drive.material_override = _glow(accent, 2.0)
	drive.position = Vector3(FAC_X + 0.45, 1.25, -10.12)
	props.add_child(drive)
	var cold := OmniLight3D.new()
	cold.light_color = Color(0.35, 0.55, 1.0)
	cold.light_energy = 4.0
	cold.omni_range = 9.0
	cold.position = Vector3(0, 3.0, -11.4)
	g.add_child(cold)
	var gate_lamp := SpotLight3D.new()
	gate_lamp.light_color = Color(1.0, 0.85, 0.6)
	gate_lamp.light_energy = 4.0
	gate_lamp.spot_range = 10.0
	gate_lamp.spot_angle = 40.0
	g.add_child(gate_lamp)
	gate_lamp.look_at_from_position(Vector3(FAC_X, 5.5, 6.5), Vector3(FAC_X - 1.0, 0.5, 4.0), Vector3.UP)

# --- zone D: office ---

func _office() -> void:
	var g := _group("Office", Vector3(OFFICE_X, 0, 0))
	_box("floor", Vector3(7, 0.1, 6), Vector3(0, -0.05, 0.5), _mat(Color(0.3, 0.3, 0.32), 0.6), g)
	_box("back_wall", Vector3(7, 3.2, 0.15), Vector3(0, 1.6, -2.2), _mat(Color(0.62, 0.62, 0.6), 0.8), g)
	# a wide window with blinds behind the desk
	_box("window", Vector3(3.6, 1.6, 0.04), Vector3(0, 1.8, -2.1), _glow(Color(0.55, 0.65, 0.85), 1.0), g)
	for i in 10:
		_box("blind_%d" % i, Vector3(3.7, 0.05, 0.06), Vector3(0, 1.08 + i * 0.16, -2.05), _mat(Color(0.75, 0.75, 0.72), 0.6), g)
	_box("desk", Vector3(2.2, 0.76, 0.9), Vector3(0, 0.38, 0.1), _mat(Color(0.12, 0.09, 0.07), 0.4), g)
	_box("desk_lamp", Vector3(0.12, 0.4, 0.12), Vector3(0.8, 0.96, 0.0), _glow(Color(1.0, 0.85, 0.6), 2.0), g)
	var ch := Node3D.new()
	ch.name = "office_chair"
	ch.position = Vector3(0, 0, -0.75)
	g.add_child(ch)
	_box("seat", Vector3(0.6, 0.12, 0.6), Vector3(0, 0.45, 0), _mat(Color(0.08, 0.08, 0.09), 0.5), ch)
	_box("back", Vector3(0.6, 0.9, 0.1), Vector3(0, 0.95, -0.3), _mat(Color(0.08, 0.08, 0.09), 0.5), ch)
	var key := SpotLight3D.new()
	key.light_energy = 7.0
	key.spot_range = 8.0
	key.spot_angle = 40.0
	key.light_color = Color(1.0, 0.95, 0.88)
	g.add_child(key)
	key.look_at_from_position(Vector3(OFFICE_X - 2.0, 3.0, 2.5), Vector3(OFFICE_X, 1.0, -0.5), Vector3.UP)
	var fill := OmniLight3D.new()
	fill.light_energy = 1.6
	fill.omni_range = 5.0
	fill.position = Vector3(1.8, 1.8, 1.8)
	g.add_child(fill)

# --- marks and setups ---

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
	add.call("driver", Vector3(0.42, 0.0, SEAT_Z), 0.0, true)
	add.call("passenger", Vector3(-0.42, 0.0, SEAT_Z), 0.0, true)
	add.call("bus_stop", Vector3(-6.2, 0.12, -8.6), 70.0, false)
	add.call("bus_stop_2", Vector3(-5.0, 0.12, -8.3), -80.0, false)
	add.call("ch_left", Vector3(ROOM_X - 0.6, 0.0, -0.3), 10.0, true)
	add.call("ch_right", Vector3(ROOM_X + 0.6, 0.0, -0.3), -10.0, true)
	add.call("room_door", Vector3(ROOM_X + 2.6, 0.0, 2.6), 200.0, false)
	add.call("gate", Vector3(FAC_X - 1.2, 0.0, 4.6), -70.0, false)
	add.call("booth", Vector3(FAC_X - 2.7, 0.0, 4.3), 80.0, false)
	add.call("corridor", Vector3(FAC_X, 0.0, -6.5), 180.0, false)
	add.call("server", Vector3(FAC_X - 1.2, 0.0, -11.0), -70.0, false)
	add.call("server_door", Vector3(FAC_X, 0.0, -8.4), 180.0, false)
	add.call("badge", Vector3(FAC_X + 0.45, 0.0, -7.6), 90.0, false)
	add.call("office_chair", Vector3(OFFICE_X, 0.0, -0.75), 0.0, true)
	add.call("office_left", Vector3(OFFICE_X - 1.5, 0.0, 1.3), 150.0, false)
	add.call("office_right", Vector3(OFFICE_X + 1.5, 0.0, 1.3), -150.0, false)
	add.call("offstage", Vector3(OFF_X, 0.0, 0.0), 0.0, false)
	for i in range(2, 7):
		add.call("offstage_%d" % i, Vector3(OFF_X + i * 3.0, 0.0, 0.0), 0.0, false)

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
	var master: Camera3D = cam.call("master", 38.0)
	master.look_at_from_position(Vector3(0, 1.6, 6.5), Vector3(0, 1.0, 0), Vector3.UP)
	var fwd := Vector3(0, -0.15, -1)
	fit_camera(cam.call("street_wide", 45.0), Vector3(-2.0, 1.8, -4.0), Vector2(14, 6), Vector3(0.35, -0.15, -1), 1.0)
	fit_camera(cam.call("car_front", 34.0), Vector3(0, 1.15, SEAT_Z), Vector2(2.4, 1.4), fwd, 1.0)
	fit_camera(cam.call("car_side", 34.0), Vector3(0, 1.1, 0.2), Vector2(4.6, 1.8), Vector3(-1, -0.1, 0), 1.0)
	# through the windshield: the car is shot from fixed setups (side-by-side seats leave no
	# room for over-the-shoulder coverage); write [shot: setup car_driver] on car lines
	var head := 1.05
	var cd: Camera3D = cam.call("car_driver", 30.0)
	cd.look_at_from_position(Vector3(0.1, 1.35, 1.9), Vector3(0.42, head - 0.05, SEAT_Z), Vector3.UP)
	var cp: Camera3D = cam.call("car_passenger", 30.0)
	cp.look_at_from_position(Vector3(-0.1, 1.35, 1.9), Vector3(-0.42, head - 0.05, SEAT_Z), Vector3.UP)
	var cb: Camera3D = cam.call("car_rear", 40.0)
	cb.look_at_from_position(Vector3(0.0, 1.55, -1.7), Vector3(0.0, 1.1, 3.0), Vector3.UP)
	fit_camera(cam.call("room_wide", 40.0), Vector3(ROOM_X, 1.4, -0.6), Vector2(6.0, 3.0), fwd, 1.0)
	fit_camera(cam.call("gate_wide", 40.0), Vector3(FAC_X - 0.5, 1.8, 3.0), Vector2(8.5, 4.0), Vector3(0.2, -0.15, -1), 1.0)
	var cor: Camera3D = cam.call("corridor", 40.0)
	cor.look_at_from_position(Vector3(FAC_X + 0.5, 1.7, 1.0), Vector3(FAC_X, 1.2, -9.0), Vector3.UP)
	var door: Camera3D = cam.call("door_close", 32.0)
	door.look_at_from_position(Vector3(FAC_X - 0.9, 1.55, -6.3), Vector3(FAC_X + 0.9, 1.25, -7.6), Vector3.UP)
	var stop: Camera3D = cam.call("bus_stop_two", 35.0)
	stop.look_at_from_position(Vector3(-5.6, 1.6, -4.6), Vector3(-5.6, 1.3, -8.4), Vector3.UP)
	fit_camera(cam.call("server_wide", 42.0), Vector3(FAC_X - 0.5, 1.5, -11.6), Vector2(7.0, 3.2), Vector3(-0.25, -0.15, -1), 1.0)
	fit_camera(cam.call("server_screen", 34.0), Vector3(FAC_X - 3.88, 1.75, -11.2), Vector2(2.9, 1.6), Vector3(-1, -0.05, 0.1), 1.05)
	fit_camera(cam.call("office_wide", 38.0), Vector3(OFFICE_X, 1.4, 0.0), Vector2(5.5, 2.8), fwd, 1.0)
	fit_camera(cam.call("office_close", 30.0), Vector3(OFFICE_X, 1.25, -0.75), Vector2(1.3, 0.9), fwd, 1.0)
	fit_camera(cam.call("room_monitors", 32.0), Vector3(ROOM_X, 1.75, -2.08), Vector2(3.4, 1.2), Vector3(0, -0.05, -1), 1.08)
