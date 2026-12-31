extends StageSet

var _stats_box: PanelContainer
var _stats_list: VBoxContainer
var _stats: Dictionary = {}
var _map_labels: Dictionary = {}

func _ready() -> void:
	_build_map()
	_aim_cameras()

func cue(verb: String, args: String) -> void:
	match verb:
		"stat":
			_set_stat(args)
		"stats":
			if args.strip_edges() == "off" and _stats_box:
				_stats_box.visible = false
		"focus":
			_focus_labels(args.strip_edges().to_lower())
		_:
			Log.warning("makers_world: unknown cue '%s'" % verb, "Set")

func _build_map() -> void:
	# A conceptual regional map, not a detailed model of either site.
	_box("Map edge", Vector3(0, -0.3, 0), Vector3(25.5, 0.6, 13.5), Color("#38464a"))
	_box("Regional land", Vector3(0, 0.04, 0), Vector3(25.2, 0.08, 13.2), Color("#87977d"))

	# Soft terrain shapes give the map a sense of place without claiming real geography.
	_flat_landform("North ridge", Vector3(0, 0.10, -4.0), Vector3(7.0, 0.12, 2.2), Color("#91a184"))
	_flat_landform("South hills", Vector3(2.0, 0.10, 4.5), Vector3(8.0, 0.12, 2.0), Color("#7f9276"))
	_flat_landform("West green", Vector3(-10.2, 0.10, -3.8), Vector3(3.4, 0.12, 2.2), Color("#94a486"))

	_build_city_marker()
	_build_track_marker()
	_build_route()
	_build_activity_data()
	_build_map_labels()
	_build_light()

func _build_city_marker() -> void:
	# A few abstract city blocks. The hub itself is one outdoor marker, not a floor plan.
	_flat_landform("City zone", Vector3(-7.3, 0.12, 1.3), Vector3(5.4, 0.1, 4.6), Color("#a5a79c"))
	_box("City block", Vector3(-9.7, 0.52, -0.1), Vector3(1.45, 0.78, 1.05), Color("#aeb3b0"))
	_box("City block", Vector3(-8.0, 0.42, -0.55), Vector3(1.2, 0.58, 1.25), Color("#c0c0b4"))
	_box("City block", Vector3(-6.2, 0.62, -0.15), Vector3(1.5, 0.98, 1.3), Color("#aab2b1"))
	_box("City block", Vector3(-9.3, 0.39, 2.0), Vector3(1.35, 0.52, 1.2), Color("#c3c2b7"))
	_box("City block", Vector3(-6.8, 0.43, 2.35), Vector3(1.5, 0.6, 1.1), Color("#b8b9af"))

	# The club is represented by a bright pin and a small open canopy symbol.
	_cylinder_at("City hub marker base", 0.72, 0.16, Vector3(-7.3, 0.26, 1.35), Color("#e5a64f"))
	_cylinder_at("City hub marker stem", 0.09, 0.75, Vector3(-7.3, 0.72, 1.35), Color("#e5a64f"))
	_sphere_at("City hub marker", 0.27, Vector3(-7.3, 1.18, 1.35), Color("#f6c56b"), true)
	_box("Open hub canopy", Vector3(-7.3, 0.75, 1.35), Vector3(1.55, 0.1, 1.2), Color("#e8c77f"))

func _build_track_marker() -> void:
	_flat_landform("Track zone", Vector3(7.1, 0.12, -0.65), Vector3(6.2, 0.1, 5.4), Color("#78916f"))
	var loop_mesh := TorusMesh.new()
	loop_mesh.inner_radius = 0.78
	loop_mesh.outer_radius = 0.96
	loop_mesh.rings = 18
	loop_mesh.ring_segments = 18
	var loop := MeshInstance3D.new()
	loop.name = "Track hub marker"
	loop.mesh = loop_mesh
	loop.scale = Vector3(2.25, 0.16, 1.5)
	loop.position = Vector3(7.1, 0.28, -0.65)
	loop.material_override = _mat(Color("#3c4848"), 0.94)
	add_child(loop)
	var marker := _cylinder_at("Track marker", 0.18, 1.1, Vector3(7.1, 0.8, -0.65), Color("#efb65f"))
	marker.rotation_degrees.z = 18
	_sphere_at("Track marker cap", 0.24, Vector3(7.1, 1.45, -0.65), Color("#f4cd7b"), true)

