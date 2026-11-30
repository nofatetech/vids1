# CityNight - a small night city for chases and street scenes, built from Kenney's City Kit
# (Roads, Commercial) and Car Kit, all CC0 (assets/*/LICENSE.txt). Built in code so it stays
# simple to change: a rectangular loop of streets, buildings along both sides, street lights,
# wet (reflective) roads, a few neon accents, skyscrapers on the skyline, and a toy store.
#
# For the script:
#   Props/   van, rival, taxi (parked)           drive them with [move: van along chase_van <m/s>]
#   Paths/   chase_van, chase_rival              the loop in the right-hand lane, ending at the store
#   Marks/   van_start, rival_start, store, voice, voice2, voice3 (voice* = hidden narrators)
#   Setups/  master, skyline, main_st, corner_low, store_front, store_close
# Scale: one road tile = 8 m; cars ×1.4 (the delivery van is about 4.5 m long).
extends "res://domains/set/stage_set.gd"

const TILE := 8.0
const CAR_SCALE := 1.4
const X0 := 0.0      # main street (runs along z)
const X1 := 48.0     # second avenue
const Z0 := -64.0    # south street (runs along x)
const Z1 := 64.0     # north street
const LANE := 1.8    # right-hand lane offset from the centre line
const A := "res://sets/city_night/assets/"
const BUILDINGS := ["building-a", "building-b", "building-c", "building-d", "building-e",
	"building-f", "building-g", "building-h", "building-i", "building-j"]
const TALL := ["building-skyscraper-a", "building-skyscraper-b", "building-skyscraper-c",
	"building-skyscraper-d"]

var _rng := RandomNumberGenerator.new()
var _wet: Dictionary = {}   # original material -> wet copy

func _ready() -> void:
	_rng.seed = 1152
	nav_cell_size = 0.3   # a big outdoor set: coarse navmesh bakes fast
	_build_environment()
	_build_ground_and_roads()
	_build_buildings()
	_build_lights()
	_build_store()
	_build_paths()
	_build_props()
	_build_marks()
	_build_setups()
	call_deferred("_hide_voices")

# --- environment: night, wet streets ---

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#0A1022")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#3A4A70")
	env.ambient_light_energy = 0.9
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssr_enabled = true
	env.ssr_max_steps = 48
	env.ssao_enabled = true
	env.glow_enabled = true
	env.glow_intensity = 0.9
	env.glow_bloom = 0.12
	env.glow_hdr_threshold = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color("#1A2442")
	env.fog_density = 0.0025
	we.environment = env
	add_child(we)
	var moon := DirectionalLight3D.new()
	moon.rotation_degrees = Vector3(-38, -140, 0)
	moon.light_color = Color("#9DB4FF")
	moon.light_energy = 0.7
	moon.shadow_enabled = true
	moon.directional_shadow_max_distance = 220.0
	add_child(moon)

func _model(path: String, at: Vector3, yaw_deg: float, scale_k: float, parent: Node = self) -> Node3D:
	var n := (load(A + path + ".glb") as PackedScene).instantiate() as Node3D
	n.position = at
	n.rotation_degrees.y = yaw_deg
	n.scale = Vector3.ONE * scale_k
	parent.add_child(n)
	return n

func _make_wet(n: Node) -> void:
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		for s in m.mesh.get_surface_count():
			var src := m.mesh.surface_get_material(s)
			if src is StandardMaterial3D:
				if not _wet.has(src):
					var w := (src as StandardMaterial3D).duplicate() as StandardMaterial3D
					w.roughness = 0.12
					w.metallic_specular = 0.8
					_wet[src] = w
				m.set_surface_override_material(s, _wet[src])

# --- streets: a loop, crossroads at the corners ---

