extends Node

signal apariencia_cambiada

enum Modo { HISTORIA, LIBRE }

const NOMBRE_JUEGO := "LÍNEA FINAL"
const RUTA_GUARDADO := "user://progreso.cfg"
const VIDAS_INICIALES := 3
const VIDAS_MAXIMAS := 4

const COLORES: Array[Color] = [
	Color("#00f0ff"),
	Color("#ff2bd6"),
	Color("#39ff14"),
	Color("#ff8a00"),
	Color("#ffe600"),
	Color("#ff1f3d"),
	Color("#9d4dff"),
	Color("#e8f4ff"),
]

const TEXTURAS: Array[String] = ["Lisa", "Rayas", "Cuadrícula", "Cristal"]

const DIFICULTADES: Array[Dictionary] = [
	{"nombre": "Fácil", "velocidad": 0.9, "aceleracion": 0.7, "precision": 0.85, "agresividad": 0.3},
	{"nombre": "Normal", "velocidad": 1.0, "aceleracion": 0.82, "precision": 0.92, "agresividad": 0.6},
	{"nombre": "Difícil", "velocidad": 1.06, "aceleracion": 0.92, "precision": 0.97, "agresividad": 0.9},
]

const RIVALES: Array[String] = ["Navaja", "Toro", "Sombra", "Rayo", "Cuervo"]

const TEXTO_FINAL := "Cruzas primero la Línea Final. Las puertas de la prisión se abren y, del otro lado, tu hijo te espera. Eres libre."

const NIVELES: Array[Dictionary] = [
	{
		"titulo": "La propuesta",
		"escena": "res://pistas/pista_1.tscn",
		"pista": "Corredor de Celdas",
		"descripcion": "Pista corta y abierta, ideal para aprender a controlar la canica.",
		"historia": "Robaste para cubrir los gastos de tu hijo y te atraparon. En la celda 47 una voz te ofrece un trato: correr en la Línea Final. Gana y quedas libre. Pierde y no vuelves.",
	},
	{
		"titulo": "Los veteranos",
		"escena": "res://pistas/pista_2.tscn",
		"pista": "Anillo de Vigilancia",
		"descripcion": "Curvas cerradas alrededor de la torre central. Cuidado con los bordes.",
		"historia": "Sobreviviste a tu primera carrera. Ahora los demás corredores conocen tu color y no piensan dejarte pasar. Cuida tus vidas: aquí nadie perdona.",
	},
	{
		"titulo": "Sin retorno",
		"escena": "res://pistas/pista_3.tscn",
		"pista": "Caída Libre",
		"descripcion": "Rampas y saltos sobre el vacío. Cada caída cuesta una vida.",
		"historia": "La pista se eleva sobre el vacío. Una caída cuesta una vida y el reloj no se detiene. Piensas en tu hijo y aceleras.",
	},
	{
		"titulo": "La última vuelta",
		"escena": "res://pistas/pista_4.tscn",
		"pista": "Línea Final",
		"descripcion": "El circuito más largo, con todos los obstáculos de la prisión.",
		"historia": "Una sola carrera te separa de casa. Los mejores corredores de la prisión te esperan en la salida. Cruza primero la línea final.",
	},
]

var color_indice := 0
var textura_indice := 0
var neon_activo := true
var dificultad := 1
var modo: Modo = Modo.HISTORIA
var nivel_actual := 0
var niveles_desbloqueados := 1
var mejores_tiempos: Dictionary = {}
var mejores_posiciones: Dictionary = {}
var volumen_musica := 0.6
var volumen_efectos := 0.9


func _ready() -> void:
	cargar()


func color_canica() -> Color:
	return COLORES[color_indice]


func cambiar_color(indice: int) -> void:
	color_indice = clampi(indice, 0, COLORES.size() - 1)
	_apariencia_modificada()


func cambiar_textura(indice: int) -> void:
	textura_indice = clampi(indice, 0, TEXTURAS.size() - 1)
	_apariencia_modificada()


func cambiar_neon(activo: bool) -> void:
	neon_activo = activo
	_apariencia_modificada()


func cambiar_volumen(bus: StringName, valor: float) -> void:
	if bus == &"Musica":
		volumen_musica = valor
	else:
		volumen_efectos = valor
	aplicar_volumenes()
	guardar()


