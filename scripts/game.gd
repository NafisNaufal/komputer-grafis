extends Node2D

const Cargo = preload("res://scripts/cargo.gd")
const Pickup = preload("res://scripts/pickup.gd")
const Street = preload("res://scripts/street.gd")
const DROP_SOUND = preload("res://assets/audio/drop.wav")
const IMPACT_SOUND = preload("res://assets/audio/impact.wav")
const JOLT_SOUND = preload("res://assets/audio/jolt.wav")
const WIN_SOUND = preload("res://assets/audio/win.wav")
const INK := Color("#223347")
const PAPER := Color("#fff0d6")
const MINT := Color("#9acbbb")
const GOLD := Color("#f5bc78")
const BED := Vector2(438, 554)
const CHALLENGE := [0, 4, 5, 8, 1, 6, 2, 7, 3, 10, 11, 9]
const MODES := ["Endless Pindahan", "Challenge", "Chaos"]

enum State { MENU, PLAY, PAUSED, RESULT }

var state := State.MENU
var mode := 0
var english := false
var settings := ConfigFile.new()
var records := [0, 0, 0]
var cargo_bag: Array[int] = []
var bodies: Array[RigidBody2D] = []
var pending: RigidBody2D
var landed_time := 0.0
var score := 0
var elapsed := 0.0
var next_jolt := 9.0
var jolt_direction := 1.0
var result_id := ""
var result_en := ""
var aim := BED + Vector2(0, -290)
var aim_angle := 0.0
var aim_height := 264.0
var current_item := -1
var next_item := -1
var tilt_velocity := 0.0
var tilt := 0.0
var shake := 0.0
var effects: Array[Dictionary] = []

var sound: AudioStreamPlayer
var truck: AnimatableBody2D
var camera: Camera2D
var ui: Control
var hud_art: Node2D
var scene_art: Node2D
var title_font: FontVariation
var score_label: Label
var status_label: Label
var next_label: Label
var held_label: Label


func _ready() -> void:
	sound = AudioStreamPlayer.new()
	add_child(sound)
	settings.load("user://kostastrophe.cfg")
	english = settings.get_value("game", "english", false)
	for index in range(records.size()):
		records[index] = settings.get_value("records", str(index), 0)
	title_font = FontVariation.new()
	title_font.base_font = ThemeDB.fallback_font
	title_font.variation_embolden = 1.0
	var background := CanvasLayer.new()
	background.layer = -1
	add_child(background)
	background.add_child(Street.new())
	truck = Pickup.new()
	truck.sync_to_physics = false

	truck.position = Vector2(811, 524)
	add_child(truck)
	camera = Camera2D.new()
	camera.position = Vector2(640, 360)
	add_child(camera)
	scene_art = Node2D.new()
	scene_art.z_index = 2
	add_child(scene_art)
	scene_art.draw.connect(draw_world)
	var overlay := CanvasLayer.new()
	add_child(overlay)
	hud_art = Node2D.new()
	overlay.add_child(hud_art)
	hud_art.draw.connect(draw_hud)
	ui = Control.new()
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(ui)
	rebuild_ui()

func local(id: String, en: String) -> String:
	return en if english else id

func save_settings() -> void:
	settings.set_value("game", "english", english)
	for index in range(records.size()):
		settings.set_value("records", str(index), records[index])
	var error := settings.save("user://kostastrophe.cfg")
	if error != OK:
		push_warning("Could not save Kostastrophe preferences: %s" % error_string(error))

func toggle_language() -> void:
	english = not english
	save_settings()
	rebuild_ui()

