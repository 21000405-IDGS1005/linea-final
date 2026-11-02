extends Control

var marcadores: Array[Dictionary] = []


func actualizar(datos: Array[Dictionary]) -> void:
	marcadores = datos
	queue_redraw()


func _draw() -> void:
	var y := size.y * 0.5
	draw_line(Vector2(0, y), Vector2(size.x, y), Color(1, 1, 1, 0.18), 3.0, true)
	draw_circle(Vector2(size.x, y), 6.0, Color(1, 0.17, 0.84, 1))
	for marcador in marcadores:
		if marcador.eliminada:
			continue
		var x: float = clampf(marcador.fraccion, 0.0, 1.0) * size.x
		var radio := 11.0 if marcador.jugador else 7.0
		if marcador.jugador:
			draw_circle(Vector2(x, y), radio + 4.0, Color(1, 1, 1, 0.9))
		draw_circle(Vector2(x, y), radio, marcador.color)
