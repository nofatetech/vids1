# PuppetBody - BlockyBody with soft shapes: limbs are capsules, torso, hips, hands and feet are
# ellipsoids, the head is a bigger rounded ball, and the face is drawn (oval eyes with pupils,
# brows, a curved mouth) instead of pixels. Same rig, clips, accessories (KIT) and CharacterData
# fields as BlockyBody; only the shapes and the face differ. A role picks it with
# `body = "puppet"`; `render.sh --body puppet` puts the whole cast in it. See
# docs/plan-looks-silent.md §1 (the body and face dials).
class_name PuppetBody
extends BlockyBody

const HEAD_GROW := 1.18        # the head is a bit bigger than the block head: toy proportions
const FACE_RES := 128          # drawn face resolution (px)
const LIMB_RATIO := 1.6        # longest side / next side above this → capsule, else ellipsoid

func _rest_part(attach: Dictionary, bone: String, center: Vector3, size: Vector3, m: Material) -> void:
	var dims := [size.x, size.y, size.z]
	var order := [0, 1, 2]
	order.sort_custom(func(a, b): return dims[a] > dims[b])
	var long: float = dims[order[0]]
	var mid: float = dims[order[1]]
	var mesh: Mesh
	var turn := Basis()
	if long / mid > LIMB_RATIO:
		var c := CapsuleMesh.new()   # along Y; turn it onto the part's long axis
		c.radius = mid * 0.5
		c.height = long
		c.radial_segments = 16
		c.rings = 6
		mesh = c
		if order[0] == 0:
			turn = Basis(Vector3(0, 0, 1), PI / 2)
		elif order[0] == 2:
			turn = Basis(Vector3(1, 0, 0), PI / 2)
	else:
		var sp := SphereMesh.new()   # unit ball scaled to the part's box: an ellipsoid
		sp.radius = 0.5
		sp.height = 1.0
		sp.radial_segments = 20
		sp.rings = 10
		mesh = sp
		turn = Basis.from_scale(size * 1.08)   # a touch bigger so joints overlap, no gaps
	_rest_mesh(attach, bone, mesh, Transform3D(turn, center), m)

func _head_mesh(kit: Node3D, m: Material) -> void:
	var sp := SphereMesh.new()
	sp.radius = 0.5
	sp.height = 1.0
	sp.radial_segments = 24
	sp.rings = 12
	MannequinBody.mesh(kit, sp, HEAD_CENTER, m, HEAD_SIZE * HEAD_GROW * Vector3(1.0, 1.05, 1.0))

## Accessories go soft too: each box becomes an ellipsoid of the same size, so hats, hair and
## beards match the round head. Pushed out a little on the head so they sit on the ball.
func _kit_mesh(kit: Node3D, size: Vector3, center: Vector3, m: Material) -> MeshInstance3D:
	var out := (center - HEAD_CENTER) * (HEAD_GROW - 1.0) * 0.9
	return MannequinBody.mesh(kit, _ball(), center + out, m, size * 1.1)

func _kit_rest(attach: Dictionary, bone: String, center: Vector3, size: Vector3, rot: Vector3, m: Material) -> void:
	var turn := Basis.from_euler(rot * PI / 180.0) * Basis.from_scale(size * 1.08)
	_rest_mesh(attach, bone, _ball(), Transform3D(turn, center), m)

static func _ball() -> SphereMesh:
	var sp := SphereMesh.new()
	sp.radius = 0.5
	sp.height = 1.0
	sp.radial_segments = 20
	sp.rings = 10
	return sp

func _face_pixelated() -> bool:
	return false

func _face_size() -> float:
	return FACE_SIZE * 1.4

func _face_center() -> Vector3:
	# On the front of the ball: the face is small, so a flat quad just in front reads as painted on.
	return HEAD_CENTER + Vector3(0, 0.0, HEAD_SIZE.z * HEAD_GROW / 2 + 0.004)

## The drawn face: brows, oval eyes with pupils and a highlight, and a mouth that is a smile
## (0), a small open mouth (1) or a round open mouth (2). Anti-aliased, transparent elsewhere.
func _face_image(data: CharacterData, state: int) -> Image:
	var n := FACE_RES
	var img := Image.create(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ink := Color(0.10, 0.06, 0.06)
	var brow := data.hair_color.darkened(0.3) if data.has_hair else ink
	var shapes := []   # [kind, params..., color]; drawn in order, later on top
	for side in [-1.0, 1.0]:
		var ex: float = 0.5 + float(side) * 0.17
		shapes.append(["capsule", Vector2(ex - 0.08, 0.27), Vector2(ex + 0.08, 0.25), 0.022, brow])
		shapes.append(["ellipse", Vector2(ex, 0.42), Vector2(0.085, 0.11), Color(0.98, 0.97, 0.95)])
		shapes.append(["ellipse", Vector2(ex + 0.01, 0.44), Vector2(0.05, 0.068), data.eye_color.darkened(0.25)])
		shapes.append(["ellipse", Vector2(ex + 0.01, 0.45), Vector2(0.026, 0.036), Color(0.03, 0.03, 0.04)])
		shapes.append(["ellipse", Vector2(ex - 0.012, 0.41), Vector2(0.014, 0.014), Color(1, 1, 1)])
	match state:
		0:
			shapes.append(["arc", Vector2(0.5, 0.66), Vector2(0.13, 0.07), 0.022, ink])
		1:
			shapes.append(["ellipse", Vector2(0.5, 0.72), Vector2(0.09, 0.045), ink])
		2:
			shapes.append(["ellipse", Vector2(0.5, 0.73), Vector2(0.085, 0.085), ink])
			shapes.append(["ellipse", Vector2(0.5, 0.78), Vector2(0.05, 0.03), Color(0.85, 0.35, 0.35)])
	var aa := 1.5 / float(n)
	for y in n:
		for x in n:
			var p := Vector2((x + 0.5) / n, (y + 0.5) / n)
			var col := Color(0, 0, 0, 0)
			for sh in shapes:
				var d := _sdf(sh, p)
				var cov := clampf(0.5 - d / aa, 0.0, 1.0)
				if cov > 0.0:
					var c: Color = sh[sh.size() - 1]
					col = col.lerp(Color(c.r, c.g, c.b, 1.0), cov) if col.a > 0.0 else Color(c.r, c.g, c.b, cov)
			img.set_pixel(x, y, col)
	return img

## Signed distance (in face units) from p to a shape; < 0 inside.
static func _sdf(sh: Array, p: Vector2) -> float:
	match sh[0]:
		"ellipse":
			var c: Vector2 = sh[1]
			var r: Vector2 = sh[2]
			var q := (p - c) / r
			return (q.length() - 1.0) * minf(r.x, r.y)
		"capsule":
			var a: Vector2 = sh[1]
			var b: Vector2 = sh[2]
			var t := clampf((p - a).dot(b - a) / (b - a).length_squared(), 0.0, 1.0)
			return (p - (a + (b - a) * t)).length() - float(sh[3])
		"arc":   # lower half of an ellipse outline: a smile
			var c2: Vector2 = sh[1]
			var r2: Vector2 = sh[2]
			if p.y < c2.y - 0.01:
				return 1.0
			var q2 := (p - c2) / r2
			return absf(q2.length() - 1.0) * minf(r2.x, r2.y) - float(sh[3])
	return 1.0
