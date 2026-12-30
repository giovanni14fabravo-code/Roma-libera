extends Node3D

var player: CharacterBody3D
var car: CharacterBody3D
var cam_pivot: Node3D
var info: Label
var btn_jump: Button
var btn_use: Button
var joy_id := -1
var joy_start := Vector2.ZERO
var joy := Vector2.ZERO
var look_id := -1
var yaw := 0.0
var in_car := false
var speed := 0.0
var jump := false
var money := 100
var pizzas := 0

func _ready() -> void:
	_environment()
	_world()
	player = _body(Vector3(0, 1, 18), Vector3(0.8, 1.8, 0.8))
	_mesh(player, Vector3(0.8, 1.2, 0.5), Vector3(0, -0.3, 0), Color("1f4fbf"))
	_mesh(player, Vector3(0.5, 0.5, 0.5), Vector3(0, 0.65, 0), Color("e0a880"))
	car = _body(Vector3(7, 1, 18), Vector3(2.2, 1.2, 4))
	_mesh(car, Vector3(2.2, 0.7, 4), Vector3(0, -0.15, 0), Color("c0201a"))
	_mesh(car, Vector3(1.8, 0.6, 2), Vector3(0, 0.5, 0.3), Color("222833"))
	cam_pivot = Node3D.new()
	add_child(cam_pivot)
	var cam := Camera3D.new()
	cam.position = Vector3(0, 6, 10)
	cam.rotation_degrees.x = -25
	cam_pivot.add_child(cam)
	_ui()

func _environment() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("8fc7f0")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color.WHITE
	env.ambient_light_energy = 0.4
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

func _mesh(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var m := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	b.material = mat
	m.mesh = b
	m.position = pos
	parent.add_child(m)

func _shape(parent: Node3D, size: Vector3) -> void:
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	parent.add_child(c)

func _box(pos: Vector3, size: Vector3, color: Color, rot := 0.0) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation.y = rot
	add_child(body)
	_shape(body, size)
	_mesh(body, size, Vector3.ZERO, color)

func _body(pos: Vector3, size: Vector3) -> CharacterBody3D:
	var b := CharacterBody3D.new()
	b.position = pos
	add_child(b)
	_shape(b, size)
	return b

func _world() -> void:
	_box(Vector3(0, -0.5, 0), Vector3(200, 1, 200), Color("55555a"))
	# Colosseo
	for i in 28:
		if i % 14 == 0:
			continue
		var a := TAU * i / 28.0
		var h := 9.0 if i < 18 else 5.0
		_box(Vector3(sin(a) * 12, h / 2, cos(a) * 12), Vector3(2.4, h, 2), Color("c9a878"), a)
	# Palazzi
	var colors := [Color("d98c4a"), Color("c96a4b"), Color("e3c17a"), Color("b5563c")]
	for i in range(-3, 4):
		for j in range(-3, 4):
			if absi(i) <= 1 and absi(j) <= 1:
				continue
			var h := float(6 + absi(i * 3 + j * 5) % 8)
			var p := Vector3(i * 22, h / 2, j * 22)
			_box(p, Vector3(12, h, 12), colors[absi(i + j * 2) % 4])
			_box(p + Vector3(0, h / 2 + 0.3, 0), Vector3(13, 0.6, 13), Color("8a3b2a"))
	_house(Vector3(0, 0, 30), Color("e8d3a0"))
	_house(Vector3(28, 0, 0), Color("3f8f5a"))
	_sign(Vector3(0, 5, 30), "CASA")
	_sign(Vector3(28, 5, 0), "PIZZERIA")

func _house(p: Vector3, c: Color) -> void:
	_box(p + Vector3(0, 2, 4), Vector3(8, 4, 0.4), c)
	_box(p + Vector3(-4, 2, 0), Vector3(0.4, 4, 8), c)
	_box(p + Vector3(4, 2, 0), Vector3(0.4, 4, 8), c)
	_box(p + Vector3(-2.75, 2, -4), Vector3(2.5, 4, 0.4), c)
	_box(p + Vector3(2.75, 2, -4), Vector3(2.5, 4, 0.4), c)
	_box(p + Vector3(0, 0.5, 2.5), Vector3(3, 1, 1), Color("6b4226"))

func _sign(p: Vector3, text: String) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = 200
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = p
	add_child(l)

func _ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var s := get_viewport().get_visible_rect().size
	info = Label.new()
	info.position = Vector2(60, 30)
	info.add_theme_font_size_override("font_size", 28)
	layer.add_child(info)
	btn_jump = _button(layer, "SALTA", s - Vector2(220, 180))
	btn_use = _button(layer, "USA", s - Vector2(420, 180))

func _button(layer: CanvasLayer, text: String, pos: Vector2) -> Button:
	var b := Button.new()
	b.text = text
	b.position = pos
	b.size = Vector2(160, 120)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_font_size_override("font_size", 30)
	layer.add_child(b)
	return b

func _input(e: InputEvent) -> void:
	if e is InputEventScreenTouch:
		if e.pressed:
			if btn_jump.get_global_rect().has_point(e.position):
				jump = true
			elif btn_use.get_global_rect().has_point(e.position):
				_use()
			elif e.position.x < get_viewport().get_visible_rect().size.x / 2:
				joy_id = e.index
				joy_start = e.position
			else:
				look_id = e.index
		elif e.index == joy_id:
			joy_id = -1
			joy = Vector2.ZERO
		elif e.index == look_id:
			look_id = -1
	elif e is InputEventScreenDrag:
		if e.index == joy_id:
			joy = ((e.position - joy_start) / 100.0).limit_length(1.0)
		elif e.index == look_id:
			yaw -= e.relative.x * 0.006

func _use() -> void:
	if in_car:
		in_car = false
		speed = 0.0
		player.position = car.position + car.transform.basis.x * 3
		player.show()
		player.process_mode = Node.PROCESS_MODE_INHERIT
	elif player.position.distance_to(car.position) < 5:
		in_car = true
		player.hide()
		player.process_mode = Node.PROCESS_MODE_DISABLED
	elif player.position.distance_to(Vector3(28, 1, 2)) < 4 and money >= 10:
		money -= 10
		pizzas += 1

func _physics_process(dt: float) -> void:
	if in_car:
		speed = move_toward(speed, -joy.y * 22.0, 15.0 * dt)
		car.rotate_y(-joy.x * 2.0 * dt * clampf(speed / 10.0, -1.0, 1.0))
		var f := -car.transform.basis.z * speed
		car.velocity = Vector3(f.x, car.velocity.y - 20 * dt, f.z)
		car.move_and_slide()
		yaw = lerp_angle(yaw, car.rotation.y, 3.0 * dt)
	else:
		var d := Vector3(joy.x, 0, joy.y).rotated(Vector3.UP, yaw) * 8.0
		var vy := player.velocity.y - 20 * dt
		if jump and player.is_on_floor():
			vy = 8.0
		player.velocity = Vector3(d.x, vy, d.z)
		player.move_and_slide()
		if d.length() > 0.5:
			player.rotation.y = atan2(-d.x, -d.z)
	jump = false
	var target := car if in_car else player
	cam_pivot.position = target.position
	cam_pivot.rotation.y = yaw
	info.text = "Soldi: %d€   Pizze: %d" % [money, pizzas]