func _build_ground_and_roads() -> void:
	var g := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(600, 600)
	g.mesh = pm
	var gm := StandardMaterial3D.new()
	gm.albedo_color = Color("#2C3038")
	gm.roughness = 0.4
	g.material_override = gm
	g.position.y = -0.02
	add_child(g)
	var roads := Node3D.new()
	roads.name = "Roads"
	add_child(roads)
	for z in range(int(Z0), int(Z1) + 1, int(TILE)):   # main street and second avenue, along z
		for x in [X0, X1]:
			var corner: bool = z == int(Z0) or z == int(Z1)
			_make_wet(_model("roads/road-crossroad" if corner else "roads/road-straight",
				Vector3(x, 0, z), 0.0, TILE, roads))
	for x in range(int(X0) - 48, int(X1) + 49, int(TILE)):   # cross streets, along x
		for z in [Z0, Z1]:
			if x == int(X0) or x == int(X1):
				continue
			_make_wet(_model("roads/road-straight", Vector3(x, 0, z), 90.0, TILE, roads))
	for z in range(int(Z0) - 48, int(Z0), int(TILE)):   # streets running off the loop
		for x in [X0, X1]:
			_make_wet(_model("roads/road-straight", Vector3(x, 0, z), 0.0, TILE, roads))
	for z in range(int(Z1) + 8, int(Z1) + 49, int(TILE)):
		for x in [X0, X1]:
			_make_wet(_model("roads/road-straight", Vector3(x, 0, z), 0.0, TILE, roads))

# --- buildings: both sides of every street, skyscrapers behind ---

func _build_buildings() -> void:
	var b := Node3D.new()
	b.name = "Buildings"
	add_child(b)
	var setback := TILE * 0.5 + 1.5 + TILE * 0.45
	for z in range(int(Z0) + 8, int(Z1), int(TILE)):
		_bld(b, Vector3(X0 - setback, 0, z), 90.0)     # west of main street, facing it
		_bld(b, Vector3(X0 + setback, 0, z), -90.0)
		_bld(b, Vector3(X1 - setback, 0, z), 90.0)
		if z != 0:   # the toy store stands at z = 0 on the east side
			_bld(b, Vector3(X1 + setback, 0, z), -90.0)
	for x in range(int(X0) - 40, int(X1) + 41, int(TILE)):
		if x in [int(X0), int(X1)]:
			continue
		_bld(b, Vector3(x, 0, Z0 - setback), 0.0)
		_bld(b, Vector3(x, 0, Z1 + setback), 180.0)
		if x > int(X0) + 4 and x < int(X1) - 4:
			_bld(b, Vector3(x, 0, Z0 + setback), 180.0)
			_bld(b, Vector3(x, 0, Z1 - setback), 0.0)
	for i in 26:   # skyline: tall towers well behind the blocks
		var a := TAU * float(i) / 26.0 + _rng.randf() * 0.1
		var r := _rng.randf_range(120, 170)
		var p := Vector3(24 + cos(a) * r, 0, sin(a) * r)
		_model("buildings/" + TALL[i % TALL.size()], p, _rng.randf() * 360.0, TILE * _rng.randf_range(1.2, 2.0), b)

func _bld(parent: Node3D, at: Vector3, yaw: float) -> void:
	var id: String = BUILDINGS[_rng.randi() % BUILDINGS.size()]
	var n := _model("buildings/" + id, at, yaw, 1.0, parent)
	var size := _local_size(n)   # some Kenney buildings are two lots wide: fit them to one
	var k := TILE * _rng.randf_range(0.95, 1.15)
	k = minf(k, TILE * 0.98 / maxf(size.x, 0.01))
	k = minf(k, TILE * 1.1 / maxf(size.z, 0.01))
	n.scale = Vector3.ONE * k

func _local_size(n: Node3D) -> Vector3:
	var box := AABB()
	var first := true
	for mi in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var b := (n.global_transform.affine_inverse() * m.global_transform) * m.get_aabb() \
			if m.is_inside_tree() else m.transform * m.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box.size

# --- light: warm street lights, neon accents ---

