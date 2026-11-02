extends Node3D

@export var mostrar_escaparate := true

@onready var plataforma: Node3D = $Plataforma
@onready var canica: Node3D = $Canica


func _ready() -> void:
	if not mostrar_escaparate:
		plataforma.queue_free()
		canica.queue_free()
