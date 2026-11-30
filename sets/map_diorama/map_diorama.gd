# MapDiorama - a tabletop map that IS the infographic: a generic landmass, a hub, one hero
# store at human scale, a road, and thousands of little store blocks in towns. A script
# drives it with [viz: ...] cues (Stage3D calls cue(verb, args) on the set). Everything is
# procedural and seeded, so every render is identical. No text is built in: labels, counts
# and captions come from the cue arguments, so a client's wording stays in its own script.
#
# Cues (args after `viz:`; `key value` pairs after the command):
#   fly <from_setup> <to_setup> [dur 8]     animate the `fly` setup between two setups
#   stores light [dur 6]                     blocks light up outward from the hero store
#   ring <n> radius <m> [dur 3]              a wave rings out from the hub; blocks inside rise
#   ghost radius <m>                         a dashed goal ring (no number)
#   count <n> [dur 4] [label words...]       a counter rolls up in the corner (count hide)
#   caption <words...> | caption clear       a small corner caption (e.g. "Illustrative data")
#   truck go [dur 8]                         the truck drives the road from the hub to the store
#   props                                    three icons pop in over the store (kit, book, chart)
#   arcs [n 14] [dur 3] | arcs hide          data arcs grow from the hub to towns
#   phone                                    a big phone rises behind the store
#   kpi <label>|<label>|<label>              three KPI objects grow, each with a ghost goal
#   team <label>|<label>|...                 a row of figures lights up one by one
extends "res://domains/set/stage_set.gd"

@export var store_count := 8000
@export var town_count := 70
@export var land_radius := 260.0
@export var seed_value := 4471
@export var primary := Color("#FF6A00")     # action / light / growth highlight
@export var secondary := Color("#1D3A63")   # structure: hub, signs, figures
@export var success := Color("#16A249")     # rising bars, goals met
@export var land_color := Color("#D3C296")
@export var sea_color := Color("#5E97AE")

const HUB := Vector3(-70, 0, -40)
const ROAD := [Vector3(-58, 0, -28), Vector3(-40, 0, -28), Vector3(-22, 0, -6), Vector3(-8, 0, 6), Vector3(7, 0, 6)]
const KPI_AT := Vector3(330, 0, 300)    # islands out at sea: clean backgrounds
const TEAM_AT := Vector3(-360, 0, 300)

var _now := 0.0
var _rng := RandomNumberGenerator.new()
var _mm: MultiMesh
var _mat_stores: ShaderMaterial
var _pos := PackedVector3Array()
var _light := PackedFloat32Array()
var _rise := PackedFloat32Array()
var _height := PackedFloat32Array()
var _towns := PackedVector3Array()
var _anims := []          # {start, dur, fn: Callable(u)} driven each frame
var _fly := {}
var _truck: Node3D
var _hud: CanvasLayer
var _counter: Label
var _counter_sub: Label
var _caption: Label
var _kpi := {}
var _team := []
var _arcs := []          # arc segments, so [viz: arcs hide] can clear them

func _ready() -> void:
	_rng.seed = seed_value
	start_marks = PackedStringArray(["front", "voice", "backstage"])
	_build_marks()
	_build_setups()
	_build_environment()
	_build_plaza_and_store()   # small and walkable: baked into the navmesh
	call_deferred("_build_world")   # big geometry after the navmesh bake (keeps it fast)
	call_deferred("_hide_voices")

func _process(delta: float) -> void:
	_now += delta
	if _mat_stores:
		_mat_stores.set_shader_parameter("now", _now)
	for a in _anims.duplicate():
		var u := clampf((_now - float(a.start)) / maxf(float(a.dur), 0.001), 0.0, 1.0)
		if _now >= float(a.start):
			a.fn.call(u)
		if u >= 1.0:
			_anims.erase(a)
	_update_fly()
	_update_chase()

# --- cues ---

