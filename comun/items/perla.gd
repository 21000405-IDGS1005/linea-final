extends Node3D

@export var velocidad := 44.0
@export var duracion := 6.0
@export var autodirigida := true
@export var giro := 5.0

const ALTURA_VUELO := 0.55
const DISTANCIA_PASO := 6.0

var dueno: Canica
var objetivo: Canica
var pista: Pista
var canicas: Array = []
var direccion := Vector3.FORWARD


func _physics_process(delta: float) -> void:
	duracion -= delta
	if duracion <= 0.0:
		queue_free()
		return
	if autodirigida and is_instance_valid(objetivo) and not objetivo.esta_eliminada and not objetivo.terminada:
		var destino := objetivo.global_position
		if pista:
			destino.y = pista.punto(objetivo.indice).y + ALTURA_VUELO
		var hacia := destino - global_position
		if hacia.dot(direccion) < 0.0 and hacia.length() < DISTANCIA_PASO:
			autodirigida = false
		else:
			direccion = direccion.slerp(hacia.normalized(), minf(1.0, giro * delta)).normalized()
	global_position += direccion * velocidad * delta
	for canica: Canica in canicas:
		if canica == dueno or canica.esta_eliminada or canica.terminada:
			continue
		if canica.global_position.distance_to(global_position) < 1.0:
			canica.recibir_dano(global_position - direccion)
			queue_free()
			return
