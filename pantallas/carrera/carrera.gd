extends Node3D

enum Estado { CUENTA, CARRERA, FINAL }

const ESCENA_CANICA := preload("res://comun/canica/canica.tscn")
const ESCENA_FONDO := preload("res://comun/escenario/fondo_mundo.tscn")
const SALIDA: Array[Vector2] = [Vector2(0, -3), Vector2(0, 0), Vector2(0, 3), Vector2(4, -3), Vector2(4, 3), Vector2(4, 0)]

@onready var hud: CanvasLayer = $HUD
@onready var camara: Node3D = $CamaraCarrera
@onready var contenedor_canicas: Node3D = $Canicas
@onready var efectos: Node3D = $Efectos
@onready var gestor_items: Node = $GestorItems
@onready var pausa: CanvasLayer = $Pausa
@onready var resultados: CanvasLayer = $Resultados
@onready var etiqueta_resultado: Label = %EtiquetaResultado
@onready var titulo_resultado: Label = %TituloResultado
@onready var detalle_resultado: Label = %DetalleResultado
@onready var tiempo_resultado: Label = %TiempoResultado
@onready var record_resultado: Label = %RecordResultado
@onready var tabla: VBoxContainer = %Tabla
@onready var siguiente: Button = %Siguiente
@onready var reintentar: Button = %Reintentar
@onready var salir_resultados: Button = %SalirResultados

var pista: Pista
var canicas: Array[Canica] = []
var jugador: Canica
var clasificacion: Array[Canica] = []
var llegadas: Array[Canica] = []
var eliminadas: Array[Canica] = []
var tiempo := 0.0
var estado := Estado.CUENTA


func _ready() -> void:
	get_tree().paused = false
	pista = load(Juego.NIVELES[Juego.nivel_actual].escena).instantiate()
	add_child(pista)
	_crear_fondo()
	_crear_canicas()
	gestor_items.carrera = self
	gestor_items.efectos = efectos
	camara.objetivo = jugador
	camara.pista = pista
	camara.colocar_inmediato()
	hud.mostrar_vidas(jugador.vidas)
	hud.mostrar_item(Items.Tipo.NINGUNO, 0)
	hud.mostrar_record(Juego.mejor_tiempo(Juego.nivel_actual, Juego.dificultad))
	pausa.reiniciar.connect(_reiniciar)
	pausa.salir.connect(_salir)
	siguiente.pressed.connect(_siguiente)
	reintentar.pressed.connect(_reiniciar)
	salir_resultados.pressed.connect(_salir)
	_actualizar_clasificacion()
	_cuenta_regresiva()


func _physics_process(delta: float) -> void:
	if estado == Estado.CARRERA:
		tiempo += delta
		hud.actualizar_tiempo(tiempo)
	_actualizar_clasificacion()
	hud.mostrar_posicion(jugador.posicion, canicas.size())
	hud.mostrar_velocidad(0.0 if jugador.freeze else jugador.velocidad_kmh())
	var recorrido := float(pista.indice_meta - Pista.INDICE_SALIDA)
	var marcadores: Array[Dictionary] = []
	for canica in canicas:
		marcadores.append({
			"fraccion": (canica.indice - Pista.INDICE_SALIDA) / recorrido,
			"color": canica.color,
			"jugador": canica.es_jugador,
			"eliminada": canica.esta_eliminada,
		})
	hud.actualizar_progreso(marcadores)


func rival_adelante(canica: Canica) -> Canica:
	var lugar := clasificacion.find(canica)
	for i in range(lugar - 1, -1, -1):
		if _en_competencia(clasificacion[i]):
			return clasificacion[i]
	return null


func rival_atras(canica: Canica) -> Canica:
	var lugar := clasificacion.find(canica)
	for i in range(lugar + 1, clasificacion.size()):
		if _en_competencia(clasificacion[i]):
			return clasificacion[i]
	return null


func _en_competencia(canica: Canica) -> bool:
	return not canica.terminada and not canica.esta_eliminada


func _crear_fondo() -> void:
	var fondo: Node3D = ESCENA_FONDO.instantiate()
	var centro := pista.limites.get_center()
	var radio := Vector2(pista.limites.size.x, pista.limites.size.z).length() * 0.5
	fondo.position = Vector3(centro.x, pista.limites.position.y - 8.0, centro.z)
	var montanas = fondo.get_node("Montanas")
	montanas.cantidad = 40
	montanas.radio_minimo = radio + 80.0
	montanas.radio_maximo = radio + 180.0
	montanas.altura_minima = 60.0
	montanas.altura_maxima = 90.0 + pista.limites.size.y
	add_child(fondo)


