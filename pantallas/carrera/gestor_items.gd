extends Node

const ESCENA_PERLA_ROJA := preload("res://comun/items/perla_roja.tscn")
const ESCENA_PERLA_MORADA := preload("res://comun/items/perla_morada.tscn")
const ESTELA := preload("res://comun/items/estela_luz.gd")
const DURACION_BOOST := 5.0
const DURACION_AVANCE := 0.45
const AVANCE_SIN_RIVAL := 30.0

var carrera: Node
var efectos: Node3D


func usar(canica: Canica, tipo: Items.Tipo) -> void:
	var volumen := 0.0 if canica.es_jugador else -10.0
	match tipo:
		Items.Tipo.BOOST:
			canica.activar_boost(DURACION_BOOST)
			Sonido.efecto("boost", 1.0, volumen)
		Items.Tipo.CORAZON:
			canica.sumar_vida()
			Sonido.efecto("vida", 1.0, volumen)
		Items.Tipo.AVANCE:
			_avance(canica)
			Sonido.efecto("avance", 1.0, volumen)
		Items.Tipo.HAZ:
			_haz(canica)
			Sonido.efecto("haz", 1.0, volumen)
		Items.Tipo.PERLA_ROJA:
			var objetivo: Canica = carrera.rival_adelante(canica)
			if objetivo == null:
				objetivo = carrera.rival_atras(canica)
			_disparar(canica, ESCENA_PERLA_ROJA, objetivo)
			Sonido.efecto("disparo", 0.8, volumen)
			if objetivo == carrera.jugador:
				carrera.hud.aviso("¡PERLA ROJA!  SALTA", Items.DATOS[tipo].color)
		Items.Tipo.PERLA_MORADA:
			_disparar(canica, ESCENA_PERLA_MORADA, null)
			Sonido.efecto("disparo", 1.2, volumen)
	if canica.es_jugador:
		carrera.hud.aviso(String(Items.DATOS[tipo].nombre).to_upper(), Items.DATOS[tipo].color)


func _disparar(canica: Canica, escena: PackedScene, objetivo: Canica) -> void:
	var perla = escena.instantiate()
	var direccion := canica.pista.tangente(canica.indice)
	perla.dueno = canica
	perla.objetivo = objetivo
	perla.pista = canica.pista
	perla.canicas = carrera.canicas
	perla.direccion = direccion
	efectos.add_child(perla)
	perla.global_position = canica.global_position + direccion * 1.2 + Vector3.UP * 0.2
	perla.look_at(perla.global_position + direccion, Vector3.UP)


func _haz(canica: Canica) -> void:
	var estela = ESTELA.new()
	estela.dueno = canica
	estela.canicas = carrera.canicas
	estela.color = canica.color
	efectos.add_child(estela)


func _avance(canica: Canica) -> void:
	var pista := canica.pista
	var rival: Canica = carrera.rival_adelante(canica)
	var destino := rival.indice - 4.0 if rival else canica.indice + AVANCE_SIN_RIVAL
	destino = minf(destino, pista.indice_meta - 4.0)
	destino = float(pista.indice_reaparicion(destino + 3.0))
	if destino <= canica.indice + 2.0:
		return
	var clon := MeshInstance3D.new()
	var esfera := SphereMesh.new()
	esfera.radius = 0.5
	esfera.height = 1.0
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(canica.color, 0.45)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.emission_enabled = true
	material.emission = canica.color
	material.emission_energy_multiplier = 3.0
	esfera.material = material
	clon.mesh = esfera
	efectos.add_child(clon)
	clon.global_position = canica.global_position
	canica.iniciar_avance()
	var desplazamiento := create_tween()
	desplazamiento.tween_method(_mover_clon.bind(clon, pista), canica.indice, destino, DURACION_AVANCE).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await desplazamiento.finished
	clon.queue_free()
	if is_instance_valid(canica):
		canica.terminar_avance(destino)


func _mover_clon(indice: float, clon: MeshInstance3D, pista: Pista) -> void:
	clon.global_position = pista.punto(indice) + Vector3.UP * (Canica.RADIO + 0.05)
