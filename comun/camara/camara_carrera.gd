extends Node3D

const FOV_NORMAL := 70.0
const FOV_BOOST := 82.0

@onready var brazo: SpringArm3D = $Brazo
@onready var camara: Camera3D = $Brazo/Camara

var objetivo: Canica
var pista: Pista


func colocar_inmediato() -> void:
	global_position = objetivo.global_position
	rotation.y = _rumbo()
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if objetivo == null:
		return
	rotation.y = lerp_angle(rotation.y, _rumbo(), 1.0 - exp(-5.0 * delta))
	if not objetivo.esta_eliminada:
		global_position = global_position.lerp(objetivo.global_position, 1.0 - exp(-14.0 * delta))
	var fov_objetivo := FOV_BOOST if objetivo.tiempo_boost > 0.0 else FOV_NORMAL
	camara.fov = lerpf(camara.fov, fov_objetivo, 1.0 - exp(-4.0 * delta))


func _rumbo() -> float:
	var direccion := pista.tangente_horizontal(objetivo.indice + 4.0)
	return atan2(-direccion.x, -direccion.z)