func _build_lights() -> void:
	var l := Node3D.new()
	l.name = "Lights"
	add_child(l)
	for z in range(int(Z0) + 4, int(Z1), 16):
		for x in [X0, X1]:
			_street_light(l, Vector3(x - TILE * 0.5 - 0.6, 0, z), 90.0)
			_street_light(l, Vector3(x + TILE * 0.5 + 0.6, 0, z + 8), -90.0)
	for x in range(int(X0) + 8, int(X1), 16):
		for z in [Z0, Z1]:
			_street_light(l, Vector3(x, 0, z - TILE * 0.5 - 0.6), 0.0)
	var neon := [Color("#FF3D9A"), Color("#28E0FF"), Color("#8B5CFF"), Color("#FFB020")]
	for i in 14:
		var o := OmniLight3D.new()
		var on_main := i % 2 == 0
		o.position = Vector3((X0 if on_main else X1) + (-6.5 if i % 4 < 2 else 6.5), 3.5,
			Z0 + 12 + i * 8.5)
		o.light_color = neon[i % neon.size()]
		o.light_energy = 2.2
		o.omni_range = 9.0
		l.add_child(o)

func _street_light(parent: Node3D, at: Vector3, yaw: float) -> void:
	_model("roads/light-square", at, yaw, TILE)
	var o := OmniLight3D.new()
	o.position = at + Vector3(0, 4.6, 0)
	o.light_color = Color("#FFC985")
	o.light_energy = 3.6
	o.omni_range = 13.0
	o.omni_attenuation = 1.4
	parent.add_child(o)

# --- the toy store at the end of the route ---

func _build_store() -> void:
	var s := Node3D.new()
	s.name = "ToyStore"
	s.position = Vector3(X1 + TILE * 0.5 + 1.5 + TILE * 0.45, 0, 0)
	add_child(s)
	_model("buildings/building-h", Vector3.ZERO, -90.0, TILE * 1.1, s)
	var sign := Label3D.new()
	sign.text = "TOYS"
	sign.font_size = 160
	sign.pixel_size = 0.02
	sign.modulate = Color("#FFE27A")
	sign.outline_size = 24
	sign.outline_modulate = Color("#FF3D9A")
	sign.position = Vector3(-4.2, 6.2, 0)
	sign.rotation_degrees.y = -90.0
	s.add_child(sign)
	var glow := OmniLight3D.new()
	glow.position = Vector3(-6, 4.5, 0)
	glow.light_color = Color("#FFD27A")
	glow.light_energy = 3.0
	glow.omni_range = 12.0
	s.add_child(glow)

# --- the route: the loop in the right-hand lane, ending at the store ---

func _route(start_z: float) -> PackedVector3Array:
	var c := [Vector3(X0, 0, start_z), Vector3(X0, 0, Z1), Vector3(X1, 0, Z1), Vector3(X1, 0, 4.0)]
	var out := PackedVector3Array()
	for i in c.size():
		var d: Vector3 = ((c[i + 1] if i + 1 < c.size() else c[i]) - (c[i - 1] if i > 0 else c[i])).normalized()
		var right := Vector3(-d.z, 0, d.x)
		out.append(c[i] + right * LANE)
	return out

func _path(parent: Node3D, id: String, pts: PackedVector3Array) -> void:
	var p := Path3D.new()
	p.name = id
	var curve := Curve3D.new()
	curve.bake_interval = 0.5
	for i in pts.size():
		var h := Vector3.ZERO
		if i > 0 and i < pts.size() - 1:   # round the corners
			var din := (pts[i] - pts[i - 1]).normalized()
			var dout := (pts[i + 1] - pts[i]).normalized()
			h = (din + dout).normalized() * 6.0
			curve.add_point(pts[i] - din * 6.0, Vector3.ZERO, din * 3.0)
			curve.add_point(pts[i] + dout * 6.0, -dout * 3.0, Vector3.ZERO)
			continue
		curve.add_point(pts[i])
	p.curve = curve
	parent.add_child(p)

