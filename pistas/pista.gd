class_name Pista
extends Node3D

const ANCHO := 9.0
const BORDE := 0.3
const ALTURA_BORDE := 0.35
const GROSOR := 0.6
const ALTURA_PARED := 2.4
const GROSOR_PARED := 0.7
const RECTA_SALIDA := 34
const COLA_FINAL := 50
const INDICE_SALIDA := 14
const LIMITE_LATERAL := 3.8
const DISTANCIA_SEGURA_HUECO := 30.0
const LARGO_RAMPA := 12

const ESCENAS_OBSTACULOS: Dictionary = {
	"bloque": preload("res://comun/obstaculos/bloque.tscn"),
	"giratorio": preload("res://comun/obstaculos/giratorio.tscn"),
	"movil": preload("res://comun/obstaculos/movil.tscn"),
}
const ESCENA_ESTRELLA := preload("res://comun/items/estrella_cristal.tscn")
const SHADER_PISO := preload("res://comun/escenario/cuadricula_tron.gdshader")
const FUENTE := preload("res://comun/ui/orbitron_negrita.tres")

@export_multiline var trazado := ""
@export_multiline var elementos := ""
@export var color_neon := Color("#00f0ff")
@export var color_meta := Color("#ff2bd6")
@export var altura_inicial := 60.0

var puntos := PackedVector3Array()
var en_pista := PackedByteArray()
var con_pared := PackedByteArray()
var obstaculos: Array[Dictionary] = []
var huecos: Array[Vector2i] = []
var indice_meta := 0
var limites := AABB()

var _posicion := Vector3.ZERO
var _rumbo := 0.0
var _material_piso: ShaderMaterial
var _material_borde: StandardMaterial3D
var _material_pared: StandardMaterial3D
var _material_meta: StandardMaterial3D


func _ready() -> void:
	_crear_materiales()
	_generar_puntos()
	_suavizar_alturas()
	_calcular_limites()
	huecos = _rangos(en_pista, 0)
	_crear_geometria()
	_crear_arco(INDICE_SALIDA, "SALIDA", Color.WHITE)
	_crear_arco(indice_meta, "META", color_meta)
	_crear_elementos()


func punto(indice: float) -> Vector3:
	var i := clampi(int(indice), 0, puntos.size() - 2)
	return puntos[i].lerp(puntos[i + 1], clampf(indice - i, 0.0, 1.0))


func tangente(indice: float) -> Vector3:
	var i := clampi(int(indice), 0, puntos.size() - 2)
	return (puntos[i + 1] - puntos[i]).normalized()


func tangente_horizontal(indice: float) -> Vector3:
	var t := tangente(indice)
	t.y = 0.0
	return t.normalized()


func curvatura(indice: float) -> float:
	var antes := tangente_horizontal(indice - 1.0)
	var despues := tangente_horizontal(indice + 1.0)
	return antes.cross(despues).y * 0.5


func lateral(indice: float) -> Vector3:
	return tangente_horizontal(indice).cross(Vector3.UP).normalized()


func lateral_de(posicion: Vector3, indice: float) -> float:
	return (posicion - punto(indice)).dot(lateral(indice))


func es_pista(indice: int) -> bool:
	return indice >= 0 and indice < en_pista.size() and en_pista[indice] == 1


func indice_cercano(posicion: Vector3, desde: float) -> float:
	var inicio := clampi(int(desde) - 10, 0, puntos.size() - 2)
	var fin := clampi(int(desde) + 30, 0, puntos.size() - 2)
	var mejor := inicio
	var mejor_distancia := INF
	for i in range(inicio, fin + 1):
		var distancia := posicion.distance_squared_to(puntos[i])
		if distancia < mejor_distancia:
			mejor_distancia = distancia
			mejor = i
	var segmento := puntos[mejor + 1] - puntos[mejor]
	var fraccion := clampf((posicion - puntos[mejor]).dot(segmento) / maxf(segmento.length_squared(), 0.0001), 0.0, 1.0)
	return mejor + fraccion


