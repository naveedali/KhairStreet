class_name Confetti
## Stars, hearts and petals. Each burst cleans up after itself.

const SHAPES: Array[String] = ["star_gold", "star_teal", "heart", "petal"]


## A small pop around a point, for one kind act.
static func burst(parent: Node, at: Vector2) -> void:
	for shape in SHAPES:
		var bits := _bits(shape, 7, 1.3)
		bits.position = at
		bits.z_index = 20
		bits.explosiveness = 0.95
		bits.direction = Vector2.UP
		bits.spread = 75.0
		bits.initial_velocity_min = 130.0
		bits.initial_velocity_max = 300.0
		bits.gravity = Vector2(0.0, 420.0)
		_start(parent, bits)


## Gentle confetti falling across the whole view, for something finished.
static func shower(parent: Node, view: Vector2) -> void:
	for shape in SHAPES:
		var bits := _bits(shape, 22, 3.2)
		bits.position = Vector2(view.x / 2.0, -30.0)
		bits.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
		bits.emission_rect_extents = Vector2(view.x / 2.0, 20.0)
		bits.explosiveness = 0.35
		bits.direction = Vector2.DOWN
		bits.spread = 25.0
		bits.initial_velocity_min = 90.0
		bits.initial_velocity_max = 200.0
		bits.gravity = Vector2(0.0, 70.0)
		_start(parent, bits)


static func _bits(shape: String, amount: int, life: float) -> CPUParticles2D:
	var bits := CPUParticles2D.new()
	bits.texture = load("res://assets/art/celebrate/%s.svg" % shape)
	bits.amount = amount
	bits.lifetime = life
	bits.one_shot = true
	bits.emitting = false
	bits.scale_amount_min = 0.6
	bits.scale_amount_max = 1.1
	bits.angle_max = 360.0
	bits.angular_velocity_min = -160.0
	bits.angular_velocity_max = 160.0
	var fade := Gradient.new()
	fade.offsets = PackedFloat32Array([0.0, 0.75, 1.0])
	fade.colors = PackedColorArray([Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)])
	bits.color_ramp = fade
	return bits


static func _start(parent: Node, bits: CPUParticles2D) -> void:
	parent.add_child(bits)
	bits.finished.connect(bits.queue_free)
	bits.emitting = true
