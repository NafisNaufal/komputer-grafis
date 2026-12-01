extends RigidBody2D

signal landed(cargo: RigidBody2D)

# Indonesian name, English name, size in pixels, mass, friction, color.
const ITEMS = [
	["Kardus", "Cardboard box", Vector2(64, 51), 1.8, 0.85, Color("#d59256")],
	["Rice cooker", "Rice cooker", Vector2(53, 39), 1.4, 0.65, Color("#ecb99d")],
	["Galon", "Water jug", Vector2(42, 62), 2.8, 0.48, Color("#72a9bd")],
	["Kipas", "Desk fan", Vector2(51, 58), 1.2, 0.58, Color("#87aa91")],
	["Kulkas mini", "Mini fridge", Vector2(61, 83), 4.4, 0.70, Color("#9ab6ad")],
	["Koper", "Suitcase", Vector2(75, 39), 2.2, 0.78, Color("#b989a9")],
	["Bantal", "Pillow", Vector2(73, 28), 0.5, 1.0, Color("#e3ab75")],
	["Keranjang", "Laundry basket", Vector2(66, 45), 1.1, 0.72, Color("#bd8e79")],
	["Tumpukan buku", "Book stack", Vector2(59, 29), 2.3, 0.82, Color("#ce876c")],
	["Pot tanaman", "Potted plant", Vector2(48, 55), 1.6, 0.63, Color("#b77861")],
	["Ember", "Bucket", Vector2(51, 43), 0.9, 0.61, Color("#e6ae63")],
	["Kursi lipat", "Folding stool", Vector2(55, 49), 1.5, 0.57, Color("#8ab4b0")],
]

var item_id: int
var has_landed := false

static func outline(id: int) -> PackedVector2Array:
	var points: Array
	match id:
		1: points = [[-0.42,-0.5],[0.42,-0.5],[0.5,-0.24],[0.5,0.31],[0.4,0.5],[-0.4,0.5],[-0.5,0.31],[-0.5,-0.24]]
		2: points = [[-0.2,-0.5],[0.2,-0.5],[0.5,-0.25],[0.5,0.38],[0.38,0.5],[-0.38,0.5],[-0.5,0.38],[-0.5,-0.25]]
		6: points = [[-0.43,-0.5],[0.43,-0.5],[0.5,-0.3],[0.5,0.3],[0.43,0.5],[-0.43,0.5],[-0.5,0.3],[-0.5,-0.3]]
		7, 10: points = [[-0.5,-0.5],[0.5,-0.5],[0.38,0.5],[-0.38,0.5]]
		9: points = [[-0.43,-0.5],[0.43,-0.5],[0.5,0.06],[0.28,0.5],[-0.28,0.5],[-0.5,0.06]]
		_: points = [[-0.5,-0.5],[0.5,-0.5],[0.5,0.5],[-0.5,0.5]]
	var size: Vector2 = ITEMS[id][2]
	var result := PackedVector2Array()
	for point in points:
		result.append(Vector2(point[0], point[1]) * size)
	return result

