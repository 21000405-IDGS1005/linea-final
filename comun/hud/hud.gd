extends CanvasLayer

@onready var icono_habilidad: TextureRect = %IconoHabilidad
@onready var usos: Label = %Usos
@onready var panel_habilidad: PanelContainer = %Habilidad
@onready var tiempo: Label = %Tiempo
@onready var record: Label = %Record
@onready var vidas: HBoxContainer = %Vidas
@onready var posicion: Label = %Posicion
@onready var velocidad: Label = %Velocidad
@onready var cuenta_regresiva: Label = %Cuenta
@onready var aviso_texto: Label = %Aviso
@onready var progreso: Control = %Progreso
@onready var destello: TextureRect = %Destello

var _tween_aviso: Tween


func actualizar_tiempo(segundos: float) -> void:
	tiempo.text = Juego.formatear_tiempo(segundos)


func mostrar_record(segundos: float) -> void:
	record.text = "RÉCORD  " + Juego.formatear_tiempo(segundos)


func mostrar_vidas(cantidad: int) -> void:
	for i in vidas.get_child_count():
		vidas.get_child(i).visible = i < cantidad


func mostrar_item(tipo: Items.Tipo, cantidad: int) -> void:
	if tipo == Items.Tipo.NINGUNO:
		icono_habilidad.texture = null
		usos.text = ""
		panel_habilidad.self_modulate = Color(1, 1, 1, 0.6)
		return
	var datos: Dictionary = Items.DATOS[tipo]
	icono_habilidad.texture = datos.icono
	icono_habilidad.modulate = datos.color
	usos.text = "x%d" % cantidad if cantidad > 1 else ""
	panel_habilidad.self_modulate = Color.WHITE
	panel_habilidad.pivot_offset = panel_habilidad.size * 0.5
	panel_habilidad.scale = Vector2(1.18, 1.18)
	create_tween().tween_property(panel_habilidad, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)


func mostrar_posicion(lugar: int, total: int) -> void:
	posicion.text = "%d°/%d" % [lugar, total]


func mostrar_velocidad(kmh: float) -> void:
	velocidad.text = "%d KM/H" % roundi(kmh)


func cuenta(texto: String) -> void:
	cuenta_regresiva.text = texto
	cuenta_regresiva.visible = true
	cuenta_regresiva.pivot_offset = cuenta_regresiva.size * 0.5
	cuenta_regresiva.scale = Vector2(1.6, 1.6)
	cuenta_regresiva.modulate.a = 1.0
	var animacion := create_tween()
	animacion.tween_property(cuenta_regresiva, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	animacion.tween_interval(0.35)
	animacion.tween_property(cuenta_regresiva, "modulate:a", 0.0, 0.2)


func aviso(texto: String, color := Color.WHITE) -> void:
	aviso_texto.text = texto
	aviso_texto.modulate = Color(color, 1.0)
	if _tween_aviso:
		_tween_aviso.kill()
	_tween_aviso = create_tween()
	_tween_aviso.tween_interval(1.6)
	_tween_aviso.tween_property(aviso_texto, "modulate:a", 0.0, 0.4)


func destello_dano() -> void:
	destello.modulate.a = 0.55
	create_tween().tween_property(destello, "modulate:a", 0.0, 0.45)


func actualizar_progreso(datos: Array[Dictionary]) -> void:
	progreso.actualizar(datos)
