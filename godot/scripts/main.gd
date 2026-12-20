extends Node3D

var ui: Control
var bear_root: Node3D
var activity_box: VBoxContainer
var status_label: Label
var rng := RandomNumberGenerator.new()
var score := 0
var count_target := 1
var count_answered := false
var count_level := 1
var animal_round := 1
var memory_level := 1
var animal_answer := ""
var memory_cards: Array[Button] = []
var memory_open: Array[int] = []
var memory_locked := false
var paint_strokes: Array[Dictionary] = []
var activity_objects: Array[Node] = []
var paint_color := Color("#ef476f")
var bear_idle_time := 0.0
var paint_area: Control

const INK := Color("#264653")
const CREAM := Color("#fff5d6")
const BLUE := Color("#277da1")

func _process(delta: float) -> void:
	bear_idle_time += delta
	if is_instance_valid(bear_root):
		bear_root.rotation.z = sin(bear_idle_time * 1.4) * 0.025
		bear_root.position.y = -0.5 + sin(bear_idle_time * 2.0) * 0.025

func _ready() -> void:
	rng.randomize()
	_make_world()
	_make_bear()
	_make_ui()
	_show_home()

func _make_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#d8f3ff")
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_energy = 1.25
	add_child(sun)

	var floor_body := StaticBody3D.new()
	floor_body.position.y = -0.55
	var floor_mesh := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(30, 30)
	floor_mesh.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#b7e4a8")
	mat.roughness = 1.0
	floor_mesh.material_override = mat
	floor_body.add_child(floor_mesh)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(30, 0.1, 30)
	collision.shape = shape
	floor_body.add_child(collision)
	add_child(floor_body)

	var camera := Camera3D.new()
	camera.position = Vector3(0, 3.2, 8.5)
	camera.rotation_degrees = Vector3(-14, 0, 0)
	camera.current = true
	add_child(camera)

	for i in range(7):
		var tree := _make_tree()
		tree.position = Vector3(-6.0 + i * 2.0, -0.5, -3.0 - (i % 2))
		add_child(tree)

func _make_tree() -> Node3D:
	var root := Node3D.new()
	var trunk := _mesh_box(Vector3(0.22, 1.0, 0.22), Color("#9c6644"))
	trunk.position.y = 0.5
	root.add_child(trunk)
	var crown := _mesh_sphere(0.72, Color("#55a630"))
	crown.position.y = 1.45
	root.add_child(crown)
	return root

func _make_bear() -> void:
	bear_root = Node3D.new()
	bear_root.position = Vector3(-2.2, -0.5, 0)
	add_child(bear_root)
	_add_sphere(bear_root, Vector3(0, 1.05, 0), Vector3(0.62, 0.78, 0.42), Color("#8d5524"))
	_add_sphere(bear_root, Vector3(0, 2.05, 0), Vector3(0.65, 0.62, 0.55), Color("#a66a35"))
	_add_sphere(bear_root, Vector3(-0.48, 2.52, 0), Vector3(0.22, 0.24, 0.18), Color("#8d5524"))
	_add_sphere(bear_root, Vector3(0.48, 2.52, 0), Vector3(0.22, 0.24, 0.18), Color("#8d5524"))
	_add_sphere(bear_root, Vector3(-0.48, 2.52, 0.16), Vector3(0.12, 0.14, 0.06), Color("#e7ad78"))
	_add_sphere(bear_root, Vector3(0.48, 2.52, 0.16), Vector3(0.12, 0.14, 0.06), Color("#e7ad78"))
	_add_sphere(bear_root, Vector3(0, 1.12, 0.37), Vector3(0.55, 0.63, 0.16), Color("#277da1"))
	_add_sphere(bear_root, Vector3(0, 1.92, 0.49), Vector3(0.29, 0.22, 0.12), Color("#f1d3b3"))
	_add_sphere(bear_root, Vector3(-0.23, 2.12, 0.49), Vector3(0.055, 0.075, 0.045), Color("#211b18"))
	_add_sphere(bear_root, Vector3(0.23, 2.12, 0.49), Vector3(0.055, 0.075, 0.045), Color("#211b18"))
	_add_sphere(bear_root, Vector3(-0.21, 2.15, 0.535), Vector3(0.018, 0.025, 0.012), Color.WHITE)
	_add_sphere(bear_root, Vector3(0.25, 2.15, 0.535), Vector3(0.018, 0.025, 0.012), Color.WHITE)
	_add_sphere(bear_root, Vector3(0, 1.93, 0.61), Vector3(0.09, 0.07, 0.06), Color("#30201a"))
	_add_sphere(bear_root, Vector3(-0.10, 1.82, 0.595), Vector3(0.025, 0.035, 0.018), Color("#70401f"))
	_add_sphere(bear_root, Vector3(0, 1.79, 0.61), Vector3(0.025, 0.035, 0.018), Color("#70401f"))
	_add_sphere(bear_root, Vector3(0.10, 1.82, 0.595), Vector3(0.025, 0.035, 0.018), Color("#70401f"))
	_add_sphere(bear_root, Vector3(-0.72, 1.12, 0), Vector3(0.22, 0.58, 0.22), Color("#8d5524"))
	_add_sphere(bear_root, Vector3(0.72, 1.12, 0), Vector3(0.22, 0.58, 0.22), Color("#8d5524"))
	_add_sphere(bear_root, Vector3(-0.32, 0.25, 0), Vector3(0.28, 0.28, 0.3), Color("#70401f"))
	_add_sphere(bear_root, Vector3(0.32, 0.25, 0), Vector3(0.28, 0.28, 0.3), Color("#70401f"))