static func paint(canvas: CanvasItem, id: int) -> void:
	var item: Array = ITEMS[id]
	var size: Vector2 = item[2]
	var base: Color = item[5]
	var dark := base.darkened(0.36)
	var light := base.lightened(0.30)
	var ink := Color("#302d38")
	var bounds := Rect2(-size * 0.5, size)
	var polygon := outline(id)
	canvas.draw_colored_polygon(polygon, base)
	polygon.append(polygon[0])
	canvas.draw_polyline(polygon, ink, 2.0, true)
	match id:
		0:
			canvas.draw_rect(Rect2(-6, bounds.position.y + 1, 12, size.y - 2), light)
			canvas.draw_line(Vector2(-31, -12), Vector2(31, -12), dark, 2, true)
			canvas.draw_rect(Rect2(13, 10, 12, 7), light)
		1:
			canvas.draw_line(Vector2(-23, -7), Vector2(23, -7), dark, 3, true)
			canvas.draw_circle(Vector2(7, 5), 5, ink)
			canvas.draw_circle(Vector2(7, 5), 2, Color("#ffda7c"))
		2:
			canvas.draw_rect(Rect2(-8, -30, 16, 8), dark)
			for y in [-7, 5, 17]:
				canvas.draw_line(Vector2(-17, y), Vector2(17, y), light, 3, true)
			canvas.draw_line(Vector2(-10, -13), Vector2(-10, 22), light, 3, true)
		3:
			canvas.draw_rect(bounds.grow(-1.5), Color("#f2dbc6"))
			canvas.draw_line(Vector2(0, -4), Vector2(0, 22), dark, 5)
			canvas.draw_line(Vector2(-18, 24), Vector2(18, 24), ink, 5)
			canvas.draw_circle(Vector2(0, -8), 19, dark, true, -1, true)
			canvas.draw_circle(Vector2(0, -8), 16, light, true, -1, true)
			for angle in [0.0, 2.094, 4.189]:
				canvas.draw_circle(Vector2(0, -8) + Vector2(8, 0).rotated(angle), 5, dark, true, -1, true)
			canvas.draw_circle(Vector2(0, -8), 3, ink)
		4:
			canvas.draw_rect(Rect2(-27, -37, 54, 71), light, false, 2)
			canvas.draw_line(Vector2(-29, -13), Vector2(29, -13), dark, 3, true)
			canvas.draw_line(Vector2(17, -30), Vector2(17, -21), ink, 3, true)
			canvas.draw_line(Vector2(17, -5), Vector2(17, 10), ink, 3, true)
		5:
			for x in [-22, 22]:
				canvas.draw_line(Vector2(x, -18), Vector2(x, 18), light, 6, true)
			canvas.draw_line(Vector2(-10, -13), Vector2(10, -13), ink, 4, true)
		6:
			canvas.draw_arc(Vector2.ZERO, 12, 0.2, 2.8, 12, light, 3, true)
			canvas.draw_line(Vector2(-25, -5), Vector2(25, -5), light, 2, true)
		7:
			canvas.draw_line(Vector2(-29, -15), Vector2(29, -15), light, 4, true)
			for x in [-16, -5, 6, 17]:
				canvas.draw_line(Vector2(x, -7), Vector2(x, 12), dark, 4, true)
		8:
			canvas.draw_rect(Rect2(-26, -10, 52, 7), Color("#f8ddb3"))
			canvas.draw_rect(Rect2(-25, 3, 50, 7), Color("#cce0cf"))
			canvas.draw_line(Vector2(-28, 0), Vector2(28, 0), ink, 2)
		9:
			canvas.draw_colored_polygon(PackedVector2Array([Vector2(-21,-25), Vector2(0,-10), Vector2(18,-25), Vector2(20,2), Vector2(-22,2)]), Color("#4b876f"))
			canvas.draw_line(Vector2(-21, 5), Vector2(21, 5), light, 4, true)
		10:
			canvas.draw_line(Vector2(-22, -13), Vector2(22, -13), light, 4, true)
			canvas.draw_arc(Vector2(0, -10), 16, 0.0, PI, 16, dark, 3, true)
		11:
			canvas.draw_line(Vector2(-23, -12), Vector2(23, -12), light, 6, true)
			canvas.draw_line(Vector2(-16, -4), Vector2(15, 19), dark, 5, true)
			canvas.draw_line(Vector2(16, -4), Vector2(-15, 19), dark, 5, true)

func _ready() -> void:
	mass = ITEMS[item_id][3]
	var material := PhysicsMaterial.new()
	material.friction = ITEMS[item_id][4]
	physics_material_override = material
	angular_damp = 1.3
	linear_damp = 0.35
	continuous_cd = RigidBody2D.CCD_MODE_CAST_SHAPE
	contact_monitor = true
	max_contacts_reported = 8
	var shape := ConvexPolygonShape2D.new()
	shape.points = outline(item_id)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	add_child(collision)
	body_entered.connect(_on_contact)

func _draw() -> void:
	paint(self, item_id)

func _on_contact(_other: Node) -> void:
	if not has_landed:
		has_landed = true
		landed.emit(self)