func _crear_canicas() -> void:
	var dificultad: Dictionary = Juego.DIFICULTADES[Juego.dificultad]
	var colores: Array[int] = []
	for i in Juego.COLORES.size():
		if i != Juego.color_indice:
			colores.append(i)
	for n in SALIDA.size():
		var canica: Canica = ESCENA_CANICA.instantiate()
		var es_jugador := n == SALIDA.size() - 1
		if es_jugador:
			canica.configurar("Tú", Juego.color_canica(), Juego.textura_indice, Juego.neon_activo, true)
		else:
			canica.configurar(Juego.RIVALES[n], Juego.COLORES[colores[n]], randi() % Juego.TEXTURAS.size(), true, false)
			canica.factor_velocidad = dificultad.velocidad * randf_range(0.97, 1.03)
		var indice := float(Pista.INDICE_SALIDA - 3) - SALIDA[n].x
		canica.pista = pista
		canica.indice = indice
		canica.position = pista.punto(indice) + pista.lateral(indice) * SALIDA[n].y + Vector3.UP * (Canica.RADIO + 0.05)
		canica.freeze = true
		contenedor_canicas.add_child(canica)
		if es_jugador:
			jugador = canica
			var piloto_jugador := PilotoJugador.new()
			piloto_jugador.canica = canica
			canica.piloto = piloto_jugador
			canica.add_child(piloto_jugador)
		else:
			var piloto_ia := PilotoIA.new()
			piloto_ia.canica = canica
			piloto_ia.carrera = self
			piloto_ia.aceleracion = dificultad.aceleracion
			piloto_ia.precision = dificultad.precision
			piloto_ia.agresividad = dificultad.agresividad
			canica.piloto = piloto_ia
			canica.add_child(piloto_ia)
		canica.item_usado.connect(gestor_items.usar)
		canica.fue_eliminada.connect(_al_eliminar)
		canica.llego.connect(_al_llegar)
		canicas.append(canica)
	jugador.vidas_cambiadas.connect(hud.mostrar_vidas)
	jugador.item_cambiado.connect(hud.mostrar_item)
	jugador.danada.connect(func(_canica: Canica) -> void: hud.destello_dano())


func _cuenta_regresiva() -> void:
	await get_tree().create_timer(0.8, false).timeout
	for numero in ["3", "2", "1"]:
		hud.cuenta(numero)
		Sonido.efecto("cuenta")
		await get_tree().create_timer(0.85, false).timeout
	hud.cuenta("¡YA!")
	Sonido.efecto("ya")
	for canica in canicas:
		canica.freeze = false
	estado = Estado.CARRERA


func _actualizar_clasificacion() -> void:
	var en_pista: Array[Canica] = []
	for canica in canicas:
		if _en_competencia(canica):
			en_pista.append(canica)
	en_pista.sort_custom(func(a: Canica, b: Canica) -> bool: return a.indice > b.indice)
	clasificacion.clear()
	clasificacion.append_array(llegadas)
	clasificacion.append_array(en_pista)
	for i in range(eliminadas.size() - 1, -1, -1):
		clasificacion.append(eliminadas[i])
	for i in clasificacion.size():
		clasificacion[i].posicion = i + 1


func _al_llegar(canica: Canica) -> void:
	llegadas.append(canica)
	canica.tiempo_llegada = tiempo
	if canica == jugador:
		_finalizar(true, llegadas.size())
	elif llegadas.size() == 1 and estado == Estado.CARRERA:
		hud.aviso("%s CRUZÓ LA META" % canica.nombre.to_upper(), canica.color)


func _al_eliminar(canica: Canica) -> void:
	eliminadas.append(canica)
	_explosion(canica.global_position, canica.color)
	Sonido.efecto("eliminado", 1.0, 0.0 if canica.es_jugador else -6.0)
	if canica == jugador:
		_finalizar(false, canicas.size() - eliminadas.size() + 1)
	elif estado == Estado.CARRERA:
		hud.aviso("%s ELIMINADO" % canica.nombre.to_upper(), canica.color)


