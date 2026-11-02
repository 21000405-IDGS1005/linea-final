class_name Canica
extends RigidBody3D

signal vidas_cambiadas(vidas: int)
signal item_cambiado(tipo: Items.Tipo, usos: int)
signal item_usado(canica: Canica, tipo: Items.Tipo)
signal danada(canica: Canica)
signal fue_eliminada(canica: Canica)
signal llego(canica: Canica)

const RADIO := 0.5
const ALTURA_CAIDA := 9.0
const DISTANCIA_CAIDA := 30.0
const INVULNERABILIDAD := 2.0
const ALTURA_SOBRE_OBSTACULO := 1.1
const TIEMPO_ATASCO := 3.0
const ASISTENCIA_CURVA := 0.85

@export var velocidad_minima := 9.0
@export var velocidad_crucero := 16.0
@export var velocidad_maxima := 24.0
@export var fuerza_lateral := 26.0
@export var amortiguacion_lateral := 2.6
@export var impulso_salto := 8.2

@onready var modelo: MeshInstance3D = $Modelo
@onready var particulas_boost: CPUParticles3D = $ParticulasBoost
@onready var particulas_lento: CPUParticles3D = $ParticulasLento

var nombre := ""
var color := Color.WHITE
var textura := 0
var neon := true
var es_jugador := false
var pista: Pista
var piloto: Node
var factor_velocidad := 1.0

var indice := 0.0
var indice_seguro := 0
var posicion := 0
var vidas := Juego.VIDAS_INICIALES
var item: Items.Tipo = Items.Tipo.NINGUNO
var usos := 0
var en_suelo := false
var terminada := false
var esta_eliminada := false
var en_avance := false
var tiempo_llegada := -1.0
var tiempo_boost := 0.0
var tiempo_lento := 0.0
var tiempo_invulnerable := 0.0

var entrada_acelerar := 0.0
var entrada_frenar := 0.0
var entrada_lateral := 0.0
var entrada_saltar := false
var entrada_item := false

var _enfriamiento_salto := 0.0
var _indice_control := 0.0
var _tiempo_sin_avance := 0.0


func configurar(nombre_canica: String, color_canica: Color, textura_canica: int, neon_canica: bool, jugador: bool) -> void:
	nombre = nombre_canica
	color = color_canica
	textura = textura_canica
	neon = neon_canica
	es_jugador = jugador


func _ready() -> void:
	modelo.aplicar(color, textura, neon)
	particulas_boost.color = Color(color, 1.0).lightened(0.2)
	body_entered.connect(_al_chocar)


func _physics_process(delta: float) -> void:
	if esta_eliminada or freeze:
		return
	indice = pista.indice_cercano(global_position, indice)
	_detectar_suelo()
	if en_suelo and pista.es_pista(int(indice)):
		indice_seguro = int(indice)
	if piloto and not terminada:
		piloto.actualizar(delta)
	_mover(delta)
	if entrada_item and item != Items.Tipo.NINGUNO and not terminada and not en_avance:
		_usar_item()
	entrada_item = false
	_actualizar_estados(delta)
	_revisar_caida()
	_revisar_atasco(delta)
	if not terminada and not esta_eliminada and indice >= pista.indice_meta:
		terminada = true
		llego.emit(self)


func puede_recibir_item() -> bool:
	return item == Items.Tipo.NINGUNO and not esta_eliminada and not terminada


func recibir_item(tipo: Items.Tipo) -> void:
	item = tipo
	usos = Items.usos(tipo)
	item_cambiado.emit(item, usos)
	if es_jugador:
		Sonido.efecto("item")


func recibir_dano(origen: Vector3) -> void:
	if tiempo_invulnerable > 0.0 or esta_eliminada or terminada or en_avance:
		return
	var atras := -pista.tangente(indice)
	var lado := signf(pista.lateral_de(global_position, indice) - pista.lateral_de(origen, indice))
	apply_central_impulse((atras * 2.0 + pista.lateral(indice) * lado * 0.8 + Vector3.UP * 2.0) * mass)
	tiempo_lento = maxf(tiempo_lento, 0.6)
	Sonido.efecto("golpe", randf_range(0.9, 1.1), 0.0 if es_jugador else -10.0)
	_perder_vida()
	tiempo_invulnerable = INVULNERABILIDAD


func ralentizar(duracion: float) -> void:
	if esta_eliminada or terminada:
		return
	if tiempo_lento <= 0.0:
		Sonido.efecto("lento", 1.0, 0.0 if es_jugador else -12.0)
	tiempo_lento = maxf(tiempo_lento, duracion)


func activar_boost(duracion: float) -> void:
	tiempo_boost = duracion


func sumar_vida() -> void:
	vidas = mini(vidas + 1, Juego.VIDAS_MAXIMAS)
	vidas_cambiadas.emit(vidas)


func iniciar_avance() -> void:
	en_avance = true


func terminar_avance(destino: float) -> void:
	en_avance = false
	if esta_eliminada:
		return
	_teletransportar(destino, maxf(linear_velocity.dot(pista.tangente(indice)), velocidad_crucero))
	tiempo_invulnerable = maxf(tiempo_invulnerable, 0.6)


