class_name PilotoIA
extends Node

const MARGEN_ESQUIVA := 2.6
const RANGO_VISION := 32.0
const FACTOR_SALTO := 0.435

var canica: Canica
var carrera: Node
var aceleracion := 0.82
var precision := 0.8
var agresividad := 0.6

var _carril := 0.0
var _cambio_carril := 0.0
var _espera_item := 2.0
var _decisiones := {}


func actualizar(delta: float) -> void:
	var pista := canica.pista
	var indice := canica.indice
	var rapidez := maxf(canica.linear_velocity.dot(pista.tangente(indice)), 1.0)
	var acelerar_a_fondo := false
	_cambio_carril -= delta
	if _cambio_carril <= 0.0:
		_carril = randf_range(-2.8, 2.8)
		_cambio_carril = randf_range(1.5, 4.0)
	var objetivo := _carril
	var saltar := false
	var obstaculo := pista.obstaculo_adelante(indice, RANGO_VISION)
	if not obstaculo.is_empty():
		if not _decisiones.has(obstaculo.id):
			_decisiones[obstaculo.id] = randf() < precision
		if _decisiones[obstaculo.id]:
			match obstaculo.tipo:
				"bloque":
					objetivo = _esquivar(obstaculo.lateral)
				"movil", "giratorio":
					saltar = obstaculo.indice - indice <= FACTOR_SALTO * rapidez
					acelerar_a_fondo = true
	if pista.distancia_hueco(indice) / rapidez < 0.09:
		saltar = true
	var lateral_actual := pista.lateral_de(canica.global_position, indice)
	canica.entrada_lateral = clampf((objetivo - lateral_actual) * 0.8, -1.0, 1.0)
	var distancia_jugador: float = carrera.jugador.indice - indice
	canica.entrada_acelerar = 1.0 if acelerar_a_fondo else clampf(aceleracion + distancia_jugador * 0.004, 0.5, 1.0)
	canica.entrada_frenar = 0.0
	canica.entrada_saltar = saltar
	_gestionar_item(delta)


func _esquivar(lateral_obstaculo: float) -> float:
	var izquierda := lateral_obstaculo - MARGEN_ESQUIVA
	var derecha := lateral_obstaculo + MARGEN_ESQUIVA
	if izquierda < -Pista.LIMITE_LATERAL:
		return derecha
	if derecha > Pista.LIMITE_LATERAL:
		return izquierda
	return izquierda if absf(_carril - izquierda) < absf(_carril - derecha) else derecha


func _gestionar_item(delta: float) -> void:
	if canica.item == Items.Tipo.NINGUNO:
		_espera_item = randf_range(0.8, 4.0) * (1.6 - agresividad)
		return
	_espera_item -= delta
	if _espera_item > 0.0:
		return
	var usar := _espera_item < -10.0
	match canica.item:
		Items.Tipo.BOOST:
			usar = true
		Items.Tipo.CORAZON:
			usar = usar or canica.vidas < Juego.VIDAS_MAXIMAS
		Items.Tipo.AVANCE, Items.Tipo.PERLA_ROJA:
			usar = usar or carrera.rival_adelante(canica) != null
		Items.Tipo.PERLA_MORADA:
			var rival: Canica = carrera.rival_adelante(canica)
			usar = usar or (rival != null and rival.indice - indice_propio() < 30.0)
		Items.Tipo.HAZ:
			var perseguidor: Canica = carrera.rival_atras(canica)
			usar = usar or (perseguidor != null and indice_propio() - perseguidor.indice < 25.0)
	if usar:
		canica.entrada_item = true
		_espera_item = randf_range(0.6, 2.0)


func indice_propio() -> float:
	return canica.indice
