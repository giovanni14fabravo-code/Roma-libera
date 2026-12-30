extends Node

const SAVE = "user://salvataggio.cfg"
const PREFS = "user://skin.cfg"
const Mappa = preload("res://mappa.gd")
# nome, maglia, pelle, cappello (null = nessuno)
const SKINS = [
	["Classico", Color("1f4fbf"), Color("e0a880"), null],
	["Romanista", Color("8e1f2f"), Color("e0a880"), Color("f0a818")],
	["Laziale", Color("87ceeb"), Color("e0a880"), Color.WHITE],
	["Gladiatore", Color("8a6d3b"), Color("b07850"), Color("c0201a")],
	["Boss", Color("151515"), Color("d09870"), Color("151515")],
	["Turista", Color("ff6fae"), Color("f0c0a0"), Color("f5e6b0")],
]

@onready var m = get_parent()
@onready var ex = get_parent().get_node("Extra")
@onready var v = get_parent().get_node("Vita")
var root: Control
var box: VBoxContainer
var pause_btn: Button
var hat: Node3D
var skin := 0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().paused = true
	_setup.call_deferred()

func _setup() -> void:
	m._mesh(m.player, Vector3(0.6, 0.2, 0.6), Vector3(0, 1.0, 0), Color.WHITE)
	hat = m.player.get_child(m.player.get_child_count() - 1)
	var f := ConfigFile.new()
	if f.load(PREFS) == OK:
		skin = f.get_value("p", "skin", 0)
	_apply_skin()
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	pause_btn = Button.new()
	pause_btn.text = "II"
	pause_btn.size = Vector2(100, 80)
	pause_btn.position = Vector2(get_viewport().get_visible_rect().size.x - 140, 30)
	pause_btn.add_theme_font_size_override("font_size", 36)
	pause_btn.pressed.connect(_pause)
	layer.add_child(pause_btn)
	root = ColorRect.new()
	root.color = Color(0.05, 0.05, 0.1, 0.92)
	layer.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	center.add_child(box)
	_main_menu()

func _clear(title: String) -> void:
	for c in box.get_children():
		box.remove_child(c)
		c.queue_free()
	var l := Label.new()
	l.text = title
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 64)
	box.add_child(l)
	root.show()
	pause_btn.hide()

func _add(text: String, action: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(420, 80)
	b.add_theme_font_size_override("font_size", 32)
	b.pressed.connect(action)
	box.add_child(b)

func _main_menu() -> void:
	_clear("ROMA LIBERA")
	_add("GIOCA", _play)
	if FileAccess.file_exists(SAVE):
		_add("CARICA", _load)
	_add("SKIN", _skins)

func _skins() -> void:
	_clear(SKINS[skin][0])
	var preview := Control.new()
	preview.custom_minimum_size = Vector2(420, 250)
	box.add_child(preview)
	if SKINS[skin][3] != null:
		_rect(preview, Rect2(165, 0, 90, 30), SKINS[skin][3])
	_rect(preview, Rect2(175, 30, 70, 70), SKINS[skin][2])
	_rect(preview, Rect2(150, 105, 120, 140), SKINS[skin][1])
	_add("AVANTI >", _next_skin)
	_add("OK", _main_menu)

func _rect(parent: Control, r: Rect2, color: Color) -> void:
	var c := ColorRect.new()
	c.position = r.position
	c.size = r.size
	c.color = color
	parent.add_child(c)

func _next_skin() -> void:
	skin = (skin + 1) % SKINS.size()
	_apply_skin()
	var f := ConfigFile.new()
	f.set_value("p", "skin", skin)
	f.save(PREFS)
	_skins()

func _apply_skin() -> void:
	m.player.get_child(1).mesh.material.albedo_color = SKINS[skin][1]
	m.player.get_child(2).mesh.material.albedo_color = SKINS[skin][2]
	hat.visible = SKINS[skin][3] != null
	if hat.visible:
		hat.mesh.material.albedo_color = SKINS[skin][3]

func _play() -> void:
	root.hide()
	pause_btn.show()
	get_tree().paused = false

func _pause() -> void:
	get_tree().paused = true
	m.joy = Vector2.ZERO
	m.joy_id = -1
	m.look_id = -1
	ex.fire_id = -1
	_pause_menu("PAUSA")

func _pause_menu(title: String) -> void:
	_clear(title)
	_add("RIPRENDI", _play)
	_add("MAPPA", _map)
	_add("SALVA", _save)
	if FileAccess.file_exists(SAVE):
		_add("CARICA", _load)
	_add("MENU PRINCIPALE", _main_menu)

func _map() -> void:
	_clear("MAPPA")
	var map := Mappa.new()
	map.m = m
	box.add_child(map)
	_add("INDIETRO", _pause_menu.bind("PAUSA"))

func _save() -> void:
	var f := ConfigFile.new()
	var pos: Vector3 = m.player.position
	if m.in_car:
		pos = m.car.position + m.car.transform.basis.x * 3
	f.set_value("s", "pos", pos)
	f.set_value("s", "yaw", m.yaw)
	f.set_value("s", "money", m.money)
	f.set_value("s", "pizzas", m.pizzas)
	f.set_value("s", "owned", ex.owned)
	f.set_value("s", "weapon", ex.weapon)
	var cars := []
	for c in ex.cars:
		cars.append(c.transform)
	f.set_value("s", "cars", cars)
	var ok := f.save(SAVE) == OK
	_pause_menu("SALVATO" if ok else "ERRORE")

func _load() -> void:
	var f := ConfigFile.new()
	if f.load(SAVE) != OK:
		return
	if m.in_car:
		m._use()
	v._police_off()
	m.player.position = f.get_value("s", "pos")
	m.player.velocity = Vector3.ZERO
	m.yaw = f.get_value("s", "yaw")
	m.money = f.get_value("s", "money")
	m.pizzas = f.get_value("s", "pizzas")
	ex.owned = f.get_value("s", "owned")
	ex.weapon = f.get_value("s", "weapon")
	var cars: Array = f.get_value("s", "cars")
	for i in mini(cars.size(), ex.cars.size()):
		ex.cars[i].transform = cars[i]
		ex.cars[i].velocity = Vector3.ZERO
	_play()
