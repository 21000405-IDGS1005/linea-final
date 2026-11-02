extends Node3D

const ESCENA_TARJETA := preload("res://comun/ui/tarjeta_nivel.tscn")

@onready var titulo: Label = %Titulo
@onready var lema: Label = %Lema
@onready var tarjetas: HBoxContainer = %Tarjetas
@onready var nombre_nivel: Label = %NombreNivel
@onready var texto: Label = %Texto
@onready var dificultades: HBoxContainer = %Dificultades
@onready var mejor_tiempo: Label = %MejorTiempo
@onready var fila_posicion: HBoxContainer = %FilaPosicion
@onready var mejor_posicion: Label = %MejorPosicion
@onready var comenzar: Button = %Comenzar

var es_historia := true
var seleccion := 0


func _ready() -> void:
	es_historia = Juego.modo == Juego.Modo.HISTORIA
	titulo.text = "HISTORIA" if es_historia else "CARRERA LIBRE"
	lema.text = "Gana cada carrera para desbloquear la siguiente." if es_historia else "Elige pista y dificultad. Supera tu mejor tiempo."
	fila_posicion.visible = es_historia
	_crear_tarjetas()
	_crear_dificultades()
	comenzar.pressed.connect(_comenzar)
	UI.enfocar_al_pasar(self)
	_seleccionar(_seleccion_inicial())
	tarjetas.get_child(seleccion).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		Transicion.ir_a(Rutas.MENU)


func _crear_tarjetas() -> void:
	for i in Juego.NIVELES.size():
		var tarjeta: TarjetaNivel = ESCENA_TARJETA.instantiate()
		tarjetas.add_child(tarjeta)
		var datos := Juego.NIVELES[i]
		var titulo_tarjeta: String = datos.titulo if es_historia else datos.pista
		tarjeta.configurar(i, titulo_tarjeta, _estado_nivel(i), not Juego.nivel_disponible(i))
		tarjeta.pressed.connect(_al_presionar_tarjeta.bind(i))


func _crear_dificultades() -> void:
	for i in Juego.DIFICULTADES.size():
		var opcion := Button.new()
		opcion.toggle_mode = true
		opcion.theme_type_variation = &"BotonSegmento"
		opcion.text = String(Juego.DIFICULTADES[i].nombre).to_upper()
		opcion.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		opcion.pressed.connect(_cambiar_dificultad.bind(i))
		dificultades.add_child(opcion)
	UI.marcar_unico(dificultades, Juego.dificultad)


func _seleccion_inicial() -> int:
	if Juego.nivel_disponible(Juego.nivel_actual):
		return Juego.nivel_actual
	return Juego.niveles_desbloqueados - 1


func _al_presionar_tarjeta(indice: int) -> void:
	_seleccionar(indice)
	comenzar.grab_focus()


func _seleccionar(indice: int) -> void:
	seleccion = indice
	Juego.nivel_actual = indice
	UI.marcar_unico(tarjetas, indice)
	var datos := Juego.NIVELES[indice]
	nombre_nivel.text = datos.titulo if es_historia else datos.pista
	texto.text = datos.historia if es_historia else datos.descripcion
	_actualizar_records()


func _cambiar_dificultad(indice: int) -> void:
	Juego.cambiar_dificultad(indice)
	UI.marcar_unico(dificultades, indice)
	_actualizar_records()


func _actualizar_records() -> void:
	mejor_tiempo.text = Juego.formatear_tiempo(Juego.mejor_tiempo(seleccion, Juego.dificultad))
	var posicion := Juego.mejor_posicion(seleccion)
	mejor_posicion.text = "%d°" % posicion if posicion > 0 else "--"
	for i in tarjetas.get_child_count():
		(tarjetas.get_child(i) as TarjetaNivel).actualizar_estado(_estado_nivel(i))


func _estado_nivel(indice: int) -> String:
	if not Juego.nivel_disponible(indice):
		return "BLOQUEADO"
	if es_historia:
		var posicion := Juego.mejor_posicion(indice)
		return "MEJOR POSICIÓN  %d°" % posicion if posicion > 0 else "DISPONIBLE"
	var tiempo := Juego.mejor_tiempo(indice, Juego.dificultad)
	return "RÉCORD  " + Juego.formatear_tiempo(tiempo) if tiempo >= 0.0 else "SIN RÉCORD"


func _comenzar() -> void:
	Transicion.ir_a(Rutas.CARRERA)
