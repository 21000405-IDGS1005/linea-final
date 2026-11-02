class_name TarjetaNivel
extends Button

@onready var numero: Label = %Numero
@onready var nombre: Label = %Nombre
@onready var estado: Label = %Estado


func configurar(indice: int, titulo: String, detalle: String, bloqueada: bool) -> void:
	numero.text = "%02d" % (indice + 1)
	nombre.text = titulo
	estado.text = detalle
	disabled = bloqueada
	focus_mode = Control.FOCUS_NONE if bloqueada else Control.FOCUS_ALL
	modulate.a = 0.45 if bloqueada else 1.0


func actualizar_estado(detalle: String) -> void:
	estado.text = detalle