func indice_reaparicion(indice: float) -> int:
	var i := clampi(int(indice) - 3, 3, puntos.size() - 4)
	while i > 3 and not (es_pista(i) and es_pista(i - 3) and es_pista(i + 3) and not _obstaculo_cerca(i) and distancia_hueco(i) > DISTANCIA_SEGURA_HUECO):
		i -= 1
	return i


func obstaculo_adelante(indice: float, rango: float) -> Dictionary:
	for obstaculo in obstaculos:
		var distancia: float = obstaculo.indice - indice
		if distancia > -0.5 and distancia <= rango:
			return obstaculo
	return {}


func distancia_hueco(indice: float) -> float:
	for hueco in huecos:
		if hueco.x >= indice:
			return hueco.x - indice
	return INF


func transformacion(indice: float, desplazamiento: float, altura := 0.0) -> Transform3D:
	var base := Basis.looking_at(tangente_horizontal(indice), Vector3.UP)
	return Transform3D(base, punto(indice) + lateral(indice) * desplazamiento + Vector3.UP * altura)


func _obstaculo_cerca(indice: int) -> bool:
	for obstaculo in obstaculos:
		if absf(obstaculo.indice - indice) < 6.0:
			return true
	return false


func _crear_materiales() -> void:
	_material_piso = ShaderMaterial.new()
	_material_piso.shader = SHADER_PISO
	_material_piso.set_shader_parameter("color_fondo", Color(0.035, 0.04, 0.085))
	_material_piso.set_shader_parameter("color_linea", color_neon)
	_material_piso.set_shader_parameter("tamano_celda", 3.0)
	_material_piso.set_shader_parameter("grosor_pixeles", 1.2)
	_material_piso.set_shader_parameter("intensidad", 0.7)
	_material_borde = StandardMaterial3D.new()
	_material_borde.albedo_color = color_neon
	_material_borde.emission_enabled = true
	_material_borde.emission = color_neon
	_material_borde.emission_energy_multiplier = 3.0
	_material_pared = StandardMaterial3D.new()
	_material_pared.albedo_color = Color(color_neon, 0.16)
	_material_pared.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material_pared.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material_pared.emission_enabled = true
	_material_pared.emission = color_neon
	_material_pared.emission_energy_multiplier = 0.35
	_material_meta = StandardMaterial3D.new()
	_material_meta.albedo_color = color_meta
	_material_meta.emission_enabled = true
	_material_meta.emission = color_meta
	_material_meta.emission_energy_multiplier = 3.0


func _generar_puntos() -> void:
	_posicion = Vector3(0.0, altura_inicial, 0.0)
	_rumbo = 0.0
	puntos.append(_posicion)
	en_pista.append(1)
	con_pared.append(1)
	_avanzar(RECTA_SALIDA, 0.0, 0.0, true, true)
	for linea in trazado.split("\n"):
		var partes := linea.strip_edges().split(" ", false)
		if partes.size() < 3:
			continue
		var pared := partes[partes.size() - 1] == "pared"
		match partes[0]:
			"recta":
				_avanzar(partes[1].to_float(), 0.0, partes[2].to_float(), true, pared)
			"curva":
				var angulo := deg_to_rad(partes[1].to_float())
				_avanzar(partes[2].to_float() * absf(angulo), angulo, partes[3].to_float(), true, true)
			"hueco":
				_avanzar(partes[1].to_float(), 0.0, partes[2].to_float(), false, false)
	indice_meta = puntos.size() - 1
	_avanzar(COLA_FINAL, 0.0, 0.0, true, true)


func _avanzar(largo: float, giro: float, caida: float, pista: bool, pared: bool) -> void:
	var pasos := maxi(1, roundi(largo))
	for i in pasos:
		_rumbo -= giro / pasos
		_posicion += Vector3(sin(_rumbo), 0.0, -cos(_rumbo)) * (largo / pasos)
		_posicion.y += caida / pasos
		puntos.append(_posicion)
		en_pista.append(1 if pista else 0)
		con_pared.append(1 if pista and pared else 0)


