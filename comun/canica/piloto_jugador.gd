class_name PilotoJugador
extends Node

var canica: Canica


func actualizar(_delta: float) -> void:
	canica.entrada_acelerar = Input.get_action_strength("acelerar")
	canica.entrada_frenar = Input.get_action_strength("frenar")
	canica.entrada_lateral = Input.get_axis("izquierda", "derecha")
	canica.entrada_saltar = Input.is_action_pressed("saltar")
	if Input.is_action_just_pressed("habilidad"):
		canica.entrada_item = true
