extends AnimatableBody2D

const INK := Color("#253446")
const DECK_WIDTH := 320.0

func _ready() -> void:
	var collision := CollisionShape2D.new()
	var deck := RectangleShape2D.new()
	deck.size = Vector2(DECK_WIDTH, 14)
	collision.shape = deck
	add_child(collision)
	collision_layer = 2
	collision_mask = 0
	var material := PhysicsMaterial.new()
	material.friction = 0.95
	physics_material_override = material

func _draw() -> void:
	for x in [-111, 204]:
		draw_circle(Vector2(x, 52), 30, INK, true, -1, true)
		draw_circle(Vector2(x, 52), 18, Color("#727987"), true, -1, true)
		draw_circle(Vector2(x, 52), 10, Color("#d5c5ac"), true, -1, true)
	var body := PackedVector2Array([Vector2(-168, 0), Vector2(157, 0), Vector2(176, -57), Vector2(224, -57), Vector2(253, -16), Vector2(279, -6), Vector2(279, 37), Vector2(-168, 37)])
	draw_colored_polygon(body, Color("#377c78"))
	body.append(body[0])
	draw_polyline(body, INK, 4, true)
	draw_colored_polygon(PackedVector2Array([Vector2(180,-46), Vector2(220,-46), Vector2(239,-16), Vector2(170,-16)]), Color("#f2d6ac"))
	draw_line(Vector2(198, -46), Vector2(198, -16), INK, 3)
	draw_line(Vector2(171, 4), Vector2(171, 33), Color("#215956"), 2)
	draw_line(Vector2(178, 2), Vector2(191, 2), Color("#b1c7ad"), 3)
	draw_rect(Rect2(-169, -7, 330, 12), INK)
	draw_line(Vector2(-159, -6), Vector2(158, -6), Color("#adba98"), 3)
	draw_rect(Rect2(-163, 11, 317, 9), Color("#55948a"))
	draw_rect(Rect2(259, 1, 18, 11), Color("#ffd388"))
	draw_rect(Rect2(-168, 7, 8, 13), Color("#f1946d"))
	draw_rect(Rect2(258, 29, 25, 8), INK)
