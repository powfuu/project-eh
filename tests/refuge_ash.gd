extends "res://tests/map_connections.gd"

const Weather = Stage.WorldWeather

func check_frames(stage: Stage, view: SubViewport) -> bool:
	var path: String = Weather.ASH_DIR + "Capilla.png"
	var texture: Texture2D
	if OS.get_cmdline_user_args().has("--preview"):
		var folder: String = OS.get_environment("LEMON_PREVIEW")
		var image: Image = Image.load_from_file(folder.path_join("files/art/mundo/refugio_ceniza/Capilla.png"))
		assert(image and not image.is_empty())
		texture = ImageTexture.create_from_image(image)
		texture.take_over_path(path)
	elif ResourceLoader.exists(path):
		texture = load(path) as Texture2D
	else:
		push_error("Falta la capilla del Refugio")
		return false
	assert(stage.stage_ink.get_shader_parameter(&"ash_chapel"))
	assert(stage.stage_ink.get_shader_parameter(&"paving_art") == stage.chapel.WALL)
	# Simular una versión anterior en memoria sin escribir en el proyecto.
	var canopy: ShaderInclude = load("res://scripts/cherry_blossoms.gdshaderinc")
	var source: String = canopy.code
	canopy.code = source + "\n"
	stage._lemon_hot_reload()
	assert(canopy.code == source, "El Valle y el Refugio conservan la copa anterior en caché")
	var count: int = stage.chapel.get_child_count()
	for attempt: int in 2:
		stage.chapel._lemon_hot_reload()
		var deadline: int = Time.get_ticks_msec() + 15000
		while not stage.chapel.pending.is_empty() and Time.get_ticks_msec() < deadline:
			await process_frame
		assert(stage.chapel.pending.is_empty())
		assert(stage.stage_ink.get_shader_parameter(&"ash_chapel"))
		assert(stage.stage_ink.get_shader_parameter(&"paving_art") == texture)
		assert(stage.chapel.get_child_count() == count and stage.chapel.flames.size() == 3)
		assert(stage.chapel.bell.visible and not stage.chapel.far_trees.visible)
		for label: String in ["WestAisle", "Facade", "EastAisle"]:
			assert((stage.chapel.get_node(label) as Sprite2D).texture == texture)
	print("PASS Capilla, losas y recarga")
	if not await check_parallax(stage):
		return false
	return await super.check_frames(stage, view)

func check_parallax(stage: Stage) -> bool:
	var game: Game = stage.game
	game.realm.bind_district(game, 0)
	game.panel = "shop"
	var start: Vector4
	for x: float in [0.0, 3.0, -3.0, 0.0]:
		game.cam = Vector2(x, game.camera_height())
		stage.queue_redraw()
		if DisplayServer.get_name() == "headless":
			await process_frame
			await process_frame
		else:
			await RenderingServer.frame_post_draw
		var sky: Vector4 = stage.chapel.canopy.get_shader_parameter(&"sky")
		var forest_x: float = stage.chapel.woodland.position.x
		var sky_x: float = forest_x - sky.x * stage.chapel.WOODLAND.get_width() * stage.chapel.woodland.scale.x
		var layers := Vector4(sky_x, forest_x, stage.chapel.near_trees.position.x, stage.chapel.position.x)
		assert(stage.chapel.woodland.is_visible_in_tree() and stage.chapel.near_trees.is_visible_in_tree())
		if start == Vector4.ZERO:
			start = layers
		elif x == 0.0:
			assert(layers.is_equal_approx(start))
		else:
			var speeds := (start - layers) / (x * stage.u)
			assert(0.0 < speeds.x and speeds.x < speeds.y and speeds.y < speeds.z and speeds.z < speeds.w and speeds.w < 1.0)
	print("PASS Paralaje de las nubes, bosque, árboles y capilla en ambos sentidos")
	return true
