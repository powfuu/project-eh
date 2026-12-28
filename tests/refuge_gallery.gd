extends "res://tests/map_connections.gd"

const Weather = Stage.WorldWeather
const Chapel = preload("res://scripts/chapel_layers.gd")
const VIEWS: Array[float] = [-17.5, -11.3, -2.25, 0.0, 5.25, 11.4, 16.5, 18.5, 20.0]

func run() -> void:
	set_meta(&"new_game", true)
	var view: SubViewport = SubViewport.new()
	view.size = Vector2i(1280, 720)
	view.size_2d_override = Vector2i(1600, 900)
	view.size_2d_override_stretch = true
	view.transparent_bg = true
	view.disable_3d = true
	view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	var game: Game = preload("res://scenes/EchoesOfDawn.tscn").instantiate()
	view.add_child(game)
	game.test_mode = true
	game.set_physics_process(false)
	var stage: Stage = game.get_node("Stage")
	stage.set_process(false)
	game.panel = "shop"
	var saved: Dictionary = game.realm.state().duplicate(true)
	var passed: bool = await check_installation(stage)
	if passed and game.realm.state() != saved:
		push_error("La instalación del decorado modificó el progreso")
		passed = false
	if passed and stage.chapel.gallery:
		passed = await check_gallery(stage, view)
	view.queue_free()
	await process_frame
	quit(0 if passed else 1)

func check_installation(stage: Stage) -> bool:
	var chapel: Chapel = stage.chapel
	var art: Dictionary[String, Texture2D] = {}
	var imported: int = 0
	for file: String in Weather.REFUGE_SURFACES:
		if ResourceLoader.exists(Weather.REFUGE_DIR + file): imported += 1
	if imported == 0:
		art["Plano.png"] = Stage.REFUGE_PLATE
		chapel.install_gallery(art)
		assert(not chapel.gallery and stage.refuge_plate() == Stage.REFUGE_PLATE)
		assert(chapel.get_node("Facade").visible and chapel.bell.visible)
		if not OS.get_cmdline_user_args().has("--preview"):
			print("PASS Refugio original sin paquete. Para probar el arte antes de importar, usar -- --preview")
			return true
		var folder: String = OS.get_environment("LEMON_PREVIEW").path_join("files/art/mundo/refugio_alba")
		for file: String in Weather.REFUGE_SURFACES:
			var path: String = folder.path_join(file)
			assert(FileAccess.file_exists(path), "No se encontró " + file)
			var image: Image = Image.load_from_file(path)
			assert(image and not image.is_empty(), file)
			art[file] = ImageTexture.create_from_image(image)
		chapel.install_gallery(art)
	else:
		assert(imported == Weather.REFUGE_SURFACES.size(), "Faltan piezas del Refugio")
		var limit: int = Time.get_ticks_msec() + 15000
		while not chapel.gallery and Time.get_ticks_msec() < limit:
			await process_frame
	assert(chapel.gallery and stage.refuge_plate() != Stage.REFUGE_PLATE)
	var count: int = chapel.get_child_count()
	chapel._lemon_hot_reload()
	chapel.install_gallery(art)
	assert(chapel.get_child_count() == count and chapel.gallery.get_child_count() == 4)
	assert(chapel.bell.is_visible_in_tree() == chapel.is_visible_in_tree())
	assert(not chapel.get_node("Facade").visible and chapel.flames.is_empty())
	assert(chapel.gallery.ladder.get_size() == Vector2(1254, 1254))
	assert(chapel.gallery.gate.get_size() == Vector2(724, 2172))
	assert(stage.stage_ink.get_shader_parameter(&"paving_art").get_size() == Vector2(2172, 724))
	assert(check_trail(stage))
	return true

func check_gallery(stage: Stage, view: SubViewport) -> bool:
	var passed: bool = true
	var frames: int = 0
	reference = reference_contrast(view.size.y)
	for minute: int in [720, 0]:
		stage.game.dev_minute = minute
		stage.update_sun(10.0)
		for mode: int in Air.COUNT.size():
			for x: float in VIEWS:
				stage.clock += 0.13
				passed = await check_frame(stage, view, x, mode) and passed
				for paint: ShaderMaterial in stage.chapel.gallery.paints:
					assert(paint.get_shader_parameter(&"weather") == mode)
					assert(is_equal_approx(paint.get_shader_parameter(&"weather_strength"), stage.weather_strength))
				frames += 1
			if mode != Air.CLEAR:
				passed = await check_frame(stage, view, 0.0, mode, 0.5) and passed
				frames += 1
	paused = true
	view.size = Vector2i(3840, 2160)
	reference = reference_contrast(view.size.y)
	for x: float in [-12.0, 0.0, 16.5]:
		passed = await check_frame(stage, view, x) and passed
	paused = false
	if passed:
		print("PASS Refugio · 9 piezas, recarga, calzada, %d vistas a 720p y 3 en pausa a 4K · %s" % [frames, DisplayServer.get_name()])
	return passed