func _add_sphere(parent: Node3D, pos: Vector3, scale_value: Vector3, color: Color) -> void:
	var mesh_instance := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.5
	sphere.height = 1.0
	mesh_instance.mesh = sphere
	mesh_instance.position = pos
	mesh_instance.scale = scale_value * 2.0
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

func _mesh_sphere(radius: float, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2
	node.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	node.material_override = material
	return node

func _mesh_box(size_value: Vector3, color: Color) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size_value
	node.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	node.material_override = material
	return node

func _make_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(ui)

	var panel := PanelContainer.new()
	panel.position = Vector2(565, 28)
	panel.size = Vector2(365, 484)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1, 1, 1, 0.88)
	style.corner_radius_top_left = 28
	style.corner_radius_top_right = 28
	style.corner_radius_bottom_left = 28
	style.corner_radius_bottom_right = 28
	panel.add_theme_stylebox_override("panel", style)
	ui.add_child(panel)

	activity_box = VBoxContainer.new()
	activity_box.add_theme_constant_override("separation", 12)
	panel.add_child(activity_box)

func _clear_panel() -> void:
	if is_instance_valid(paint_area):
		paint_area.queue_free()
		paint_area = null
	for child in activity_box.get_children():
		child.queue_free()
	for node in activity_objects:
		if is_instance_valid(node):
			node.queue_free()
	activity_objects.clear()

