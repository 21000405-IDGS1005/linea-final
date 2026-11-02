extends AnimatableBody3D

@export var amplitud := 2.8
@export var velocidad := 1.6

var _tiempo := 0.0
var _base := 0.0


func _ready() -> void:
	_base = position.x
	_tiempo = randf() * TAU


func _physics_process(delta: float) -> void:
	_tiempo += delta * velocidad
	position.x = _base + sin(_tiempo) * amplitud
