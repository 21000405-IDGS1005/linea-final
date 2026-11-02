class_name Items
extends RefCounted

enum Tipo { NINGUNO, BOOST, AVANCE, CORAZON, HAZ, PERLA_ROJA, PERLA_MORADA }

const DATOS: Dictionary = {
	Tipo.BOOST: {"nombre": "Boost", "color": Color("#ff8a00"), "icono": preload("res://assets/iconos/boost.png"), "usos": 1},
	Tipo.AVANCE: {"nombre": "Avance", "color": Color("#00f0ff"), "icono": preload("res://assets/iconos/avance.png"), "usos": 1},
	Tipo.CORAZON: {"nombre": "Corazón", "color": Color("#ff2950"), "icono": preload("res://assets/iconos/corazon_extra.png"), "usos": 1},
	Tipo.HAZ: {"nombre": "Haz de luz", "color": Color("#e8f4ff"), "icono": preload("res://assets/iconos/haz.png"), "usos": 1},
	Tipo.PERLA_ROJA: {"nombre": "Perla roja", "color": Color("#ff1f3d"), "icono": preload("res://assets/iconos/perla_roja.png"), "usos": 1},
	Tipo.PERLA_MORADA: {"nombre": "Perla morada", "color": Color("#b35cff"), "icono": preload("res://assets/iconos/perla_morada.png"), "usos": 2},
}


static func aleatorio(es_primera: bool) -> Tipo:
	var opciones: Array[Tipo] = [Tipo.BOOST, Tipo.AVANCE, Tipo.CORAZON, Tipo.HAZ, Tipo.PERLA_ROJA, Tipo.PERLA_MORADA]
	if es_primera:
		opciones.erase(Tipo.AVANCE)
	return opciones.pick_random()


static func usos(tipo: Tipo) -> int:
	return DATOS[tipo].usos if DATOS.has(tipo) else 0