func _label(text_value: String, size_value: int = 26) -> Label:
	var label := Label.new()
	label.text = text_value
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size_value)
	label.add_theme_color_override("font_color", INK)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _button(text_value: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = text_value
	button.custom_minimum_size = Vector2(0, 58)
	button.add_theme_font_size_override("font_size", 23)
	button.add_theme_color_override("font_color", Color.WHITE)
	var style := StyleBoxFlat.new()
	style.bg_color = BLUE
	style.corner_radius_top_left = 18
	style.corner_radius_top_right = 18
	style.corner_radius_bottom_left = 18
	style.corner_radius_bottom_right = 18
	button.add_theme_stylebox_override("normal", style)
	button.pressed.connect(action)
	return button

func _show_home() -> void:
	_clear_panel()
	activity_box.add_child(_label("دنیای خرس کوچولو", 30))
	activity_box.add_child(_label("سلام دوست من! بیا بازی کنیم", 21))
	activity_box.add_child(_label("ستاره‌ها: %d" % score, 19))
	activity_box.add_child(_button("بازی شمارش", _show_count))
	activity_box.add_child(_button("شناخت حیوانات", _show_animals))
	activity_box.add_child(_button("بازی حافظه", _show_memory))
	activity_box.add_child(_button("نقاشی آزاد", _show_paint))
	activity_box.add_child(_label("برای کودکان ۴ تا ۷ سال", 17))

func _show_count() -> void:
	_clear_panel()
	count_target = rng.randi_range(1, mini(5, count_level + 1))
	count_answered = false
	activity_box.add_child(_label("بشمار چند تا سیب داریم؟", 25))
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	for i in range(count_target):
		var apple := _make_apple(Vector3(-0.15 + (i % 3) * 0.62, 0.85 + floori(i / 3.0) * 0.58, -0.5))
		add_child(apple)
		activity_objects.append(apple)
	activity_box.add_child(_label("سیب‌ها رو با انگشت بشمار و جواب رو بزن.", 18))
	var number_row := HBoxContainer.new()
	number_row.alignment = BoxContainer.ALIGNMENT_CENTER
	activity_box.add_child(number_row)
	for n in range(1, 6):
		var number_button := _button(str(n), func(): _check_count(n))
		number_button.custom_minimum_size = Vector2(56, 58)
		number_row.add_child(number_button)
	activity_box.add_child(_button("خانه", _show_home))

func _make_apple(at: Vector3) -> Node3D:
	var root := Node3D.new()
	root.position = at
	var fruit := _mesh_sphere(0.24, Color("#e63946"))
	fruit.scale = Vector3(1.0, 1.12, 0.9)
	root.add_child(fruit)
	var stem := MeshInstance3D.new()
	var stem_mesh := CylinderMesh.new()
	stem_mesh.top_radius = 0.025
	stem_mesh.bottom_radius = 0.035
	stem_mesh.height = 0.16
	stem.mesh = stem_mesh
	stem.position.y = 0.25
	var stem_mat := StandardMaterial3D.new()
	stem_mat.albedo_color = Color("#70452b")
	stem.material_override = stem_mat
	root.add_child(stem)
	var leaf := _mesh_sphere(0.09, Color("#4c9f38"))
	leaf.scale = Vector3(1.5, 0.35, 0.7)
	leaf.position = Vector3(0.1, 0.28, 0)
	root.add_child(leaf)
	return root

func _check_count(value: int) -> void:
	if count_answered:
		return
	if value == count_target:
		count_answered = true
		score += 1
		count_level += 1
		_clear_panel()
		activity_box.add_child(_label("آفرین! درست شمردی!", 25))
		activity_box.add_child(_label("مرحله %d کامل شد. حالا کمی سخت‌تر!" % (count_level - 1), 18))
		activity_box.add_child(_button("مرحله بعد", _show_count))
		activity_box.add_child(_button("خانه", _show_home))
	else:
		activity_box.add_child(_label("یک بار دیگه آروم بشمار 😊", 18))

func _show_animals() -> void:
	_clear_panel()
	animal_answer = ["گربه", "سگ", "اردک", "گاو", "شیر"].pick_random()
	var questions := {"گربه":"کدام حیوان میو میو می‌کند؟", "سگ":"کدام حیوان واق واق می‌کند؟", "اردک":"کدام حیوان می‌گوید کواک کواک؟", "گاو":"کدام حیوان شیر می‌دهد؟", "شیر":"کدام حیوان سلطان جنگل است؟"}
	activity_box.add_child(_label("مرحله حیوانات %d" % animal_round, 18))
	activity_box.add_child(_label(questions[animal_answer], 23))
	_show_animal_model(animal_answer)
	var options := ["گربه", "سگ", "اردک", "گاو", "شیر"]
	options.shuffle()
	for option in options:
		activity_box.add_child(_button(option, func(): _check_animal(option)))
	activity_box.add_child(_button("خانه", _show_home))

func _show_animal_model(animal_name: String) -> void:
	var colors := {"گربه": Color("#e6a15c"), "سگ": Color("#a66a35"), "اردک": Color("#f4d35e"), "گاو": Color("#f4f1de"), "شیر": Color("#d99a45")}
	var model := Node3D.new()
	model.position = Vector3(0.55, -0.5, -1.0)
	var body := _mesh_sphere(0.58, colors[animal_name])
	body.scale = Vector3(1.2, 0.85, 0.8)
	body.position.y = 0.72
	model.add_child(body)
	var head := _mesh_sphere(0.38, colors[animal_name])
	head.position = Vector3(0, 1.35, 0.12)
	model.add_child(head)
	for side in [-1.0, 1.0]:
		var ear := _mesh_sphere(0.16, colors[animal_name])
		ear.position = Vector3(side * 0.28, 1.63, 0.1)
		model.add_child(ear)
	var muzzle := _mesh_sphere(0.16, Color("#f2d5b5"))
	muzzle.position = Vector3(0, 1.26, 0.43)
	model.add_child(muzzle)
	for side in [-1.0, 1.0]:
		var eye := _mesh_sphere(0.045, Color("#211b18"))
		eye.position = Vector3(side * 0.13, 1.42, 0.43)
		model.add_child(eye)
	add_child(model)
	activity_objects.append(model)

func _check_animal(value: String) -> void:
	if value == animal_answer:
		score += 1
		animal_round += 1
		_clear_panel()
		activity_box.add_child(_label("آفرین! جواب درست بود!", 24))
		activity_box.add_child(_label("تو %d حیوان رو شناختی!" % (animal_round - 1), 18))
		activity_box.add_child(_button("سؤال بعدی", _show_animals))
	else:
		activity_box.add_child(_label("اشکالی نداره، دوباره امتحان کن.", 18))

func _show_memory() -> void:
	_clear_panel()
	memory_cards.clear()
	memory_open.clear()
	memory_locked = false
	activity_box.add_child(_label("دو تصویر یکسان رو پیدا کن!", 24))
	activity_box.add_child(_label("مرحله %d - %d جفت" % [memory_level, mini(2 + memory_level, 6)], 18))
	var animals := ["خرس", "گربه", "قورباغه", "خرگوش", "اردک", "شیر"]
	var pair_count := mini(2 + memory_level, animals.size())
	var symbols: Array[String] = []
	for i in range(pair_count):
		symbols.append(animals[i])
		symbols.append(animals[i])
	symbols.shuffle()
	var grid := GridContainer.new()
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 6)
	grid.add_theme_constant_override("v_separation", 6)
	activity_box.add_child(grid)
	for i in range(symbols.size()):
		var b := Button.new()
		b.text = "؟"
		b.custom_minimum_size = Vector2(72, 62)
		b.add_theme_font_size_override("font_size", 27)
		b.set_meta("symbol", symbols[i])
		b.set_meta("matched", false)
		b.pressed.connect(func(): _flip_memory(b, i))
		grid.add_child(b)
		memory_cards.append(b)
	activity_box.add_child(_button("خانه", _show_home))