func rebuild_ui() -> void:
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	score_label = null
	status_label = null
	next_label = null
	held_label = null

	if state == State.MENU:
		label("KOSTASTROPHE", Vector2(64, 90), 70, PAPER, true)
		label(local("Pindahan anak kos, satu barang setiap giliran.", "Move out, one piece of cargo at a time."),
			Vector2(68, 184), 24, PAPER)
		var summaries := [
			local("Susun barang sebanyak mungkin.", "Stack as many items as you can."),
			local("Amankan 12 barang dalam 60 detik.", "Secure 12 items in 60 seconds."),
			local("Bertahan saat bak pickup terguncang.", "Keep the stack standing through sudden jolts."),
		]
		for index in range(MODES.size()):
			var y := float(247 + index * 103)
			var item := button(MODES[index], Rect2(67, y, 466, 51), run.bind(index))
			item.alignment = HORIZONTAL_ALIGNMENT_LEFT
			label(summaries[index], Vector2(70, y + 57), 18, PAPER)
		label(local("A / D  Geser     Q / E  Putar     Spasi  Jatuhkan", "A / D  Move     Q / E  Rotate     Space  Drop"),
			Vector2(68, 594), 18, MINT, true)
		button(local("Switch to English", "Ganti ke Indonesia"), Rect2(1003, 34, 233, 47), toggle_language)
		return
	label(MODES[mode], Vector2(984, 48), 30, PAPER, true)
	label(local("BARANG AMAN", "CARGO SECURED"), Vector2(984, 138), 15, MINT, true)
	score_label = label("", Vector2(981, 154), 54, PAPER, true)
	status_label = label("", Vector2(984, 229), 18, GOLD, true)
	held_label = label("", Vector2(984, 257), 17, PAPER)

	label(local("BERIKUTNYA", "UP NEXT"), Vector2(984, 319), 15, MINT, true)
	next_label = label("", Vector2(984, 428), 19, PAPER)
	label(local("KEMIRINGAN BAK", "PICKUP TILT"),
		Vector2(984, 484), 15, MINT, true)
	label(local("A / D   Geser\nQ / E   Putar\nSpasi  Jatuhkan", "A / D   Move\nQ / E   Rotate\nSpace  Drop"),
		Vector2(984, 551), 16, PAPER)
	if state == State.PLAY:
		button(local("Jeda", "Pause") + "  ·  Esc", Rect2(984, 643, 246, 37), toggle_pause)
	update_hud()
	if state == State.PLAY:
		return
	var paused := state == State.PAUSED
	label(local("Dijeda", "Paused") if paused else local(result_id, result_en),
		Vector2(349, 237), 41, PAPER, true)
	label(local("Tumpukan menunggu.", "Your stack is waiting.") if paused else
		(local("%d barang aman   ·   Rekor %d", "%d secured   ·   Best %d") % [score, records[mode]]),
		Vector2(351, 299), 20, MINT)
	button(local("Lanjut", "Resume") if paused else local("Main lagi", "Play again"),
		Rect2(350, 361, 195, 47), toggle_pause if paused else run.bind(mode))
	button(local("Menu utama", "Main menu"), Rect2(557, 361, 195, 47), show_menu)

func label(value: String, origin: Vector2, font_size: int, color: Color, bold := false) -> Label:
	var control := Label.new()
	control.text = value
	control.position = origin
	control.mouse_filter = Control.MOUSE_FILTER_IGNORE
	control.add_theme_font_size_override("font_size", font_size)
	control.add_theme_color_override("font_color", color)
	if bold:
		control.add_theme_font_override("font", title_font)
	ui.add_child(control)
	return control

func button(value: String, bounds: Rect2, callback: Callable) -> Button:
	var control := Button.new()
	control.text = value
	control.position = bounds.position
	control.size = bounds.size
	control.add_theme_font_override("font", title_font)
	control.add_theme_font_size_override("font_size", 19)
	for style_name in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(10)
		style.content_margin_left = 18
		style.content_margin_right = 18
		style.bg_color = MINT if style_name == "normal" else GOLD
		if style_name == "focus":
			style.draw_center = false
			style.set_border_width_all(2)
			style.border_color = PAPER
		control.add_theme_stylebox_override(style_name, style)
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		control.add_theme_color_override(color_name, INK)
	ui.add_child(control)
	control.pressed.connect(callback)
	return control

func clear_cargo() -> void:
	for body in bodies:
		remove_child(body)
		body.queue_free()
	bodies.clear()
	effects.clear()
	pending = null

func run(selected_mode: int) -> void:
	clear_cargo()
	mode = selected_mode
	state = State.PLAY
	score = 0
	elapsed = 0.0
	next_jolt = 9.0
	tilt_velocity = 0.0
	tilt = 0.0
	shake = 0.0
	jolt_direction = 1.0
	truck.rotation = 0
	truck.position = BED
	camera.position = Vector2(640, 360)
	camera.offset = Vector2.ZERO
	cargo_bag.clear()
	current_item = get_item(0)
	next_item = get_item(1)
	aim = Vector2(BED.x, 264)
	aim_height = aim.y
	aim_angle = 0.0
	rebuild_ui()

func show_menu() -> void:
	clear_cargo()
	state = State.MENU
	truck.position = Vector2(811, 524)
	truck.rotation = 0.0
	camera.position = Vector2(640, 360)
	camera.offset = Vector2.ZERO
	rebuild_ui()

func get_item(index: int) -> int:
	if mode == 1:
		return CHALLENGE[index] if index < CHALLENGE.size() else -1
	if cargo_bag.is_empty():
		for item in range(Cargo.ITEMS.size()):
			cargo_bag.append(item)
		cargo_bag.shuffle()
	return cargo_bag.pop_back()