func _build_paths() -> void:
	var paths := Node3D.new()
	paths.name = "Paths"
	add_child(paths)
	_path(paths, "chase_van", _route(-40.0))
	var rival := _route(-64.0 - 20.0)
	rival[rival.size() - 1] = Vector3(X1 + LANE, 0, 16.0)   # stops just behind the van
	_path(paths, "chase_rival", rival)

# --- props: the cars ---

func _build_props() -> void:
	var props := Node3D.new()
	props.name = "Props"
	add_child(props)
	_car(props, "van", "cars/delivery", Vector3(X0 - LANE, 0, -40), 0.0)
	_car(props, "rival", "cars/sedan-sports", Vector3(X0 - LANE, 0, -84), 0.0)
	_car(props, "taxi", "cars/taxi", Vector3(X1 + 3.4, 0, -20), 180.0)

func _car(parent: Node3D, id: String, model: String, at: Vector3, yaw: float) -> void:
	var holder := Node3D.new()
	holder.name = id
	holder.position = at
	holder.set_meta("accel", 7.0)   # a chase: quick off the line, hard on the brakes
	holder.rotation_degrees.y = yaw
	parent.add_child(holder)
	_model(model, Vector3.ZERO, 0.0, CAR_SCALE, holder)
	for k in [-1.0, 1.0]:   # headlights
		var h := SpotLight3D.new()
		h.position = Vector3(0.6 * k, 0.8, 2.4)
		h.light_color = Color("#FFF2D6")
		h.light_energy = 4.0
		h.spot_range = 26.0
		h.spot_angle = 28.0
		h.rotation_degrees = Vector3(-6, 180, 0)   # SpotLight points -Z; the car faces +Z
		holder.add_child(h)

# --- marks and camera setups ---

func _build_marks() -> void:
	var m := Node3D.new()
	m.name = "Marks"
	add_child(m)
	for spec in [["van_start", Vector3(X0 - LANE, 0, -40)], ["rival_start", Vector3(X0 - LANE, 0, -84)],
			["store", Vector3(X1 + LANE, 0, 4)], ["voice", Vector3(X0 + 9, 0, -30)],
			["voice2", Vector3(X0 + 10, 0, -30)], ["voice3", Vector3(X0 + 11, 0, -30)]]:
		var mk := Marker3D.new()
		mk.name = spec[0]
		mk.position = spec[1]
		m.add_child(mk)
	start_marks = PackedStringArray(["voice", "voice2", "voice3"])

func _build_setups() -> void:
	var s := Node3D.new()
	s.name = "Setups"
	add_child(s)
	_cam(s, "master", Vector3(-14, 20, -92), Vector3(2, 0, -20), 44)
	_cam(s, "skyline", Vector3(-14, 20, -92), Vector3(2, 0, -20), 44)
	_cam(s, "main_st", Vector3(X0 + 2.4, 1.0, 58), Vector3(X0 - 1.6, 1.2, 10), 28)
	_cam(s, "corner_low", Vector3(X0 + 16, 1.0, Z1 + 2.4), Vector3(X0, 1.2, Z1 - 8), 40)
	_cam(s, "store_close", Vector3(X1 - 2.5, 1.3, 14), Vector3(X1 + 2.0, 1.0, 8), 40)
	_cam(s, "store_front", Vector3(X1 - 1.5, 2.2, 24), Vector3(X1 + 3.5, 2.0, 2), 42)

func _cam(parent: Node3D, id: String, p: Vector3, target: Vector3, fov: float) -> void:
	var c := Camera3D.new()
	c.name = id
	c.fov = fov
	c.far = 1200.0
	parent.add_child(c)
	c.look_at_from_position(p, target, Vector3.UP)

func _hide_voices() -> void:
	for c in get_children():
		if c is Node3D and str(c.get_meta("mark", "")).begins_with("voice"):
			c.visible = false
