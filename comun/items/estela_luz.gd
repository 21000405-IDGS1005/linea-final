extends Node3D

const DURACION_EMISION := 5.0
const VIDA_SEGMENTO := 6.0
const DISTANCIA_MINIMA := 0.9
const RADIO_CONTACTO := 0.75
const RALENTIZACION := 2.0

var dueno: Canica
var canicas: Array = []
var color := Color.WHITE

var _emision := DURACION_EMISION
var _ultimo := Vector3.ZERO
var _iniciada := false
var _segmentos: Array[Dictionary] = []
var _malla := BoxMesh.new()


func _ready() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(color, 0.55)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.emission_enabled = true
	material.emission = color
	material.emission_energy_multiplier = 3.0
	_malla.size = Vector3(0.14, 1.3, 1.0)
	_malla.material = material


func _physics_process(delta: float) -> void:
	if _emision > 0.0 and is_instance_valid(dueno) and not dueno.esta_eliminada:
		_emision -= delta
		var actual := dueno.global_position
		if not _iniciada:
			_ultimo = actual
			_iniciada = true
		elif actual.distance_to(_ultimo) >= DISTANCIA_MINIMA:
			_agregar_segmento(_ultimo, actual)
			_ultimo = actual
	var i := 0
	while i < _segmentos.size():
		_segmentos[i].edad += delta
		if _segmentos[i].edad > VIDA_SEGMENTO:
			_segmentos[i].nodo.queue_free()
			_segmentos.remove_at(i)
		else:
			i += 1
	for canica: Canica in canicas:
		if canica == dueno or canica.esta_eliminada or canica.terminada:
			continue
		for segmento in _segmentos:
			var cercano := Geometry3D.get_closest_point_to_segment(canica.global_position, segmento.a, segmento.b)
			if cercano.distance_to(canica.global_position) < RADIO_CONTACTO:
				canica.ralentizar(RALENTIZACION)
				break
	if _emision <= 0.0 and _segmentos.is_empty():
		queue_free()


func _agregar_segmento(a: Vector3, b: Vector3) -> void:
	var recorrido := b - a
	var direccion := recorrido.normalized()
	if absf(direccion.dot(Vector3.UP)) > 0.95:
		return
	var nodo := MeshInstance3D.new()
	nodo.mesh = _malla
	nodo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(nodo)
	var base := Basis.looking_at(direccion, Vector3.UP) * Basis.from_scale(Vector3(1.0, 1.0, recorrido.length()))
	nodo.global_transform = Transform3D(base, (a + b) * 0.5 + Vector3.UP * 0.15)
	_segmentos.append({"nodo": nodo, "a": a, "b": b, "edad": 0.0})
