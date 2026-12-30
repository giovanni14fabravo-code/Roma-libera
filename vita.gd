extends Node3D

@onready var m = get_parent()
var people: Array[Node3D] = []
var traffic: Array[AnimatableBody3D] = []
var police: CharacterBody3D
var stars := 0
var timer := 0.0

func _ready() -> void:
	var streets := [-55.0, -33.0, 33.0, 55.0]
	for i in 24:
		var p := Node3D.new()
		p.position = Vector3(streets[i % 4] + 4, 0, randf_range(-70, 70))
		p.set_meta("dir", 1.0 if i % 2 == 0 else -1.0)
		add_child(p)
		_mesh(p, Vector3(0.7, 1.2, 0.4), Vector3(0, 0.6, 0), Color.from_hsv(randf(), 0.7, 0.8))
		_mesh(p, Vector3(0.45, 0.45, 0.45), Vector3(0, 1.45, 0), Color("e0a880"))
		people.append(p)
	for i in 8:
		var c := AnimatableBody3D.new()
		c.sync_to_physics = false
		c.position = Vector3(streets[i % 4] - 2, 0.7, -70 + i * 18)
		add_child(c)
		_shape(c, Vector3(2.2, 1.2, 4))
		_mesh(c, Vector3(2.2, 0.8, 4), Vector3.ZERO, Color.from_hsv(randf(), 0.8, 0.7))
		_mesh(c, Vector3(1.8, 0.6, 2), Vector3(0, 0.7, 0), Color("222833"))
		traffic.append(c)
	police = CharacterBody3D.new()
	add_child(police)
	_shape(police, Vector3(2, 1.2, 2))
	_mesh(police, Vector3(2, 0.8, 3.6), Vector3.ZERO, Color("12358a"))
	_mesh(police, Vector3(1, 0.3, 0.6), Vector3(0, 0.6, 0), Color.RED)
	_police_off()

func _mesh(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	b.material = mat
	mi.mesh = b
	mi.position = pos
	parent.add_child(mi)

func _shape(parent: Node3D, size: Vector3) -> void:
	var c := CollisionShape3D.new()
	var s := BoxShape3D.new()
	s.size = size
	c.shape = s
	parent.add_child(c)

func _police_off() -> void:
	stars = 0
	police.hide()
	police.position = Vector3(0, -50, 0)

func _physics_process(dt: float) -> void:
	for p in people:
		p.position.z += p.get_meta("dir") * 2.0 * dt
		if absf(p.position.z) > 72:
			p.set_meta("dir", -signf(p.position.z))
		if m.in_car and absf(m.speed) > 5 and p.position.distance_to(m.car.position) < 2.5:
			p.position.z = -72.0 if m.car.position.z > 0 else 72.0
			if stars == 0:
				police.position = m.car.position + Vector3(0, 0, 30)
				police.show()
			stars = mini(stars + 1, 5)
			timer = 20.0
	for c in traffic:
		c.position.z += 10.0 * dt
		if c.position.z > 75:
			c.position.z = -75
	if stars > 0:
		timer -= dt
		var target: Node3D = m.car if m.in_car else m.player
		var d: Vector3 = target.position - police.position
		d.y = 0
		police.velocity = d.normalized() * (10.0 + stars * 2.0)
		police.velocity.y = -5
		police.move_and_slide()
		if d.length() > 1:
			police.rotation.y = atan2(-d.x, -d.z)
		if d.length() < 3.5:
			m.money = maxi(m.money - 20, 0)
			m.speed = 0.0
			_police_off()
		elif timer <= 0:
			_police_off()
      m.info.text += "   " + "★".repeat(stars)
