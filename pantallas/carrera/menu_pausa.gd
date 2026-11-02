extends CanvasLayer

signal reiniciar
signal salir

@onready var continuar: Button = %Continuar
@onready var boton_reiniciar: Button = %Reiniciar
@onready var boton_salir: Button = %Salir
@onready var musica: HSlider = %Musica
@onready var efectos: HSlider = %Efectos

var habilitado := true


func _ready() -> void:
	visible = false
	musica.value = Juego.volumen_musica
	efectos.value = Juego.volumen_efectos
	musica.value_changed.connect(func(valor: float) -> void: Juego.cambiar_volumen(&"Musica", valor))
	efectos.value_changed.connect(func(valor: float) -> void: Juego.cambiar_volumen(&"Efectos", valor))
	continuar.pressed.connect(cerrar)
	boton_reiniciar.pressed.connect(_emitir.bind(reiniciar))
	boton_salir.pressed.connect(_emitir.bind(salir))
	UI.enfocar_al_pasar(self)


func _unhandled_input(event: InputEvent) -> void:
	if not habilitado or not event.is_action_pressed("pausa"):
		return
	get_viewport().set_input_as_handled()
	if visible:
		cerrar()
	else:
		abrir()


func abrir() -> void:
	visible = true
	get_tree().paused = true
	continuar.grab_focus()


func cerrar() -> void:
	visible = false
	get_tree().paused = false


func _emitir(senal: Signal) -> void:
	visible = false
	get_tree().paused = false
	senal.emit()
