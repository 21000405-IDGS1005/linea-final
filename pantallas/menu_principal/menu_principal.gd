extends Node3D

@onready var titulo: Label = %Titulo
@onready var historia: Button = %Historia
@onready var carrera_libre: Button = %CarreraLibre
@onready var personalizar: Button = %Personalizar
@onready var salir: Button = %Salir


func _ready() -> void:
	titulo.text = Juego.NOMBRE_JUEGO
	historia.pressed.connect(_abrir_selector.bind(Juego.Modo.HISTORIA))
	carrera_libre.pressed.connect(_abrir_selector.bind(Juego.Modo.LIBRE))
	personalizar.pressed.connect(Transicion.ir_a.bind(Rutas.PERSONALIZAR))
	salir.pressed.connect(get_tree().quit)
	UI.enfocar_al_pasar(self)
	historia.grab_focus()


func _abrir_selector(modo: Juego.Modo) -> void:
	Juego.modo = modo
	Transicion.ir_a(Rutas.SELECTOR)
