extends MeshInstance3D

const TEXTURA_CRISTAL := 3

const ALBEDOS: Array[Texture2D] = [
	null,
	preload("res://assets/texturas/rayas_albedo.png"),
	preload("res://assets/texturas/cuadricula_albedo.png"),
	null,
]

const EMISIONES: Array[Texture2D] = [
	null,
	preload("res://assets/texturas/rayas_emision.png"),
	preload("res://assets/texturas/cuadricula_emision.png"),
	null,
]

const ENERGIA_NEON: Array[float] = [0.35, 1.6, 1.6, 0.8]

@export var seguir_jugador := true

@onready var brillo: OmniLight3D = $Brillo

var material := StandardMaterial3D.new()


func _ready() -> void:
	material_override = material
	if seguir_jugador:
		Juego.apariencia_cambiada.connect(_aplicar_jugador)
		_aplicar_jugador()


func aplicar(color: Color, textura: int, neon: bool) -> void:
	var cristal := textura == TEXTURA_CRISTAL
	material.albedo_texture = ALBEDOS[textura]
	material.emission_texture = EMISIONES[textura]
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA if cristal else BaseMaterial3D.TRANSPARENCY_DISABLED
	material.albedo_color = Color(color, 0.35) if cristal else color
	material.metallic = 0.0 if cristal else 0.3
	material.roughness = 0.03 if cristal else (0.25 if neon else 0.55)
	material.rim_enabled = cristal
	material.rim = 1.0
	material.emission_enabled = neon
	material.emission = color
	material.emission_energy_multiplier = ENERGIA_NEON[textura]
	brillo.visible = neon
	brillo.light_color = color


func _aplicar_jugador() -> void:
	aplicar(Juego.color_canica(), Juego.textura_indice, Juego.neon_activo)