func _explosion(posicion: Vector3, color: Color) -> void:
	var particulas := CPUParticles3D.new()
	var malla := SphereMesh.new()
	malla.radius = 0.08
	malla.height = 0.16
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(color.r * 3.0, color.g * 3.0, color.b * 3.0)
	malla.material = material
	particulas.mesh = malla
	particulas.amount = 70
	particulas.lifetime = 0.9
	particulas.one_shot = true
	particulas.explosiveness = 1.0
	particulas.direction = Vector3.UP
	particulas.spread = 180.0
	particulas.initial_velocity_min = 5.0
	particulas.initial_velocity_max = 12.0
	particulas.gravity = Vector3(0, -9.8, 0)
	efectos.add_child(particulas)
	particulas.global_position = posicion
	particulas.emitting = true
	get_tree().create_timer(1.5, false).timeout.connect(particulas.queue_free)


func _finalizar(llego: bool, lugar: int) -> void:
	if estado == Estado.FINAL:
		return
	estado = Estado.FINAL
	pausa.habilitado = false
	var nuevo_record := false
	if llego:
		nuevo_record = Juego.registrar_resultado(lugar, tiempo)
		Sonido.efecto("meta")
	await get_tree().create_timer(1.8, false).timeout
	_mostrar_resultados(llego, lugar, nuevo_record)


func _mostrar_resultados(llego: bool, lugar: int, nuevo_record: bool) -> void:
	var historia := Juego.modo == Juego.Modo.HISTORIA
	var gano := llego and lugar == 1
	var datos: Dictionary = Juego.NIVELES[Juego.nivel_actual]
	etiqueta_resultado.text = "%s  ·  %s  ·  %s" % ["HISTORIA" if historia else "CARRERA LIBRE", String(datos.pista).to_upper(), String(Juego.DIFICULTADES[Juego.dificultad].nombre).to_upper()]
	titulo_resultado.text = "%d° LUGAR" % lugar if llego else "ELIMINADO"
	if not llego:
		detalle_resultado.text = "Te quedaste sin vidas. Inténtalo de nuevo."
	elif historia and gano and not Juego.hay_siguiente_nivel():
		detalle_resultado.text = Juego.TEXTO_FINAL
	elif historia and gano:
		detalle_resultado.text = "Nivel %d desbloqueado: %s." % [Juego.nivel_actual + 2, Juego.NIVELES[Juego.nivel_actual + 1].titulo]
	elif historia:
		detalle_resultado.text = "Necesitas el 1er lugar para avanzar en la historia."
	else:
		detalle_resultado.text = "Carrera terminada."
	tiempo_resultado.text = Juego.formatear_tiempo(tiempo) if llego else "--:--.--"
	record_resultado.visible = nuevo_record
	_llenar_tabla()
	siguiente.visible = Juego.hay_siguiente_nivel() and (gano or not historia)
	hud.visible = false
	resultados.visible = true
	UI.enfocar_al_pasar(resultados)
	if siguiente.visible:
		siguiente.grab_focus()
	else:
		reintentar.grab_focus()


func _llenar_tabla() -> void:
	_actualizar_clasificacion()
	for hijo in tabla.get_children():
		hijo.queue_free()
	for canica in clasificacion:
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 18)
		var lugar := Label.new()
		lugar.text = "%d°" % canica.posicion
		lugar.custom_minimum_size = Vector2(56, 0)
		lugar.theme_type_variation = &"Valor"
		var punto := ColorRect.new()
		punto.color = canica.color
		punto.custom_minimum_size = Vector2(18, 18)
		punto.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var nombre := Label.new()
		nombre.text = canica.nombre
		nombre.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if canica.es_jugador:
			nombre.add_theme_color_override("font_color", Color(0.85, 1, 1))
		var marca := Label.new()
		marca.theme_type_variation = &"Etiqueta"
		if canica.esta_eliminada:
			marca.text = "ELIMINADO"
		elif canica.terminada:
			marca.text = Juego.formatear_tiempo(canica.tiempo_llegada)
		else:
			marca.text = "EN PISTA"
		fila.add_child(lugar)
		fila.add_child(punto)
		fila.add_child(nombre)
		fila.add_child(marca)
		tabla.add_child(fila)


func _siguiente() -> void:
	Juego.nivel_actual += 1
	Transicion.ir_a(Rutas.CARRERA)


func _reiniciar() -> void:
	get_tree().paused = false
	Transicion.ir_a(Rutas.CARRERA)


func _salir() -> void:
	get_tree().paused = false
	Transicion.ir_a(Rutas.SELECTOR)
