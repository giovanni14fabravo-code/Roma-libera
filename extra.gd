extends Node3D

# nome, prezzo, ricarica, portata
const WEAPONS = [["Pistola", 0, 0.4, 25.0], ["Mitra", 100, 0.1, 25.0], ["Fucile", 200, 0.9, 60.0]]

@onready var m = get_parent()
@onready var v = get_parent().get_node("Vita")
var cars: Array = []
var lights: Array[OmniLight3D] = []
var btn_fire: Button
var btn_weapon: Button
var owned := 1
var weapon := 0
var fire_id := -1
var cooldown := 0.0
var police_hp := 5
var msg := ""
var msg_time := 0.0
var ready_done := false

func _ready() -> void:
	_setup.call_deferred()

func _setup() -> void:
	m.money = 300
	m._house(Vector3(-28, 0, 0), Color("6b6f75"))
	m._sign(Vector3(-28, 5, 0), "ARMERIA")
	m._house(Vector3(0, 0, -30), Color("8a5a3b"))
	m._sign(Vector3(0, 5, -30), "BAR")
	m._house(Vector3(-28, 0, -28), Color("2b1d4a"))
	m._sign(Vector3(-28, 5, -28), "DISCOTECA")
	for i in 4:
		var l := OmniLight3D.new()
		l.position = Vector3(-31 + (i % 2) * 6, 3, -31 + (i / 2) * 6)
		l.omni_range = 8
		l.light_energy = 3
		add_child(l)
		lights.append(l)
	cars = [m.car]
	_new_car(Vector3(-7, 0.6, 18), Color("f2c200"), Vector3(2.2, 0.5, 4.4))
	_new_car(Vector3(12, 0.6, 18), Color("111111"), Vector3(2.4, 1.0, 4))
	_new_car(Vector3(-12, 0.6, 18), Color("eeeeee"), Vector3(1.6, 0.9, 2.8))
	_new_car(Vector3(18, 0.6, -18), Color("1f8f3a"), Vector3(2.2, 0.8, 4))
	var layer := CanvasLayer.new()
	add_child(layer)
	var s := get_viewport().get_visible_rect().size
	btn_fire = m._button(layer, "SPARA", s - Vector2(220, 320))
	btn_weapon = m._button(layer, "ARMA", s - Vector2(420, 320))
	ready_done = true

func _new_car(pos: Vector3, color: Color, size: Vector3) -> void:
	var c: CharacterBody3D = m._body(pos, Vector3(size.x, 1.2, size.z))
	m._mesh(c, size, Vector3(0, -0.15, 0), color)
	m._mesh(c, Vector3(size.x - 0.4, 0.6, size.z / 2), Vector3(0, size.y / 2 + 0.1, 0.3), Color("222833"))
	cars.append(c)

func _say(text: String) -> void:
	msg = text
	msg_time = 2.0

func _near(x: float, z: float) -> bool:
	return m.player.position.distance_to(Vector3(x, 1, z + 2)) < 4

func _input(e: InputEvent) -> void:
	if not ready_done or not e is InputEventScreenTouch:
		return
	if not e.pressed:
		if e.index == fire_id:
			fire_id = -1
		return
	if btn_fire.get_global_rect().has_point(e.position):
		fire_id = e.index
	elif btn_weapon.get_global_rect().has_point(e.position):
		weapon = (weapon + 1) % owned
	elif m.btn_use.get_global_rect().has_point(e.position) and not m.in_car:
		_interact()

func _interact() -> void:
	if _near(-28, 0):
		if owned >= WEAPONS.size():
			_say("Hai già tutte le armi")
		elif m.money < WEAPONS[owned][1]:
			_say("Servono %d€" % WEAPONS[owned][1])
		else:
			m.money -= WEAPONS[owned][1]
			weapon = owned
			owned += 1
			_say("Comprato: " + WEAPONS[weapon][0])
	elif _near(0, -30) and m.money >= 5:
		m.money -= 5
		_say("Caffè preso")
	elif _near(-28, -28) and m.money >= 20:
		m.money -= 20
		_say("Serata in discoteca!")

func _shoot() -> void:
	var dir := Vector3.FORWARD.rotated(Vector3.UP, m.yaw)
	var from: Vector3 = m.player.position
	var reach: float = WEAPONS[weapon][3]
	m.player.rotation.y = m.yaw
	var q := PhysicsRayQueryParameters3D.create(from, from + dir * reach, 1, [m.player.get_rid()])
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if hit:
		reach = from.distance_to(hit.position)
	var target: Node3D = null
	for p in v.people:
		var d: Vector3 = p.position - from
		d.y = 0
		var along := d.dot(dir)
		if along > 0 and along < reach and (d - dir * along).length() < 1.5:
			target = p
			reach = along
	if target:
		target.position.z = -72.0 if m.player.position.z > 0 else 72.0
		_wanted()
	elif hit and hit.collider == v.police:
		police_hp -= 1
		if police_hp <= 0:
			police_hp = 5
			v._police_off()
			m.money += 100
			_say("Polizia fermata: +100€")
	var tracer := Node3D.new()
	add_child(tracer)
	tracer.position = from
	tracer.rotation.y = m.yaw
	m._mesh(tracer, Vector3(0.08, 0.08, reach), Vector3(0, 0.2, -reach / 2), Color.YELLOW)
	get_tree().create_timer(0.05).timeout.connect(tracer.queue_free)

func _wanted() -> void:
	if v.stars == 0:
		v.police.position = m.player.position + Vector3(0, 0, 30)
		v.police.show()
	v.stars = mini(v.stars + 1, 5)
	v.timer = 20.0

func _physics_process(dt: float) -> void:
	if not ready_done:
		return
	if not m.in_car:
		for c in cars:
			if m.player.position.distance_to(c.position) < m.player.position.distance_to(m.car.position):
				m.car = c
	cooldown -= dt
	if fire_id != -1 and cooldown <= 0 and not m.in_car:
		cooldown = WEAPONS[weapon][2]
		_shoot()
	var t := Time.get_ticks_msec() / 1000.0
	for i in lights.size():
		lights[i].light_color = Color.from_hsv(fmod(t + i * 0.25, 1.0), 1.0, 1.0)
	msg_time -= dt
	m.info.text += "   " + WEAPONS[weapon][0]
	if msg_time > 0:
		m.info.text += "\n" + msg
