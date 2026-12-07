# set_snapshot - one PNG per camera setup of a set, to look at a set's design without a render.
#   godot --path . --rendering-method forward_plus -s tools/set_snapshot.gd -- sets/<id> <out_dir> [WxH]
# Renders in a fixed-size SubViewport, so the window size (tiling WMs) doesn't matter.
# Needs a display, like any render.
extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() < 2:
		printerr("usage: -s tools/set_snapshot.gd -- sets/<id> <out_dir> [WxH]")
		quit(1)
		return
	var set_dir: String = args[0].trim_suffix("/")
	var out: String = args[1]
	var size := Vector2i(1920, 1080)
	if args.size() > 2:
		var wh: PackedStringArray = args[2].split("x")
		size = Vector2i(int(wh[0]), int(wh[1]))
	DirAccess.make_dir_recursive_absolute(out)
	var vp := SubViewport.new()
	vp.size = size
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var packed := load("res://%s/set.tscn" % set_dir) as PackedScene
	var s := packed.instantiate()
	vp.add_child(s)
	for i in 5:
		await process_frame
	var setups := s.get_node_or_null("Setups")
	if setups == null:
		printerr("set_snapshot: no Setups/ in ", set_dir)
		quit(1)
		return
	for cam in setups.get_children():
		if not cam is Camera3D:
			continue
		(cam as Camera3D).make_current()
		for i in 6:
			await process_frame
		await RenderingServer.frame_post_draw
		var path := out.path_join("%s.png" % cam.name)
		vp.get_texture().get_image().save_png(path)
		print("set_snapshot: ", path)
	quit()