func _flip_memory(card: Button, index: int) -> void:
	if memory_locked or card.get_meta("matched") or memory_open.has(index):
		return
	card.text = str(card.get_meta("symbol"))
	memory_open.append(index)
	if memory_open.size() == 2:
		var a := memory_cards[memory_open[0]]
		var b := memory_cards[memory_open[1]]
		if a.get_meta("symbol") == b.get_meta("symbol"):
			a.set_meta("matched", true)
			b.set_meta("matched", true)
			memory_open.clear()
			if memory_cards.all(func(c): return c.get_meta("matched")):
				score += 2
				activity_box.add_child(_label("همه جفت‌ها رو پیدا کردی!", 20))
				activity_box.add_child(_button("مرحله بعدی حافظه", _next_memory_level))
		else:
			memory_locked = true
			await get_tree().create_timer(0.75).timeout
			if is_instance_valid(a) and is_instance_valid(b):
				a.text = "؟"
				b.text = "؟"
			memory_open.clear()
			memory_locked = false

func _next_memory_level() -> void:
	memory_level = mini(memory_level + 1, 4)
	_show_memory()

func _show_paint() -> void:
	_clear_panel()
	activity_box.add_child(_label("نقاشی آزاد", 25))
	activity_box.add_child(_label("روی صفحه رنگی بکش!", 18))
	var colors := [Color("#ef476f"), Color("#118ab2"), Color("#06d6a0"), Color("#ffd166"), Color("#8338ec")]
	var palette := HBoxContainer.new()
	activity_box.add_child(palette)
	for c in colors:
		var swatch := Button.new()
		swatch.text = "●"
		swatch.add_theme_font_size_override("font_size", 26)
		swatch.add_theme_color_override("font_color", c)
		swatch.pressed.connect(func(): paint_color = c)
		palette.add_child(swatch)
	paint_area = Control.new()
	paint_area.position = Vector2(18, 90)
	paint_area.size = Vector2(520, 390)
	paint_area.mouse_filter = Control.MOUSE_FILTER_STOP
	paint_area.draw.connect(_draw_paint)
	paint_area.gui_input.connect(_paint_input)
	ui.add_child(paint_area)
	activity_box.add_child(_button("پاک‌کن", func(): paint_color = Color.WHITE))
	activity_box.add_child(_button("پاک کردن همه", _clear_paint))
	activity_box.add_child(_button("خانه", _leave_paint))

func _draw_paint() -> void:
	for stroke in paint_strokes:
		var points: Array = stroke["points"]
		var stroke_color: Color = stroke["color"]
		for i in range(1, points.size()):
			paint_area.draw_line(points[i - 1], points[i], stroke_color, 9, true)

func _paint_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		paint_strokes.append({"points": [event.position], "color": paint_color})
		paint_area.queue_redraw()
	elif event is InputEventMouseMotion and (event.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0 and not paint_strokes.is_empty():
		var points: Array = paint_strokes[paint_strokes.size() - 1]["points"]
		points.append(event.position)
		paint_area.queue_redraw()

func _clear_paint() -> void:
	paint_strokes.clear()
	paint_area.queue_redraw()

func _leave_paint() -> void:
	if is_instance_valid(paint_area):
		paint_area.queue_free()
	_show_home()