func toggle_pause() -> void:
	if state == State.PLAY:
		state = State.PAUSED
	elif state == State.PAUSED:
		state = State.PLAY
	else:
		return
	for body in bodies:
		body.set_deferred("freeze", state == State.PAUSED)
	rebuild_ui()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("pause_run"):
		toggle_pause()
		get_viewport().set_input_as_handled()
	if state == State.PLAY and event.is_action_pressed("drop_cargo"):
		if current_item >= 0 and pending == null:
			drop()
		get_viewport().set_input_as_handled()

func play_sound(stream: AudioStream) -> void:
	sound.stop()

	sound.stream = stream
	sound.play()

func drop() -> void:
	play_sound(DROP_SOUND)
	var body := Cargo.new()
	body.item_id = current_item
	body.position = aim
	body.rotation = aim_angle
	body.collision_layer = 1
	body.collision_mask = 3
	body.landed.connect(on_landed)
	add_child(body)
	bodies.append(body)
	pending = body
	current_item = -1
	landed_time = 0.0

func on_landed(body: RigidBody2D) -> void:
	if state == State.PLAY:
		play_sound(IMPACT_SOUND)
		effects.append({"origin": body.position + Vector2(0, 17), "age": 0.0})
		shake = maxf(shake, minf(4.5, body.mass * 1.1))

func finish(success: bool, id: String, en: String) -> void:
	state = State.RESULT
	if success:
		play_sound(WIN_SOUND)
	result_id = id
	result_en = en
	records[mode] = maxi(records[mode], score)
	save_settings()
	for body in bodies:
		body.set_deferred("freeze", true)
	rebuild_ui()

func _physics_process(delta: float) -> void:
	if state != State.PLAY:
		return
	elapsed += delta
	var moment := 0.0
	var top := BED.y - 7.0
	for body in bodies:
		if body.position.y > 669.0 or absf(body.position.x - BED.x) > 447.0:
			finish(false, "Barang terjatuh!", "Cargo fell!")
			return
		if body != pending or body.has_landed:
			moment += body.mass * (body.position.x - BED.x)
			var vertices: PackedVector2Array = Cargo.outline(body.item_id)
			for point in vertices:
				top = minf(top, body.to_global(point).y)
	# Spring and damping keep the tilting platform responsive to load torque.
	tilt_velocity += (clampf(moment * 0.00025, -0.15, 0.15) - tilt) * 15.0 * delta
	tilt_velocity *= exp(-4.4 * delta)
	tilt = clampf(tilt + tilt_velocity * delta, -0.23, 0.23)
	truck.rotation = tilt
	if mode == 2 and elapsed >= next_jolt:
		tilt_velocity += jolt_direction * 0.85
		for body in bodies:
			if body.has_landed:
				body.apply_central_impulse(Vector2(jolt_direction * 35.0, -24.0) * body.mass)
		jolt_direction *= -1.0
		shake = 10.0
		play_sound(JOLT_SOUND)
		next_jolt += maxf(4.5, 8.0 - elapsed * 0.025)
	if mode == 1 and elapsed >= 60.0:
		finish(false, "Waktu habis!", "Time's up!")
		return
	if is_instance_valid(pending) and pending.has_landed:
		landed_time += delta
		var needed := 1.5 if mode == 1 and next_item == -1 else 0.47
		if landed_time >= needed and pending.position.y < BED.y + 5.0:
			score += 1
			score_label.scale = Vector2(1.12, 1.12)
			score_label.create_tween().tween_property(score_label, "scale", Vector2.ONE, 0.23).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

			pending = null
			if mode == 1 and score == CHALLENGE.size():
				finish(true, "Pindahan selesai!", "Move complete!")
				return
			current_item = next_item
			next_item = get_item(score + 1)
			aim_angle = 0.0
			aim_height = minf(264.0, top - 145.0)
			aim.y = aim_height
	if current_item >= 0:
		aim.x = clampf(aim.x + Input.get_axis("aim_left", "aim_right") * 335.0 * delta,
			BED.x - 201.0, BED.x + 201.0)
		aim_angle += Input.get_axis("rotate_left", "rotate_right") * 2.65 * delta
	var desired_y := minf(360.0, aim_height + 125.0)
	camera.position.y = lerpf(camera.position.y, desired_y, 1.0 - exp(-5.0 * delta))
	shake = move_toward(shake, 0.0, delta * 23.0)
	camera.offset = Vector2(sin(elapsed * 137.0), cos(elapsed * 109.0)) * shake
	for index in range(effects.size() - 1, -1, -1):
		effects[index].age += delta
		if effects[index].age > 0.45:
			effects.remove_at(index)
	update_hud()

