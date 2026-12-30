extends Node3D

const SAVE = "user://missioni.cfg"
# titolo, punti, serve l'auto, secondi (dal primo punto), premio
const MISSIONS = [
	["Consegna la pizza", [Vector2(28, 2), Vector2(0, 30)], false, 30, 60],
	["Caffè al Colosseo", [Vector2(0, -28), Vector2(0, 0)], false, 40, 80],
	["Tassista", [Vector2(33, 18), Vector2(-33, -33)], true, 30, 120],
	["Gara di Roma", [Vector2(33, 33), Vector2(33, -33), Vector2(-33, -33), Vector2(-33, 33), Vector2(33, 33)], true, 40, 250],
	["Corriere VIP", [Vector2(-28, 2), Vector2(55, 55), Vector2(-28, -26)], true, 45, 300],
]

@onready var m = get_parent()
var beacon: Node3D
var index := 0
var step := 0
var time_left := 0.0
var msg := ""
var msg_time := 0.0

func _ready() -> void:
	var f := ConfigFile.new()
	if f.load(SAVE) == OK:
		index = f.get_value("m", "index", 0)
	beacon = Node3D.new()
	add_child(beacon)
	get_parent()._mesh(beacon, Vector3(0.6, 30, 0.6), Vector3(0, 18, 0), Color.YELLOW)

func _say(text: String) -> void:
	msg = text
	msg_time = 3.0

func _physics_process(dt: float) -> void:
	var mis: Array = MISSIONS[index]
	var points: Array = mis[1]
	var point: Vector2 = points[step]
	beacon.position = Vector3(point.x, 0, point.y)
	var who: Node3D = m.car if m.in_car else m.player
	var dist := Vector2(who.position.x, who.position.z).distance_to(point)
	if step > 0:
		time_left -= dt
		if time_left <= 0:
			step = 0
			_say("Missione fallita")
	var right_vehicle: bool = m.in_car or not mis[2]
	if dist < (4.0 if m.in_car else 2.5) and right_vehicle:
		if step == 0:
			time_left = mis[3]
		step += 1
		if step >= points.size():
			m.money += mis[4]
			_say("Completata! +%d€" % mis[4])
			index = (index + 1) % MISSIONS.size()
			step = 0
			var f := ConfigFile.new()
			f.set_value("m", "index", index)
			f.save(SAVE)
	msg_time -= dt
	var hud := "\n%s (%dm)" % [MISSIONS[index][0], int(dist)]
	if MISSIONS[index][2] and not m.in_car:
		hud += " - serve l'auto"
	if step > 0:
		hud += "  %ds" % int(time_left)
	m.info.text += hud
	if msg_time > 0:
		m.info.text += "\n" + msg