func cue(verb: String, args: String) -> void:
	if verb != "viz":
		return
	var t := args.strip_edges().split(" ", false)
	if t.is_empty():
		return
	var cmd := t[0]
	var kv := _kv(t)
	match cmd:
		"fly": _cue_fly(t[1] if t.size() > 1 else "", t[2] if t.size() > 2 else "", float(kv.get("dur", 8)))
		"stores": _cue_light(float(kv.get("dur", 6)))
		"ring": _cue_ring(float(kv.get("radius", 100)), float(kv.get("dur", 3)))
		"ghost": _cue_ghost(float(kv.get("radius", land_radius * 1.6)))
		"count": _cue_count(int(t[1]) if t.size() > 1 else 0, float(kv.get("dur", 4)), _rest(t, 2, ["dur"]))
		"caption": _cue_caption(_rest(t, 1, []))
		"truck": _cue_truck(float(kv.get("dur", 8)))
		"props": _cue_props()
		"arcs":
			if t.size() > 1 and t[1] == "hide":
				for a in _arcs:
					a.visible = false
				_arcs.clear()
			else:
				_cue_arcs(int(kv.get("n", 14)), float(kv.get("dur", 3)))
		"phone": _cue_phone()
		"kpi": _cue_kpi(_rest(t, 1, []).split("|"))
		"team": _cue_team(_rest(t, 1, []).split("|"))
		_: Log.warning("MapDiorama: unknown viz '%s'" % cmd, "MapDiorama")

func _kv(t: PackedStringArray) -> Dictionary:
	var out := {}
	for i in range(1, t.size() - 1):
		if t[i] in ["dur", "radius", "n"] and t[i + 1].is_valid_float():
			out[t[i]] = t[i + 1]
	return out

## Words from index `from`, skipping `key value` pairs for the given keys.
func _rest(t: PackedStringArray, from: int, keys: Array) -> String:
	var words := []
	var i := from
	while i < t.size():
		if t[i] in keys and i + 1 < t.size():
			i += 2
			continue
		words.append(t[i])
		i += 1
	return " ".join(words)

func _anim(dur: float, fn: Callable, delay := 0.0) -> void:
	_anims.append({"start": _now + delay, "dur": dur, "fn": fn})

# --- marks & setups ---

func _build_marks() -> void:
	var marks := Node3D.new()
	marks.name = "Marks"
	add_child(marks)
	_mark(marks, "front", Vector3(0, 0, 2.6), 0.0)          # in front of the hero store
	_mark(marks, "voice", Vector3(3.5, 0, 9.0), 0.0)        # narrator: hidden, near the camera
	_mark(marks, "backstage", Vector3(9, 0, -9), 0.0)       # out of the store shots
	_mark(marks, "truck_stop", Vector3(5.2, 0, 4.4), 0.0)

func _mark(parent: Node3D, id: String, p: Vector3, yaw: float) -> void:
	var m := Marker3D.new()
	m.name = id
	m.position = p
	m.rotation.y = yaw
	parent.add_child(m)

func _build_setups() -> void:
	var s := Node3D.new()
	s.name = "Setups"
	add_child(s)
	_cam(s, "master", Vector3(4.5, 1.7, 10.0), Vector3(0, 1.5, 0), 34)
	_cam(s, "macro_store", Vector3(4.5, 1.7, 10.0), Vector3(0, 1.5, 0), 34)
	_cam(s, "store_wide", Vector3(-6.5, 3.4, 11), Vector3(0.6, 2.3, 1), 42)
	_cam(s, "aerial_low", Vector3(30, 38, 75), Vector3(-5, 0, 0), 40)
	_cam(s, "aerial_high", Vector3(0, 360, 440), Vector3(-15, 0, -20), 40)
	_cam(s, "map_wide", Vector3(-10, 300, 330), Vector3(-30, 0, -30), 42)
	_cam(s, "top_down", Vector3(-35, 330, 30), Vector3(-35, 0, -15), 40)
	_cam(s, "kpi_table", KPI_AT + Vector3(0, 8.0, 27), KPI_AT + Vector3(0, 2.6, 0), 40)
	_cam(s, "team_line", TEAM_AT + Vector3(0, 3.0, 19), TEAM_AT + Vector3(0, 1.3, 0), 38)
	_cam(s, "road_follow", Vector3.ZERO, Vector3(0, 0, -1), 45)   # moved by the truck chase
	_cam(s, "fly", Vector3(4.5, 1.7, 10.0), Vector3(0, 1.5, 0), 34)    # moved by [viz: fly]

func _cam(parent: Node3D, id: String, p: Vector3, target: Vector3, fov: float) -> void:
	var c := Camera3D.new()
	c.name = id
	c.fov = fov
	c.far = 3000.0
	parent.add_child(c)
	c.position = p
	c.look_at_from_position(p, target, Vector3.UP)

func _cue_fly(from_id: String, to_id: String, dur: float) -> void:
	var a := setup(from_id)
	var b := setup(to_id)
	if a == null or b == null:
		Log.warning("MapDiorama: fly needs two setups (%s, %s)" % [from_id, to_id], "MapDiorama")
		return
	_fly = {"a": a.global_transform, "b": b.global_transform, "fa": a.fov, "fb": b.fov,
		"start": _now, "dur": dur}
	_update_fly()

