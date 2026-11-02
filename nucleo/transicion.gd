extends CanvasLayer

const DURACION := 0.25

@onready var cortina: ColorRect = $Cortina

var _en_curso := false


func ir_a(ruta: String) -> void:
	if _en_curso:
		return
	_en_curso = true
	cortina.mouse_filter = Control.MOUSE_FILTER_STOP
	var entrada := create_tween()
	entrada.tween_property(cortina, "modulate:a", 1.0, DURACION)
	await entrada.finished
	get_tree().change_scene_to_file(ruta)
	await get_tree().process_frame
	await get_tree().process_frame
	var salida := create_tween()
	salida.tween_property(cortina, "modulate:a", 0.0, DURACION)
	await salida.finished
	cortina.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_en_curso = false
