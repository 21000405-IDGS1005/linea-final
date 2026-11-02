extends Area3D

const TIEMPO_REAPARICION := 5.0

@onready var modelo: Node3D = $Modelo
@onready var marco_a: MeshInstance3D = $Modelo/MarcoA
@onready var marco_b: MeshInstance3D = $Modelo/MarcoB
@onready var nucleo: MeshInstance3D = $Modelo/Nucleo

var _espera := 0.0
var _tiempo := 0.0


func _ready() -> void:
	body_entered.connect(_al_tocar)
	_tiempo = randf() * TAU


func _process(delta: float) -> void:
	_tiempo += delta
	marco_a.rotate(Vector3(1, 1, 0).normalized(), delta * 1.4)
	marco_b.rotate(Vector3(0, 1, 1).normalized(), -delta * 1.1)
	nucleo.rotate_y(delta * 2.0)
	modelo.position.y = sin(_tiempo * 2.0) * 0.15
	if _espera > 0.0:
		_espera -= delta
		if _espera <= 0.0:
			modelo.visible = true
			set_deferred("monitoring", true)


func _al_tocar(cuerpo: Node3D) -> void:
	if _espera > 0.0 or not cuerpo is Canica:
		return
	var canica := cuerpo as Canica
	if not canica.puede_recibir_item():
		return
	canica.recibir_item(Items.aleatorio(canica.posicion == 1))
	modelo.visible = false
	set_deferred("monitoring", false)
	_espera = TIEMPO_REAPARICION