func _build_route() -> void:
	# A simple highlighted connection; it does not represent the actual road geometry.
	var points := [
		Vector3(-6.25, 0.32, 1.25),
		Vector3(-4.0, 0.32, -0.5),
		Vector3(-1.1, 0.32, -1.0),
		Vector3(1.6, 0.32, 0.45),
		Vector3(4.8, 0.32, -0.45),
		Vector3(6.0, 0.32, -0.65),
	]
	for i in range(points.size() - 1):
		_beam("Shared route", points[i], points[i + 1], 0.09, Color("#52d0c8"))
	for i in range(1, points.size() - 1):
		_sphere_at("Route node", 0.12, points[i] + Vector3(0, 0.06, 0), Color("#8cf0df"), true)

	# One mobile workshop vehicle is a simple map symbol travelling between hubs.
	_build_vehicle("Mobile club truck", Vector3(0.4, 0.58, -0.2))

func _build_activity_data() -> void:
	# Dots represent groups of participants, not individual character models.
	var city_points := [
		Vector3(-8.05, 1.55, 1.0), Vector3(-7.65, 1.62, 1.05), Vector3(-7.25, 1.55, 1.0),
		Vector3(-7.85, 1.62, 1.48), Vector3(-7.45, 1.55, 1.5), Vector3(-7.05, 1.62, 1.48),
	]
	var track_points := [
		Vector3(6.55, 1.02, -0.25), Vector3(6.95, 1.08, -0.2), Vector3(7.35, 1.02, -0.25),
		Vector3(6.75, 1.08, 0.2), Vector3(7.15, 1.02, 0.25), Vector3(7.55, 1.08, 0.2),
	]
	for p in city_points:
		_data_dot(p, Color("#55dfd1"))
	for p in track_points:
		_data_dot(p, Color("#f2bd63"))

func _build_map_labels() -> void:
	_map_label("CITY HUB", Vector3(-7.3, 2.0, 1.35), "city")
	_map_label("TRACK HUB", Vector3(7.1, 2.25, -0.65), "track")
	_map_label("~100 km", Vector3(0.0, 1.55, -1.7), "route")
	_map_label("PARTICIPANT ACTIVITY", Vector3(-7.3, 2.3, 2.5), "activity")

func _build_vehicle(label: String, at: Vector3) -> void:
	_box(label + " body", at, Vector3(1.7, 0.58, 0.82), Color("#eee9dc"))
	_box(label + " cab", at + Vector3(0.85, 0.02, 0), Vector3(0.62, 0.52, 0.78), Color("#d99e53"))
	_box(label + " window", at + Vector3(0.9, 0.17, 0.41), Vector3(0.36, 0.23, 0.03), Color("#5b8490"))
	for x in [-0.5, 0.72]:
		var wheel := _cylinder_at("Truck wheel", 0.17, 0.11,
			at + Vector3(x, -0.3, 0.42), Color("#303638"))
		wheel.rotation_degrees.x = 90

func _build_light() -> void:
	var sun := DirectionalLight3D.new()
	sun.name = "Soft map daylight"
	sun.rotation_degrees = Vector3(-54, -28, 0)
	sun.light_color = Color("#fff0d6")
	sun.light_energy = 1.2
	sun.shadow_enabled = true
	add_child(sun)

