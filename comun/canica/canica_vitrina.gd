extends RigidBody3D

@export var fuerza_salto := 5.5
@export var velocidad_giro := 0.7


func _physics_process(_delta: float) -> void:
	angular_velocity.y = velocidad_giro


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("saltar") and get_contact_count() > 0:
		apply_central_impulse(Vector3.UP * fuerza_salto)