func aplicar_volumenes() -> void:
	_volumen_bus(&"Musica", volumen_musica)
	_volumen_bus(&"Efectos", volumen_efectos)


func hay_siguiente_nivel() -> bool:
	return nivel_actual + 1 < NIVELES.size()


func cambiar_dificultad(indice: int) -> void:
	dificultad = clampi(indice, 0, DIFICULTADES.size() - 1)
	guardar()


func nivel_disponible(indice: int) -> bool:
	return modo == Modo.LIBRE or indice < niveles_desbloqueados


func mejor_tiempo(nivel: int, nivel_dificultad: int) -> float:
	return mejores_tiempos.get(_clave_record(nivel, nivel_dificultad), -1.0)


func mejor_posicion(nivel: int) -> int:
	return mejores_posiciones.get(str(nivel), 0)


func registrar_resultado(posicion: int, tiempo: float) -> bool:
	var clave := _clave_record(nivel_actual, dificultad)
	var record_anterior := mejor_tiempo(nivel_actual, dificultad)
	var nuevo_record := record_anterior < 0.0 or tiempo < record_anterior
	if nuevo_record:
		mejores_tiempos[clave] = tiempo
	if modo == Modo.HISTORIA:
		var posicion_anterior := mejor_posicion(nivel_actual)
		if posicion_anterior == 0 or posicion < posicion_anterior:
			mejores_posiciones[str(nivel_actual)] = posicion
		if posicion == 1:
			niveles_desbloqueados = clampi(nivel_actual + 2, niveles_desbloqueados, NIVELES.size())
	guardar()
	return nuevo_record


func formatear_tiempo(segundos: float) -> String:
	if segundos < 0.0:
		return "--:--.--"
	var minutos := int(segundos / 60.0)
	return "%02d:%05.2f" % [minutos, fmod(segundos, 60.0)]


func guardar() -> void:
	var archivo := ConfigFile.new()
	archivo.set_value("apariencia", "color", color_indice)
	archivo.set_value("apariencia", "textura", textura_indice)
	archivo.set_value("apariencia", "neon", neon_activo)
	archivo.set_value("progreso", "dificultad", dificultad)
	archivo.set_value("progreso", "niveles_desbloqueados", niveles_desbloqueados)
	archivo.set_value("records", "tiempos", mejores_tiempos)
	archivo.set_value("records", "posiciones", mejores_posiciones)
	archivo.set_value("audio", "musica", volumen_musica)
	archivo.set_value("audio", "efectos", volumen_efectos)
	archivo.save(RUTA_GUARDADO)


func cargar() -> void:
	var archivo := ConfigFile.new()
	if archivo.load(RUTA_GUARDADO) != OK:
		return
	color_indice = clampi(archivo.get_value("apariencia", "color", 0), 0, COLORES.size() - 1)
	textura_indice = clampi(archivo.get_value("apariencia", "textura", 0), 0, TEXTURAS.size() - 1)
	neon_activo = archivo.get_value("apariencia", "neon", true)
	dificultad = clampi(archivo.get_value("progreso", "dificultad", 1), 0, DIFICULTADES.size() - 1)
	niveles_desbloqueados = clampi(archivo.get_value("progreso", "niveles_desbloqueados", 1), 1, NIVELES.size())
	mejores_tiempos = archivo.get_value("records", "tiempos", {})
	mejores_posiciones = archivo.get_value("records", "posiciones", {})
	volumen_musica = clampf(archivo.get_value("audio", "musica", 0.6), 0.0, 1.0)
	volumen_efectos = clampf(archivo.get_value("audio", "efectos", 0.9), 0.0, 1.0)


func _clave_record(nivel: int, nivel_dificultad: int) -> String:
	return "%d_%d" % [nivel, nivel_dificultad]


func _volumen_bus(bus: StringName, valor: float) -> void:
	var indice := AudioServer.get_bus_index(bus)
	if indice >= 0:
		AudioServer.set_bus_volume_db(indice, linear_to_db(maxf(valor, 0.0001)))
		AudioServer.set_bus_mute(indice, valor <= 0.001)


func _apariencia_modificada() -> void:
	apariencia_cambiada.emit()
	guardar()
