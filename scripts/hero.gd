class_name Hero
extends Node2D
## The child the player controls. Walks while a direction is held, or towards a tapped spot.

signal arrived
signal moved

const SPEED := 320.0
const STRIDE := 13.0
const LEG_SWING := 0.42
const BOB := 5.0
const JUMP := 34.0

var min_x := 50.0
var max_x := 1000.0
var facing := 1.0
var can_walk := true:
	set(value):
		can_walk = value
		if not value:
			stop()

var _held := 0.0
var _target := NAN
var _on_arrival := Callable()
var _stride := 0.0
var _worn := "maryam"
var _cheer: Tween

@onready var _figure: Node2D = $Figure
@onready var _legs: Array[Node2D] = [$Figure/LegL, $Figure/LegR]


func _ready() -> void:
	wear(Game.hero)


func wear(hero: String) -> void:
	_worn = hero
	$Figure/Body.texture = load("res://assets/art/people/%s_body.svg" % hero)
	$Figure/LegL/Art.texture = load("res://assets/art/people/%s_leg_l.svg" % hero)
	$Figure/LegR/Art.texture = load("res://assets/art/people/%s_leg_r.svg" % hero)


## Called by the on-screen arrows: -1 left, 1 right, 0 released.
func hold(direction: float) -> void:
	_held = direction
	if direction != 0.0:
		_forget_target()


## Walks to `x`, then runs `on_arrival` unless the player changes their mind.
func walk_to(x: float, on_arrival := Callable()) -> void:
	_target = clampf(x, min_x, max_x)
	_on_arrival = on_arrival


func stop() -> void:
	_held = 0.0
	_forget_target()
	_pose(0.0)


func face(direction: float) -> void:
	facing = -1.0 if direction < 0.0 else 1.0
	_figure.scale.x = facing


## Arms up and happy jumps. Walking away ends it at once.
func cheer(jumps := 2) -> void:
	_stop_cheering()
	$Figure/Body.texture = load("res://assets/art/people/%s_cheer.svg" % _worn)
	_cheer = create_tween()
	for i in jumps:
		_cheer.tween_property(_figure, "position:y", -JUMP, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		_cheer.tween_property(_figure, "position:y", 0.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_cheer.tween_interval(0.7)
	_cheer.tween_callback(_stop_cheering)


func is_cheering() -> bool:
	return _cheer != null


func _stop_cheering() -> void:
	if _cheer == null:
		return
	_cheer.kill()
	_cheer = null
	_figure.position.y = 0.0
	$Figure/Body.texture = load("res://assets/art/people/%s_body.svg" % _worn)


func is_walking() -> bool:
	return can_walk and _direction() != 0.0


func _physics_process(delta: float) -> void:
	if not can_walk:
		return
	var keys := Input.get_axis("walk_left", "walk_right")
	if keys != 0.0:
		_forget_target()
	var direction := _direction()
	if direction == 0.0:
		if not is_cheering():
			_pose(0.0)
		if not is_nan(_target):
			_arrive()
		return
	_stop_cheering()
	face(direction)
	var next := position.x + direction * SPEED * delta
	if not is_nan(_target) and (_target - next) * direction <= 0.0:
		next = _target
	position.x = clampf(next, min_x, max_x)
	_stride += STRIDE * delta
	_pose(sin(_stride))
	moved.emit()
	if not is_nan(_target) and is_equal_approx(position.x, _target):
		_arrive()


func _direction() -> float:
	var keys := Input.get_axis("walk_left", "walk_right")
	if keys != 0.0:
		return signf(keys)
	if _held != 0.0:
		return _held
	if not is_nan(_target) and not is_equal_approx(position.x, _target):
		return signf(_target - position.x)
	return 0.0


func _arrive() -> void:
	var then := _on_arrival
	_forget_target()
	_pose(0.0)
	arrived.emit()
	if then.is_valid():
		then.call()


func _forget_target() -> void:
	_target = NAN
	_on_arrival = Callable()


func _pose(swing: float) -> void:
	if not is_node_ready():
		return
	_legs[0].rotation = swing * LEG_SWING
	_legs[1].rotation = -swing * LEG_SWING
	_figure.position.y = -absf(swing) * BOB