func _update_fly() -> void:
	if _fly.is_empty():
		return
	var u := clampf((_now - float(_fly.start)) / float(_fly.dur), 0.0, 1.0)
	var e := pow(smoothstep(0.0, 1.0, u), 2.2)   # slow off the ground, then soar
	var c := setup("fly")
	var ta: Transform3D = _fly.a
	var tb: Transform3D = _fly.b
	var q := ta.basis.get_rotation_quaternion().slerp(tb.basis.get_rotation_quaternion(), smoothstep(0.0, 1.0, u))
	c.global_transform = Transform3D(Basis(q), ta.origin.lerp(tb.origin, e))
	c.fov = lerpf(float(_fly.fa), float(_fly.fb), u)

# --- environment ---

func _build_environment() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("#D5E4EA")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#D8E2E8")
	env.ambient_light_energy = 0.5
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.ssao_intensity = 1.6
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.08
	env.fog_enabled = true
	env.fog_light_color = Color("#D5E4EA")
	env.fog_density = 0.00018
	env.fog_aerial_perspective = 0.15
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, 35, 0)
	sun.light_color = Color("#FFF1DE")
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 700.0
	sun.shadow_blur = 1.5
	add_child(sun)

func _mat(c: Color, rough := 0.85, emit := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	return m

func _ghost_mat(c: Color, alpha := 0.28) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	return m

func _box(parent: Node3D, size: Vector3, at: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = m
	mi.position = at
	parent.add_child(mi)
	return mi

func _cyl(parent: Node3D, r: float, h: float, at: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	mi.mesh = cm
	mi.material_override = m
	mi.position = at
	parent.add_child(mi)
	return mi

# --- the hero store (human scale) ---

func _build_plaza_and_store() -> void:
	_box(self, Vector3(44, 0.1, 44), Vector3(0, -0.05, 0), _mat(Color("#CFC8B8")))
	var store := Node3D.new()
	store.name = "HeroStore"
	add_child(store)
	var wall := _mat(Color("#F4EFE6"))
	_box(store, Vector3(6, 3.4, 0.2), Vector3(0, 1.7, -2), wall)            # back
	_box(store, Vector3(0.2, 3.4, 4), Vector3(-3, 1.7, 0), wall)            # sides
	_box(store, Vector3(0.2, 3.4, 4), Vector3(3, 1.7, 0), wall)
	_box(store, Vector3(6.4, 0.25, 4.4), Vector3(0, 3.5, 0), _mat(secondary))   # roof
	_box(store, Vector3(1.2, 3.4, 0.2), Vector3(-2.4, 1.7, 2), wall)       # front pillars
	_box(store, Vector3(1.2, 3.4, 0.2), Vector3(2.4, 1.7, 2), wall)
	_box(store, Vector3(6.2, 0.9, 0.25), Vector3(0, 3.0, 2.05), _mat(secondary))  # sign board
	_box(store, Vector3(4.2, 0.12, 0.05), Vector3(0, 3.0, 2.2), _mat(primary, 0.6, 0.6))  # sign stripe
	for i in 6:   # striped awning
		var c := primary if i % 2 == 0 else Color.WHITE
		var aw := _box(store, Vector3(0.62, 0.06, 1.3), Vector3(-1.55 + i * 0.62, 2.45, 2.6), _mat(c))
		aw.rotation_degrees.x = -18
	_box(store, Vector3(3.2, 1.0, 0.7), Vector3(0, 0.5, 0.6), _mat(Color("#B98B5E")))   # counter
	for row in 3:   # shelves with stock on the back wall
		_box(store, Vector3(5.4, 0.08, 0.6), Vector3(0, 0.6 + row * 0.8, -1.6), _mat(Color("#8E6A48")))
		for k in 9:
			var col: Color = [primary, secondary, success, Color("#E5B23A"), Color("#C9CDD2")][(k + row) % 5]
			var h := 0.25 + _rng.randf() * 0.3
			_box(store, Vector3(0.42, h, 0.4), Vector3(-2.3 + k * 0.57, 0.64 + row * 0.8 + h * 0.5, -1.6), _mat(col))
	for k in 5:   # christmas lights along the sign
		var bulb := _cyl(store, 0.07, 0.14, Vector3(-2.4 + k * 1.2, 2.55, 2.25),
			_mat([Color("#FF3B30"), Color("#FFD60A"), success][k % 3], 0.4, 3.0))
		bulb.rotation_degrees.x = 90
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, 2.8, 0.5)
	lamp.light_color = Color("#FFD9A8")
	lamp.light_energy = 1.4
	lamp.omni_range = 7.0
	store.add_child(lamp)

func _hide_voices() -> void:
	for c in get_children():
		if c is Node3D and str(c.get_meta("mark", "")) == "voice":
			c.visible = false

# --- the world (deferred: big, not walkable) ---

func _build_world() -> void:
	var sea := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(4000, 4000)
	sea.mesh = pm
	sea.material_override = _mat(sea_color, 0.3)
	sea.position.y = -1.2
	add_child(sea)
	_build_land()
	_build_hub()
	_build_road()
	_build_truck()
	_build_towns_and_stores()
	_build_kpi()
	_build_team()
	_build_hud()

func _land_r(theta: float) -> float:
	return land_radius * (1.0 + 0.16 * sin(3.0 * theta + 1.1) + 0.09 * sin(5.0 * theta + 2.3) \
		+ 0.05 * sin(9.0 * theta + 0.4))

func _build_land() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := 180
	var top := -0.11
	var bottom := -1.4
	var centre := Vector3(-30, top, -20)
	for i in n:
		var a0 := TAU * float(i) / n
		var a1 := TAU * float(i + 1) / n
		var p0 := Vector3(cos(a0) * _land_r(a0), top, sin(a0) * _land_r(a0)) + Vector3(-30, 0, -20)
		var p1 := Vector3(cos(a1) * _land_r(a1), top, sin(a1) * _land_r(a1)) + Vector3(-30, 0, -20)
		st.add_vertex(centre); st.add_vertex(p1); st.add_vertex(p0)
		var b0 := Vector3(p0.x, bottom, p0.z)
		var b1 := Vector3(p1.x, bottom, p1.z)
		st.add_vertex(p0); st.add_vertex(p1); st.add_vertex(b1)
		st.add_vertex(p0); st.add_vertex(b1); st.add_vertex(b0)
	st.generate_normals()
	var mi := MeshInstance3D.new()
	mi.mesh = st.commit()
	var m := _mat(land_color)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mi.material_override = m
	add_child(mi)

func _inside_land(p: Vector3, margin := 0.88) -> bool:
	var d := p - Vector3(-30, 0, -20)
	return Vector2(d.x, d.z).length() < _land_r(atan2(d.z, d.x)) * margin

func _build_hub() -> void:
	var hub := Node3D.new()
	hub.name = "Hub"
	hub.position = HUB
	add_child(hub)
	_box(hub, Vector3(30, 9, 18), Vector3(0, 4.5, 0), _mat(secondary))
	_box(hub, Vector3(30.2, 1.2, 18.2), Vector3(0, 7.2, 0), _mat(primary, 0.6, 0.4))
	_box(hub, Vector3(31, 0.6, 19), Vector3(0, 9.2, 0), _mat(Color("#E9E6E0")))
	for k in 5:   # loading docks
		_box(hub, Vector3(3, 4, 0.3), Vector3(-10 + k * 5, 2, 9.1), _mat(Color("#C9CDD2")))
	_box(hub, Vector3(50, 0.08, 34), Vector3(0, -0.04, 6), _mat(Color("#BDB6A6")))

func _build_road() -> void:
	var pts := [HUB + Vector3(0, 0, 10)] + ROAD
	var m := _mat(Color("#6E7378"))
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var seg := _box(self, Vector3(3.2, 0.06, a.distance_to(b) + 3.2), (a + b) * 0.5 + Vector3(0, 0.03, 0), m)
		seg.rotation.y = atan2(b.x - a.x, b.z - a.z)

func _near_road(p: Vector3, d := 5.0) -> bool:
	var pts := [HUB + Vector3(0, 0, 10)] + ROAD
	for i in pts.size() - 1:
		var a := Vector2(pts[i].x, pts[i].z)
		var b := Vector2(pts[i + 1].x, pts[i + 1].z)
		var q := Vector2(p.x, p.z)
		var ab := b - a
		var t := clampf((q - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
		if q.distance_to(a + ab * t) < d:
			return true
	return false

# --- the truck ---

func _build_truck() -> void:
	_truck = Node3D.new()
	_truck.name = "Truck"
	add_child(_truck)
	_box(_truck, Vector3(2.3, 2.4, 5.0), Vector3(0, 1.6, -0.8), _mat(Color.WHITE))
	_box(_truck, Vector3(2.32, 0.5, 5.02), Vector3(0, 1.0, -0.8), _mat(primary))
	_box(_truck, Vector3(2.2, 1.9, 1.7), Vector3(0, 1.35, 2.5), _mat(secondary))
	_box(_truck, Vector3(2.0, 0.7, 0.05), Vector3(0, 1.75, 3.36), _mat(Color("#9FC3D6"), 0.1))
	for x in [-1.1, 1.1]:
		for z in [-2.4, 0.4, 2.5]:
			var w := _cyl(_truck, 0.45, 0.35, Vector3(x, 0.45, z), _mat(Color("#2B2D30")))
			w.rotation_degrees.z = 90
	_place_truck(0.0)

func _road_points() -> Array:
	return [HUB + Vector3(0, 0, 12)] + ROAD

func _place_truck(u: float) -> void:
	var pts := _road_points()
	var total := 0.0
	for i in pts.size() - 1:
		total += (pts[i] as Vector3).distance_to(pts[i + 1])
	var want := total * u
	for i in pts.size() - 1:
		var a: Vector3 = pts[i]
		var b: Vector3 = pts[i + 1]
		var l := a.distance_to(b)
		if want <= l or i == pts.size() - 2:
			var p := a.lerp(b, clampf(want / l, 0.0, 1.0))
			_truck.position = p
			_truck.rotation.y = atan2(b.x - a.x, b.z - a.z)
			return
		want -= l

func _cue_truck(dur: float) -> void:
	_truck.set_meta("driving", true)
	_anim(dur, func(u): _place_truck(smoothstep(0.0, 1.0, u)))
	_anim(dur, func(u): if u >= 1.0: _truck.set_meta("driving", false))

func _update_chase() -> void:
	if _truck == null:
		return
	var c := setup("road_follow")
	var back := -_truck.global_transform.basis.z
	var p := _truck.global_position + back * -16.0 + Vector3(0, 9.0, 0) + _truck.global_transform.basis.x * 7.0
	c.look_at_from_position(p, _truck.global_position + Vector3(0, 1.2, 0) + _truck.global_transform.basis.z * 6.0, Vector3.UP)

# --- the network: towns and store blocks ---

func _build_towns_and_stores() -> void:
	_towns.append(Vector3.ZERO)   # the hero store's own town
	while _towns.size() < town_count:
		var p := Vector3(_rng.randf_range(-320, 260), 0, _rng.randf_range(-300, 260))
		if _inside_land(p, 0.82) and p.distance_to(HUB) > 40:
			_towns.append(p)
	var weights := []
	var wsum := 0.0
	for i in _towns.size():
		var w := 0.4 + pow(_rng.randf(), 2.0) * 2.6   # a few big towns, many small ones
		weights.append(w)
		wsum += w
	for i in _towns.size():
		var n := int(round(store_count * weights[i] / wsum))
		var spread: float = 6.0 + float(weights[i]) * 6.0
		var placed := 0
		var tries := 0
		while placed < n and tries < n * 8:
			tries += 1
			var p: Vector3 = _towns[i] + Vector3(_rng.randfn(0, spread), 0, _rng.randfn(0, spread))
			if not _inside_land(p, 0.95) or _near_road(p, 4.0) or p.length() < 23.0 or p.distance_to(HUB) < 30.0:
				continue
			_pos.append(p)
			placed += 1
	var bm := BoxMesh.new()
	bm.size = Vector3(1, 1, 1)
	_mm = MultiMesh.new()
	_mm.transform_format = MultiMesh.TRANSFORM_3D
	_mm.use_colors = true
	_mm.use_custom_data = true
	_mm.mesh = bm
	_mm.instance_count = _pos.size()
	_light.resize(_pos.size())
	_rise.resize(_pos.size())
	_height.resize(_pos.size())
	var tints := [Color("#F3EEE4"), Color("#E2D8C6"), Color("#D3DAE0"), Color("#EBDCCB")]
	for i in _pos.size():
		var sx := _rng.randf_range(2.2, 3.2)
		var sy := _rng.randf_range(1.6, 2.6)
		var t := Transform3D(Basis.from_euler(Vector3(0, _rng.randf() * TAU, 0)).scaled(Vector3(sx, sy, sx)),
			_pos[i] + Vector3(0, sy * 0.5 - 0.11, 0))
		_mm.set_instance_transform(i, t)
		_mm.set_instance_color(i, tints[i % tints.size()])
		_height[i] = _rng.randf_range(1.5, 6.5)
		_mm.set_instance_custom_data(i, Color(0, 0, 0, 0))
	_mat_stores = ShaderMaterial.new()
	_mat_stores.shader = load("res://sets/map_diorama/store_blocks.gdshader")
	_mat_stores.set_shader_parameter("lit_color", primary)
	_mat_stores.set_shader_parameter("rise_color", success)
	var mmi := MultiMeshInstance3D.new()
	mmi.name = "Stores"
	mmi.multimesh = _mm
	mmi.material_override = _mat_stores
	add_child(mmi)
	Log.info("MapDiorama: %d stores in %d towns" % [_pos.size(), _towns.size()], "MapDiorama")

func _push(i: int) -> void:
	_mm.set_instance_custom_data(i, Color(_light[i], _rise[i], _height[i], 0))

func _cue_light(dur: float) -> void:
	var maxd := 1.0
	for p in _pos:
		maxd = maxf(maxd, p.length())
	for i in _pos.size():
		if _light[i] == 0.0:
			_light[i] = _now + 0.05 + dur * pow(_pos[i].length() / maxd, 0.8)
			_push(i)

func _cue_ring(radius: float, dur: float) -> void:
	var ring := _ring_mesh(primary, false)
	ring.position = HUB + Vector3(0, 0.6, 0)
	add_child(ring)
	_anim(dur, func(u):
		var r := maxf(radius * smoothstep(0.0, 1.0, u), 0.01)
		ring.scale = Vector3(r, 1, r))
	for i in _pos.size():
		var d := _pos[i].distance_to(HUB)
		if d <= radius and _rise[i] == 0.0:
			_rise[i] = _now + dur * smoothstep(0.0, 1.0, d / radius)
			if _light[i] == 0.0:
				_light[i] = _rise[i]
			_push(i)

func _cue_ghost(radius: float) -> void:
	var ring := _ring_mesh(secondary, true)
	ring.position = HUB + Vector3(0, 0.6, 0)
	ring.scale = Vector3(radius, 1, radius)
	add_child(ring)
	_anim(1.5, func(u): ring.transparency = 1.0 - u)

func _ring_mesh(c: Color, dashed: bool) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = 0.985
	tm.outer_radius = 1.0
	tm.rings = 160
	tm.ring_segments = 6
	mi.mesh = tm
	var m := ShaderMaterial.new()
	m.shader = load("res://sets/map_diorama/ring.gdshader")
	m.set_shader_parameter("color", c)
	m.set_shader_parameter("dashed", dashed)
	mi.material_override = m
	mi.scale = Vector3(0.01, 1, 0.01)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi

# --- data arcs, props, phone ---

func _cue_arcs(n: int, dur: float) -> void:
	var m := _mat(primary, 0.4, 2.2)
	var picks := []
	for i in range(1, _towns.size()):
		picks.append(_towns[i])
	picks.sort_custom(func(a, b): return a.distance_to(HUB) < b.distance_to(HUB))
	var step := maxi(1, picks.size() / maxi(n - 1, 1))
	var targets := [Vector3.ZERO]
	for i in range(0, picks.size(), step):
		if targets.size() < n:
			targets.append(picks[i])
	var segs := 28
	for ti in targets.size():
		var p0 := HUB + Vector3(0, 10, 0)
		var p2: Vector3 = targets[ti] + Vector3(0, 1.5, 0)
		var p1 := (p0 + p2) * 0.5 + Vector3(0, p0.distance_to(p2) * 0.35 + 10.0, 0)
		var prev := p0
		for s in range(1, segs + 1):
			var u := float(s) / segs
			var p := p0.lerp(p1, u).lerp(p1.lerp(p2, u), u)
			var seg := _cyl(self, 0.55, prev.distance_to(p), (prev + p) * 0.5, m)
			seg.basis = Basis(Quaternion(Vector3.UP, (p - prev).normalized()))
			seg.visible = false
			_arcs.append(seg)
			seg.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var delay := dur * (float(ti) / targets.size()) * 0.5 + dur * 0.5 * u
			_anim(0.01, func(_u): seg.visible = true, delay)
			prev = p

func _pop(n: Node3D, delay: float, to_scale := 1.0) -> void:
	n.scale = Vector3.ONE * 0.001
	_anim(0.45, func(u):
		var k := 1.0 + 2.7 * pow(u - 1.0, 3.0) + 1.7 * pow(u - 1.0, 2.0)   # ease out back
		n.scale = Vector3.ONE * maxf(k * to_scale, 0.001), delay)

func _cue_props() -> void:
	var at := Vector3(0, 2.9, 3.0)
	var kit := Node3D.new()
	kit.position = at + Vector3(-1.4, 0, 0)
	add_child(kit)
	_box(kit, Vector3(0.42, 0.36, 0.42), Vector3.ZERO, _mat(primary))
	_box(kit, Vector3(0.44, 0.38, 0.07), Vector3.ZERO, _mat(Color.WHITE))
	_box(kit, Vector3(0.07, 0.38, 0.44), Vector3.ZERO, _mat(Color.WHITE))
	var book := Node3D.new()
	book.position = at
	add_child(book)
	var b := _box(book, Vector3(0.36, 0.48, 0.1), Vector3.ZERO, _mat(secondary))
	b.rotation_degrees.y = -20
	_box(book, Vector3(0.3, 0.06, 0.11), Vector3(0, 0.12, 0), _mat(primary))
	var chart := Node3D.new()
	chart.position = at + Vector3(1.4, -0.3, 0)
	add_child(chart)
	for k in 3:
		var h := 0.15 + k * 0.14
		_box(chart, Vector3(0.11, h, 0.11), Vector3(-0.15 + k * 0.15, h * 0.5, 0), _mat(success))
	for i in 3:
		_pop([kit, book, chart][i], i * 0.9, 1.7)
		var node: Node3D = [kit, book, chart][i]
		_anim(30.0, func(u): node.rotation.y = u * 18.0, i * 0.9)

func _cue_phone() -> void:
	var ph := Node3D.new()
	ph.position = Vector3(0, -3, -3.2)
	add_child(ph)
	_box(ph, Vector3(1.6, 3.0, 0.16), Vector3.ZERO, _mat(Color("#22252A"), 0.3))
	_box(ph, Vector3(1.44, 2.7, 0.02), Vector3(0, 0, 0.09), _mat(Color("#F7F7F5"), 0.5, 0.25))
	_box(ph, Vector3(1.44, 0.4, 0.03), Vector3(0, 1.15, 0.1), _mat(secondary, 0.5, 0.5))
	for r in 3:
		for c2 in 2:
			_box(ph, Vector3(0.6, 0.5, 0.03), Vector3(-0.34 + c2 * 0.68, 0.55 - r * 0.62, 0.1),
				_mat([primary, success, Color("#E3E8EC")][(r + c2) % 3], 0.5, 0.35))
	_box(ph, Vector3(1.2, 0.26, 0.03), Vector3(0, -1.15, 0.1), _mat(primary, 0.5, 0.8))
	_anim(2.2, func(u): ph.position.y = lerpf(-3.0, 4.7, smoothstep(0.0, 1.0, u)))
	_anim(40.0, func(u): ph.rotation.y = sin(u * 20.0) * 0.18, 2.2)

# --- KPIs: three objects, each a solid start and a ghost goal ---

func _build_kpi() -> void:
	var root := Node3D.new()
	root.name = "KPI"
	root.position = KPI_AT
	add_child(root)
	_box(root, Vector3(26, 2.0, 14), Vector3(0, -0.4, 0), _mat(Color("#F2EEE6")))
	var coins := []
	for k in 16:
		var c := _cyl(root, 1.4, 0.32, Vector3(-8, 0.76 + k * 0.34, 0), _mat(Color("#E5B23A"), 0.35))
		c.visible = false
		coins.append(c)
	var ghost_coins := _cyl(root, 1.45, 16 * 0.34, Vector3(-8, 0.6 + 8 * 0.34, 0), _ghost_mat(Color.WHITE))
	ghost_coins.visible = false
	var blocks := []
	for k in 25:
		var bx := _box(root, Vector3(0.8, 0.8, 0.8), Vector3(-1.8 + (k % 5) * 0.9, 1.0, -1.8 + (k / 5) * 0.9),
			_mat(Color("#D7D3CA")))
		blocks.append(bx)
	var watch := Node3D.new()
	watch.position = Vector3(8, 3.0, 0)
	root.add_child(watch)
	var face := _cyl(watch, 2.1, 0.3, Vector3.ZERO, _mat(Color.WHITE))
	face.rotation_degrees.x = 90
	var rim := _cyl(watch, 2.3, 0.26, Vector3(0, 0, -0.05), _mat(secondary))
	rim.rotation_degrees.x = 90
	var hand := Node3D.new()
	hand.position = Vector3(0, 0, 0.2)
	watch.add_child(hand)
	_box(hand, Vector3(0.14, 1.7, 0.06), Vector3(0, 0.8, 0), _mat(primary, 0.5, 0.6))
	_box(watch, Vector3(0.5, 0.5, 0.3), Vector3(0, 2.5, 0), _mat(secondary))
	var labels := []
	for x in [-8, 0, 8]:
		var l := Label3D.new()
		l.position = Vector3(x, 6.5, 0)
		l.font_size = 72
		l.pixel_size = 0.012
		l.modulate = secondary
		l.outline_size = 0
		root.add_child(l)
		labels.append(l)
	_kpi = {"coins": coins, "ghost": ghost_coins, "blocks": blocks, "hand": hand, "labels": labels}

func _cue_kpi(names: PackedStringArray) -> void:
	for i in mini(names.size(), 3):
		_kpi.labels[i].text = names[i].strip_edges()
	_kpi.ghost.visible = true
	for k in 8:   # start: half the stack; the ghost shows where the goal is
		var c: MeshInstance3D = _kpi.coins[k]
		_anim(0.01, func(_u): c.visible = true, 0.25 * k)
	var lit := _mat(primary, 0.6, 0.9)
	for k in 10:
		var b: MeshInstance3D = _kpi.blocks[k * 2]
		_anim(0.01, func(_u): b.material_override = lit, 0.2 * k)
	var hand: Node3D = _kpi.hand
	_anim(12.0, func(u): hand.rotation.z = -u * TAU * 3.0)

# --- the team: a row of figures that light up in turn ---

func _build_team() -> void:
	var root := Node3D.new()
	root.name = "Team"
	root.position = TEAM_AT
	add_child(root)
	_box(root, Vector3(22, 1.6, 6), Vector3(0, -0.6, 0), _mat(Color("#E9E4DA")))
	for k in 7:
		var fig := Node3D.new()
		fig.position = Vector3(-8.4 + k * 2.8, 0.2, 0)
		root.add_child(fig)
		var body := _cyl(fig, 0.42, 1.3, Vector3(0, 0.65, 0), _mat(secondary))
		var head := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = 0.34
		sm.height = 0.68
		head.mesh = sm
		head.material_override = _mat(Color("#E8C9A6"))
		head.position = Vector3(0, 1.65, 0)
		fig.add_child(head)
		var halo := _cyl(fig, 0.75, 0.05, Vector3(0, 0.03, 0), _mat(Color("#D7D3CA")))
		var l := Label3D.new()
		l.position = Vector3(0, 2.35, 0)
		l.font_size = 40
		l.pixel_size = 0.01
		l.modulate = secondary
		l.outline_size = 0
		fig.add_child(l)
		_team.append({"body": body, "halo": halo, "label": l})

func _cue_team(names: PackedStringArray) -> void:
	var lit := _mat(primary, 0.5, 1.8)
	var badge := _mat(primary)
	for k in mini(names.size(), _team.size()):
		var f: Dictionary = _team[k]
		f.label.text = names[k].strip_edges()
		_anim(0.01, func(_u):
			f.halo.material_override = lit
			f.body.material_override = badge, 0.55 * k)

# --- HUD: counter and caption (above the style pass, so they stay crisp) ---

func _build_hud() -> void:
	_hud = CanvasLayer.new()
	_hud.layer = 105
	add_child(_hud)
	var vp := get_viewport().get_visible_rect().size
	_counter = Label.new()
	_counter.add_theme_font_size_override("font_size", int(vp.y * 0.085))
	_counter.add_theme_color_override("font_color", secondary)
	_counter.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_counter.position = Vector2(vp.x * 0.5, vp.y * 0.04)
	_counter.size = Vector2(vp.x * 0.46, vp.y * 0.12)
	_counter.visible = false
	_hud.add_child(_counter)
	_counter_sub = Label.new()
	_counter_sub.add_theme_font_size_override("font_size", int(vp.y * 0.032))
	_counter_sub.add_theme_color_override("font_color", primary)
	_counter_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_counter_sub.position = Vector2(vp.x * 0.5, vp.y * 0.155)
	_counter_sub.size = Vector2(vp.x * 0.46, vp.y * 0.05)
	_hud.add_child(_counter_sub)
	_caption = Label.new()
	_caption.add_theme_font_size_override("font_size", int(vp.y * 0.026))
	_caption.add_theme_color_override("font_color", Color(secondary, 0.75))
	_caption.position = Vector2(vp.x * 0.035, vp.y * 0.045)
	_hud.add_child(_caption)

func _cue_count(n: int, dur: float, label: String) -> void:
	if label == "hide" or (n == 0 and label == ""):
		_counter.visible = false
		_counter_sub.text = ""
		return
	_counter.visible = true
	_counter_sub.text = label
	_anim(dur, func(u):
		var v := int(round(n * smoothstep(0.0, 1.0, u)))
		_counter.text = _thousands(v))

func _thousands(v: int) -> String:
	var s := str(v)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out

func _cue_caption(text: String) -> void:
	_caption.text = "" if text == "clear" else text