func _suavizar_alturas() -> void:
	for rango in _rangos(en_pista, 1):
		var fin := rango.y if rango.y >= puntos.size() - 1 else rango.y - LARGO_RAMPA
		for pasada in 3:
			var copia := puntos.duplicate()
			for i in range(rango.x + 1, fin):
				var suma := 0.0
				var cantidad := 0
				for j in range(maxi(rango.x, i - 5), mini(rango.y + 1, i + 6)):
					suma += copia[j].y
					cantidad += 1
				var punto_suave := puntos[i]
				punto_suave.y = suma / cantidad
				puntos[i] = punto_suave


func _calcular_limites() -> void:
	limites = AABB(puntos[0], Vector3.ZERO)
	for p in puntos:
		limites = limites.expand(p)


func _rangos(valores: PackedByteArray, buscado: int) -> Array[Vector2i]:
	var resultado: Array[Vector2i] = []
	var inicio := -1
	for i in valores.size():
		if valores[i] == buscado and inicio < 0:
			inicio = i
		elif valores[i] != buscado and inicio >= 0:
			resultado.append(Vector2i(inicio, i - 1))
			inicio = -1
	if inicio >= 0:
		resultado.append(Vector2i(inicio, valores.size() - 1))
	return resultado


func _rectangulo(x0: float, y0: float, x1: float, y1: float) -> PackedVector2Array:
	return PackedVector2Array([Vector2(x0, y0), Vector2(x1, y0), Vector2(x1, y1), Vector2(x0, y1)])


func _crear_geometria() -> void:
	var m := ANCHO * 0.5
	var piso := PackedVector2Array([
		Vector2(-m - BORDE, -GROSOR), Vector2(m + BORDE, -GROSOR), Vector2(m + BORDE, ALTURA_BORDE),
		Vector2(m, ALTURA_BORDE), Vector2(m, 0.0), Vector2(-m, 0.0),
		Vector2(-m, ALTURA_BORDE), Vector2(-m - BORDE, ALTURA_BORDE),
	])
	for rango in _rangos(en_pista, 1):
		_extruir(rango, piso, _material_piso, true)
		_extruir(rango, _rectangulo(-m - BORDE, ALTURA_BORDE, -m, ALTURA_BORDE + 0.08), _material_borde, false)
		_extruir(rango, _rectangulo(m, ALTURA_BORDE, m + BORDE, ALTURA_BORDE + 0.08), _material_borde, false)
		_extruir(rango, _rectangulo(-0.5, -GROSOR - 0.06, 0.5, -GROSOR), _material_borde, false)
	for rango in _rangos(con_pared, 1):
		_extruir(rango, _rectangulo(-m - GROSOR_PARED, ALTURA_BORDE, -m - 0.05, ALTURA_PARED), _material_pared, true)
		_extruir(rango, _rectangulo(m + 0.05, ALTURA_BORDE, m + GROSOR_PARED, ALTURA_PARED), _material_pared, true)
		_extruir(rango, _rectangulo(-m - 0.2, ALTURA_PARED, -m - 0.05, ALTURA_PARED + 0.06), _material_borde, false)
		_extruir(rango, _rectangulo(m + 0.05, ALTURA_PARED, m + 0.2, ALTURA_PARED + 0.06), _material_borde, false)


func _extruir(rango: Vector2i, poligono: PackedVector2Array, material: Material, colision: bool) -> void:
	if rango.y - rango.x < 1:
		return
	var curva := Curve3D.new()
	curva.bake_interval = 0.5
	for i in range(rango.x, rango.y + 1):
		curva.add_point(puntos[i])
	var ruta := Path3D.new()
	ruta.curve = curva
	add_child(ruta)
	var forma := CSGPolygon3D.new()
	forma.polygon = poligono
	forma.mode = CSGPolygon3D.MODE_PATH
	forma.path_interval_type = CSGPolygon3D.PATH_INTERVAL_DISTANCE
	forma.path_interval = 1.0
	forma.path_rotation = CSGPolygon3D.PATH_ROTATION_PATH
	forma.path_local = true
	forma.path_continuous_u = true
	forma.path_joined = false
	forma.use_collision = colision
	forma.collision_layer = 1
	forma.collision_mask = 0
	forma.material = material
	forma.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if colision and material == _material_piso else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(forma)
	forma.path_node = forma.get_path_to(ruta)


