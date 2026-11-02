extends Node3D

const TAMANO_MUESTRA := Vector2(60, 60)
const RADIO_MUESTRA := 30

@onready var colores: HBoxContainer = %Colores
@onready var texturas: HBoxContainer = %Texturas
@onready var neon: CheckButton = %Neon
@onready var volver: Button = %Volver


func _ready() -> void:
	_crear_muestras()
	_crear_texturas()
	neon.button_pressed = Juego.neon_activo
	neon.toggled.connect(Juego.cambiar_neon)
	volver.pressed.connect(_volver)
	UI.enfocar_al_pasar(self)
	colores.get_child(Juego.color_indice).grab_focus()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_volver()


func _crear_muestras() -> void:
	for i in Juego.COLORES.size():
		var muestra := Button.new()
		muestra.toggle_mode = true
		muestra.custom_minimum_size = TAMANO_MUESTRA
		muestra.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		muestra.theme_type_variation = &"BotonMuestra"
		var normal := _estilo_muestra(Juego.COLORES[i], false)
		var activa := _estilo_muestra(Juego.COLORES[i], true)
		muestra.add_theme_stylebox_override("normal", normal)
		muestra.add_theme_stylebox_override("hover", normal)
		muestra.add_theme_stylebox_override("pressed", activa)
		muestra.add_theme_stylebox_override("hover_pressed", activa)
		muestra.pressed.connect(_elegir_color.bind(i))
		colores.add_child(muestra)
	UI.marcar_unico(colores, Juego.color_indice)


func _crear_texturas() -> void:
	for i in Juego.TEXTURAS.size():
		var opcion := Button.new()
		opcion.toggle_mode = true
		opcion.theme_type_variation = &"BotonSegmento"
		opcion.text = Juego.TEXTURAS[i].to_upper()
		opcion.pressed.connect(_elegir_textura.bind(i))
		texturas.add_child(opcion)
	UI.marcar_unico(texturas, Juego.textura_indice)


func _estilo_muestra(color: Color, activa: bool) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = color
	estilo.set_corner_radius_all(RADIO_MUESTRA)
	estilo.shadow_color = Color(color, 0.55 if activa else 0.25)
	estilo.shadow_size = 16 if activa else 6
	if activa:
		estilo.set_border_width_all(4)
		estilo.border_color = Color.WHITE
	return estilo


func _elegir_color(indice: int) -> void:
	Juego.cambiar_color(indice)
	UI.marcar_unico(colores, indice)


func _elegir_textura(indice: int) -> void:
	Juego.cambiar_textura(indice)
	UI.marcar_unico(texturas, indice)


func _volver() -> void:
	Transicion.ir_a(Rutas.MENU)
