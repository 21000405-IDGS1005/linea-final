extends Node3D

@export var velocidad := 1.3

@onready var brazo: AnimatableBody3D = $Brazo


func _ready() -> void:
	brazo.rotation.y = randf() * TAU


func _physics_process(delta: float) -> void:
	brazo.rotation.y = wrapf(brazo.rotation.y + velocidad * delta, 0.0, TAU)
