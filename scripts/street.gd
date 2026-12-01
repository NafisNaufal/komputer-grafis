extends Node2D

const INK := Color("#253446")
const SKY := Color("#f6dfb7")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 1280, 720), SKY)
	draw_circle(Vector2(751, 177), 80, Color("#f8e7bf"), true, -1, true)
	for index in range(29):
		var x := float(index * 51 - 17)
		var y := float(341 + (index * 71 % 137))
		draw_rect(Rect2(x, y, 45, 620 - y), Color("#dfbd9d"))
		if index % 3 == 0:
			draw_rect(Rect2(x + 12, y - 17, 24, 17), Color("#dfbd9d"))
	for x in range(0, 1280, 61):
		draw_line(Vector2(x, 612), Vector2(x + 28, 612), Color("#e9b991"), 1)
	house(Vector2(-30, 383), Color("#d4947a"), Color("#b96f64"))
	house(Vector2(138, 411), Color("#edc69a"), Color("#b68170"))
	house(Vector2(726, 371), Color("#dca588"), Color("#ac7164"))
	for x in [22, 316, 666, 897]:
		tree(Vector2(x, 584))
	draw_rect(Rect2(0, 587, 1280, 31), Color("#ba8d78"))
	draw_rect(Rect2(0, 608, 1280, 112), Color("#645761"))
	draw_rect(Rect2(0, 617, 1280, 5), Color("#806c6f"))
	for x in range(-30, 1280, 129):
		draw_rect(Rect2(x, 675, 65, 3), Color("#ab9083"))
	draw_line(Vector2(337, 344), Vector2(337, 586), Color("#9f7970"), 4)
	draw_line(Vector2(337, 349), Vector2(373, 333), Color("#9f7970"), 3, true)
	draw_line(Vector2(369, 333), Vector2(385, 333), Color("#f4ce90"), 5, true)
	draw_arc(Vector2(543, -1068), 1444, 1.41, 1.71, 42, Color("#bc9480"), 1.2, true)

func house(origin: Vector2, wall: Color, roof: Color) -> void:
	var x := origin.x
	var y := origin.y
	draw_rect(Rect2(x + 8, y + 39, 151, 590 - y - 39), wall)
	draw_colored_polygon(PackedVector2Array([Vector2(x, y + 44), Vector2(x + 53, y), Vector2(x + 119, y), Vector2(x + 169, y + 44)]), roof)
	for offset in [5, 13, 21, 29, 37]:
		draw_line(Vector2(x + 49 - offset, y + offset), Vector2(x + 122 + offset, y + offset), roof.lightened(0.12), 1, true)
	draw_rect(Rect2(x + 21, y + 64, 38, 46), Color("#a47a79"))
	draw_rect(Rect2(x + 25, y + 68, 30, 38), Color("#f7d9ab"))
	draw_line(Vector2(x + 40, y + 68), Vector2(x + 40, y + 106), Color("#ba8f83"), 2)
	draw_rect(Rect2(x + 88, y + 62, 42, 590 - y - 62), wall.darkened(0.19))
	draw_rect(Rect2(x + 92, y + 67, 34, 13), Color("#f3d6a7"))
	draw_circle(Vector2(x + 120, y + 94), 2, Color("#f3d6a7"))

func tree(origin: Vector2) -> void:
	draw_line(origin, origin + Vector2(0, -77), Color("#9b786a"), 7, true)
	draw_circle(origin + Vector2(-23, -54), 27, Color("#a7a383"), true, -1, true)
	draw_circle(origin + Vector2(23, -57), 28, Color("#a7a383"), true, -1, true)
	draw_circle(origin + Vector2(0, -80), 30, Color("#b6b18b"), true, -1, true)
	draw_circle(origin + Vector2(-7, -67), 19, Color("#b6b18b"), true, -1, true)