func _crear_arco(indice: int, texto: String, color: Color) -> void:
	var arco := Node3D.new()
	add_child(arco)
	arco.transform = transformacion(indice, 0.0)
	var material := _material_meta if color == color_meta else _material_borde
	var m := ANCHO * 0.5 + 0.9
	for lado in [-1.0, 1.0]:
		_agregar_caja(arco, Vector3(lado * m, 3.2, 0.0), Vector3(0.45, 6.4, 0.45), material)
	_agregar_caja(arco, Vector3(0.0, 6.4, 0.0), Vector3(m * 2.0 + 0.45, 0.45, 0.45), material)
	_agregar_caja(arco, Vector3(0.0, 0.02, 0.0), Vector3(ANCHO, 0.04, 0.6), material)
	var etiqueta := Label3D.new()
	etiqueta.text = texto
	etiqueta.font = FUENTE
	etiqueta.font_size = 120
	etiqueta.pixel_size = 0.01
	etiqueta.modulate = Color(color.r * 2.0, color.g * 2.0, color.b * 2.0)
	etiqueta.outline_size = 0
	etiqueta.position = Vector3(0.0, 7.4, 0.0)
	arco.add_child(etiqueta)


func _agregar_caja(padre: Node3D, posicion: Vector3, tamano: Vector3, material: Material) -> void:
	var caja := MeshInstance3D.new()
	var malla := BoxMesh.new()
	malla.size = tamano
	malla.material = material
	caja.mesh = malla
	caja.position = posicion
	caja.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	padre.add_child(caja)


func _crear_elementos() -> void:
	var identificador := 0
	for linea in elementos.split("\n"):
		var partes := linea.strip_edges().split(" ", false)
		if partes.size() < 2:
			continue
		var indice := clampf(partes[1].to_float() + RECTA_SALIDA, INDICE_SALIDA + 10, indice_meta - 5)
		var desplazamiento := partes[2].to_float() if partes.size() > 2 else 0.0
		match partes[0]:
			"estrellas":
				for carril in [-3.0, 0.0, 3.0]:
					_colocar_estrella(indice, carril)
			"estrella":
				_colocar_estrella(indice, desplazamiento)
			"bloque", "giratorio", "movil":
				var obstaculo: Node3D = ESCENAS_OBSTACULOS[partes[0]].instantiate()
				obstaculo.transform = transformacion(indice, desplazamiento)
				add_child(obstaculo)
				obstaculos.append({"id": identificador, "tipo": partes[0], "indice": indice, "lateral": desplazamiento})
				identificador += 1
			"torre":
				_crear_torre(indice, desplazamiento)
	obstaculos.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.indice < b.indice)


func _colocar_estrella(indice: float, carril: float) -> void:
	var estrella: Node3D = ESCENA_ESTRELLA.instantiate()
	estrella.transform = transformacion(indice, carril, 1.0)
	add_child(estrella)


func _crear_torre(indice: float, desplazamiento: float) -> void:
	var base := punto(indice) + lateral(indice) * desplazamiento
	var alto := limites.size.y + 80.0
	var torre := MeshInstance3D.new()
	var malla := CylinderMesh.new()
	malla.top_radius = 6.0
	malla.bottom_radius = 6.0
	malla.height = alto
	malla.radial_segments = 8
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.04, 0.045, 0.09)
	material.metallic = 0.6
	material.roughness = 0.35
	malla.material = material
	torre.mesh = malla
	torre.position = Vector3(base.x, limites.position.y - 40.0 + alto * 0.5, base.z)
	add_child(torre)
	var paso := 12.0
	var y := limites.position.y - 30.0
	while y < limites.end.y + 30.0:
		var anillo := MeshInstance3D.new()
		var toro := TorusMesh.new()
		toro.inner_radius = 6.4
		toro.outer_radius = 6.9
		toro.material = _material_meta
		anillo.mesh = toro
		anillo.position = Vector3(base.x, y, base.z)
		anillo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(anillo)
		y += paso