func velocidad_kmh() -> float:
	return linear_velocity.length() * 3.6


func _mover(delta: float) -> void:
	var adelante := pista.tangente(indice)
	var derecha := pista.lateral(indice)
	var velocidad := linear_velocity
	var avance := velocidad.dot(adelante)
	var multiplicador := factor_velocidad
	if tiempo_boost > 0.0:
		multiplicador *= 1.5
	if tiempo_lento > 0.0:
		multiplicador *= 0.5
	var objetivo := lerpf(velocidad_crucero, velocidad_maxima, entrada_acelerar)
	objetivo = lerpf(objetivo, velocidad_minima, entrada_frenar) * multiplicador
	if terminada:
		objetivo = 0.0
	var control := 1.0 if en_suelo else 0.3
	if not en_suelo and not pista.es_pista(int(indice) + 1) and avance < velocidad_crucero:
		linear_velocity += adelante * (velocidad_crucero - avance)
	var empuje := clampf((objetivo - avance) * 3.0, -20.0, 32.0 if tiempo_boost > 0.0 else 22.0)
	apply_central_force(adelante * empuje * mass * control)
	if en_suelo:
		apply_central_force(-derecha * avance * avance * pista.curvatura(indice) * ASISTENCIA_CURVA * mass)
	var lateral := velocidad.dot(derecha)
	var direccion := 0.0 if terminada else entrada_lateral
	apply_central_force(derecha * (direccion * fuerza_lateral - lateral * amortiguacion_lateral) * mass * control)
	_enfriamiento_salto -= delta
	if entrada_saltar and en_suelo and _enfriamiento_salto <= 0.0 and not terminada:
		apply_central_impulse(Vector3.UP * impulso_salto * mass)
		_enfriamiento_salto = 0.35
		Sonido.efecto("salto", randf_range(0.95, 1.05), 0.0 if es_jugador else -14.0)


func _detectar_suelo() -> void:
	var consulta := PhysicsRayQueryParameters3D.create(global_position, global_position + Vector3.DOWN * (RADIO + 0.25), 1 | 4)
	consulta.exclude = [get_rid()]
	en_suelo = not get_world_3d().direct_space_state.intersect_ray(consulta).is_empty()


func _revisar_caida() -> void:
	var referencia := pista.punto(indice)
	if global_position.y < referencia.y - ALTURA_CAIDA or global_position.distance_to(referencia) > DISTANCIA_CAIDA:
		Sonido.efecto("caida", 1.0, 0.0 if es_jugador else -12.0)
		_perder_vida()
		if not esta_eliminada:
			_teletransportar(pista.indice_reaparicion(indice_seguro), velocidad_crucero)
			tiempo_invulnerable = 2.0


func _revisar_atasco(delta: float) -> void:
	if terminada or en_avance:
		return
	if indice > _indice_control + 1.0:
		_indice_control = indice
		_tiempo_sin_avance = 0.0
		return
	_tiempo_sin_avance += delta
	if _tiempo_sin_avance > TIEMPO_ATASCO:
		_teletransportar(pista.indice_reaparicion(indice_seguro), velocidad_crucero)
		tiempo_invulnerable = maxf(tiempo_invulnerable, 1.5)
		_indice_control = indice
		_tiempo_sin_avance = 0.0


func _actualizar_estados(delta: float) -> void:
	tiempo_boost = maxf(tiempo_boost - delta, 0.0)
	tiempo_lento = maxf(tiempo_lento - delta, 0.0)
	tiempo_invulnerable = maxf(tiempo_invulnerable - delta, 0.0)
	particulas_boost.emitting = tiempo_boost > 0.0
	particulas_lento.emitting = tiempo_lento > 0.0
	modelo.visible = not en_avance and (tiempo_invulnerable <= 0.0 or fmod(tiempo_invulnerable, 0.2) > 0.1)


func _teletransportar(destino: float, rapidez: float) -> void:
	global_position = pista.punto(destino) + Vector3.UP * (RADIO + 0.3)
	linear_velocity = pista.tangente(destino) * rapidez
	angular_velocity = Vector3.ZERO
	indice = destino
	indice_seguro = int(destino)
	_indice_control = destino
	_tiempo_sin_avance = 0.0
	reset_physics_interpolation()


func _usar_item() -> void:
	var tipo := item
	usos -= 1
	if usos <= 0:
		item = Items.Tipo.NINGUNO
	item_cambiado.emit(item, usos)
	item_usado.emit(self, tipo)


func _perder_vida() -> void:
	vidas -= 1
	vidas_cambiadas.emit(vidas)
	danada.emit(self)
	if vidas <= 0:
		_eliminar()


func _eliminar() -> void:
	esta_eliminada = true
	item = Items.Tipo.NINGUNO
	set_deferred("freeze", true)
	collision_layer = 0
	collision_mask = 0
	visible = false
	fue_eliminada.emit(self)


func _al_chocar(cuerpo: Node) -> void:
	if not cuerpo.is_in_group("obstaculo"):
		return
	var base := (cuerpo as Node3D).global_position
	if global_position.y - base.y > ALTURA_SOBRE_OBSTACULO:
		return
	recibir_dano(base)