func _process(_delta: float) -> void:
	scene_art.queue_redraw()
	hud_art.queue_redraw()

func update_hud() -> void:
	if score_label == null:
		return
	score_label.text = "%02d / 12" % score if mode == 1 else "%02d" % score
	if mode == 1:
		status_label.text = local("%02d dtk tersisa", "%02d s left") % maxi(0, ceili(60.0 - elapsed))
	elif mode == 2:
		var until := maxi(0, ceili(next_jolt - elapsed))
		status_label.text = local("Guncangan dalam %d dtk", "Jolt in %d s") % until
	else:
		status_label.text = local("Rekor  %02d", "Best  %02d") % maxi(records[mode], score)
	next_label.text = Cargo.ITEMS[next_item][int(english)] if next_item >= 0 else "—"
	held_label.text = Cargo.ITEMS[current_item][int(english)] if current_item >= 0 else local("Barang sedang jatuh", "Cargo in motion")


func draw_world() -> void:
	if state == State.MENU:
		var demo := [
			[0, Vector2(757, 486), 0.0], [4, Vector2(828, 475), 0.0], [8, Vector2(901, 499), 0.0],
			[5, Vector2(760, 439), -0.04], [9, Vector2(836, 402), 0.11], [6, Vector2(756, 403), 0.06],
			[2, Vector2(774, 342), -0.27], [3, Vector2(828, 279), 0.20],
		]
		for item in demo:
			scene_art.draw_set_transform(item[1], item[2])
			Cargo.paint(scene_art, item[0])
	elif current_item >= 0 and state != State.RESULT:
		var end_y := BED.y - 8.0
		for body in bodies:
			var size: Vector2 = Cargo.ITEMS[body.item_id][2]
			if absf(body.position.x - aim.x) < size.x * 0.57:
				end_y = minf(end_y, body.position.y - size.y * 0.45)
		if aim.y + 42.0 < end_y:
			scene_art.draw_dashed_line(aim + Vector2(0, 42), Vector2(aim.x, end_y), Color("#8d6859"), 2.0, 7.0)
		scene_art.draw_set_transform(aim, aim_angle)
		Cargo.paint(scene_art, current_item)
	scene_art.draw_set_transform(Vector2.ZERO)
	for puff in effects:
		var progress: float = puff.age / 0.45
		for index in range(7):
			var direction := Vector2.from_angle(PI + float(index) * PI / 6.0)
			scene_art.draw_circle(puff.origin + direction * progress * 52.0,
				3.5 * (1.0 - progress), Color(1.0, 0.96, 0.78, 1.0 - progress), true, -1, true)

func draw_hud() -> void:
	if state == State.MENU:
		var polygon := PackedVector2Array([Vector2(0, 0), Vector2(725, 0),
			Vector2(579, 720), Vector2(0, 720)])
		hud_art.draw_colored_polygon(polygon, INK)
		hud_art.draw_line(Vector2(68, 75), Vector2(129, 75), GOLD, 5.0, true)
		return
	hud_art.draw_rect(Rect2(942, 0, 338, 720), INK)
	hud_art.draw_line(Vector2(984, 105), Vector2(1230, 105), Color("#516176"), 1)
	hud_art.draw_line(Vector2(984, 290), Vector2(1230, 290), Color("#516176"), 1)
	hud_art.draw_rect(Rect2(984, 349, 246, 72), Color("#34475b"))
	if next_item >= 0:
		hud_art.draw_set_transform(Vector2(1107, 385), 0.0, Vector2(0.75, 0.75))
		Cargo.paint(hud_art, next_item)
		hud_art.draw_set_transform(Vector2.ZERO)
	hud_art.draw_line(Vector2(987, 521), Vector2(1228, 521), Color("#647588"), 5.0, true)
	hud_art.draw_line(Vector2(1107, 512), Vector2(1107, 530), MINT, 2.0, true)
	hud_art.draw_circle(Vector2(1107 + tilt * 493.0, 521), 7, GOLD, true, -1, true)
	if state == State.PAUSED or state == State.RESULT:
		hud_art.draw_rect(Rect2(0, 0, 1280, 720), Color(0.06, 0.09, 0.15, 0.62))
		hud_art.draw_rect(Rect2(317, 209, 479, 240), INK)
		hud_art.draw_rect(Rect2(317, 209, 479, 5), GOLD)