func _flat_landform(label: String, at: Vector3, size: Vector3, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 1.0
	mesh.height = 2.0
	var form := MeshInstance3D.new()
	form.name = label
	form.mesh = mesh
	form.position = at
	form.scale = size * 0.5
	form.material_override = _mat(color)
	add_child(form)

func _box(label: String, pos: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = pos
	node.material_override = _mat(color)
	add_child(node)
	return node

func _cylinder_at(label: String, radius: float, height: float, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color)
	add_child(node)
	return node

func _sphere_at(label: String, radius: float, at: Vector3, color: Color, emissive: bool = false) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color, 0.35, emissive)
	add_child(node)
	return node

func _data_dot(at: Vector3, color: Color) -> void:
	_sphere_at("Participant data dot", 0.14, at, color, true)

func _beam(label: String, a: Vector3, b: Vector3, width: float, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = Vector3(width, 0.055, a.distance_to(b))
	var node := MeshInstance3D.new()
	node.name = label
	node.mesh = mesh
	node.position = (a + b) * 0.5
	node.material_override = _mat(color, 0.4, true)
	add_child(node)
	node.look_at(b, Vector3.UP)

func _label(text: String, pos: Vector3, color: Color, size: int = 40) -> Label3D:
	var label := Label3D.new()
	label.name = text.replace(" ", "").replace("~", "Approx")
	label.text = text
	label.position = pos
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = size
	label.pixel_size = 0.006
	label.outline_size = 8
	label.modulate = color
	label.outline_modulate = Color("#263137")
	add_child(label)
	return label

func _map_label(text: String, pos: Vector3, id: String) -> void:
	_map_labels[id] = _label(text, pos, Color("#fff5dc"), 38 if id != "route" else 32)

func _mat(color: Color, roughness: float = 0.75, emissive: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	if emissive:
		m.emission_enabled = true
		m.emission = color
		m.emission_energy_multiplier = 1.2
	return m

func _aim_cameras() -> void:
	var targets := {
		"master": Vector3(0, 0.1, 0),
		"city": Vector3(-7.3, 0.2, 1.3),
		"track": Vector3(7.1, 0.2, -0.65),
		"route": Vector3(0, 0.2, 0),
	}
	for key in targets:
		var camera := setup(key)
		if camera:
			camera.look_at_from_position(camera.position, targets[key], Vector3.UP)

func _focus_labels(which: String) -> void:
	if which == "all":
		for label in _map_labels.values():
			(label as Label3D).visible = true
		return
	for name in _map_labels:
		(_map_labels[name] as Label3D).visible = name == which

func _set_stat(args: String) -> void:
	var eq := args.rfind("=")
	if eq < 1:
		Log.warning("makers_world: stat needs Label=value", "Set")
		return
	var key := args.left(eq).strip_edges()
	var value := args.substr(eq + 1).strip_edges()
	_ensure_stats()
	_stats_box.visible = true
	if not _stats.has(key):
		var row := Label.new()
		row.add_theme_font_size_override("font_size", 20)
		row.add_theme_color_override("font_color", Color("#effafc"))
		_stats_list.add_child(row)
		_stats[key] = row
	(_stats[key] as Label).text = "%s   %s" % [key, value]

func _ensure_stats() -> void:
	if _stats_box:
		return
	var layer := CanvasLayer.new()
	layer.layer = 8
	add_child(layer)
	_stats_box = PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.04, 0.09, 0.13, 0.9)
	style.border_color = Color("#62d9d0")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	_stats_box.add_theme_stylebox_override("panel", style)
	_stats_box.anchor_left = 1.0
	_stats_box.anchor_right = 1.0
	_stats_box.offset_left = -380
	_stats_box.offset_right = -28
	_stats_box.offset_top = 28
	layer.add_child(_stats_box)
	_stats_list = VBoxContainer.new()
	_stats_box.add_child(_stats_list)
	var title := Label.new()
	title.text = "CONCEPT MAP · NOT TO SCALE"
	title.add_theme_font_size_override("font_size", 16)
	title.add_theme_color_override("font_color", Color("#78e4dc"))
	_stats_list.add_child(title)
