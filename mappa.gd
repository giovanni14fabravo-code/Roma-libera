extends Control

const SIDE = 460.0
var m: Node

func _ready() -> void:
	custom_minimum_size = Vector2(SIDE, SIDE)
	size_flags_horizontal = Control.SIZE_SHRINK_CENTER

func _pt(x: float, z: float) -> Vector2:
	return (Vector2(x, z) + Vector2(80, 80)) * SIDE / 160.0

func _draw() -> void:
	var k := SIDE / 160.0
	draw_rect(Rect2(0, 0, SIDE, SIDE), Color("55555a"))
	for i in range(-3, 4):
		for j in range(-3, 4):
			if absi(i) > 1 or absi(j) > 1:
				draw_rect(Rect2(_pt(i * 22 - 6, j * 22 - 6), Vector2(12, 12) * k), Color("c96a4b"))
	draw_arc(_pt(0, 0), 12 * k, 0, TAU, 32, Color("c9a878"), 6)
	for p in [["Casa", 0, 30], ["Pizza", 28, 0], ["Armi", -28, 0], ["Bar", 0, -30], ["Disco", -28, -28]]:
		draw_rect(Rect2(_pt(p[1] - 4, p[2] - 4), Vector2(8, 8) * k), Color("3f8f5a"))
		_text(_pt(p[1] - 5, p[2] + 1), p[0])
	for c in m.get_node("Extra").cars:
		draw_circle(_pt(c.position.x, c.position.z), 5, Color.BLACK)
	var mis = m.get_node("Missioni")
	var target: Vector3 = mis.beacon.position
	draw_circle(_pt(target.x, target.z), 10, Color.YELLOW)
	var v = m.get_node("Vita")
	if v.stars > 0:
		draw_circle(_pt(v.police.position.x, v.police.position.z), 8, Color.RED)
	var who: Node3D = m.car if m.in_car else m.player
	draw_circle(_pt(who.position.x, who.position.z), 9, Color.DODGER_BLUE)
	_text(_pt(who.position.x, who.position.z - 4), "TU")

func _text(pos: Vector2, text: String) -> void:
	draw_string(ThemeDB.fallback_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color.WHITE)
