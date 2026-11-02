extends Node3D

@export var cantidad := 30
@export var radio_minimo := 170.0
@export var radio_maximo := 260.0
@export var altura_minima := 35.0
@export var altura_maxima := 110.0
@export var altura_base := -28.0
@export var semilla := 7
@export var material: Material


func _ready() -> void:
	var aleatorio := RandomNumberGenerator.new()
	aleatorio.seed = semilla
	for i in cantidad:
		var malla := CylinderMesh.new()
		malla.top_radius = 0.0
		malla.bottom_radius = aleatorio.randf_range(30.0, 60.0)
		malla.height = aleatorio.randf_range(altura_minima, altura_maxima)
		malla.radial_segments = aleatorio.randi_range(4, 7)
		malla.rings = 1
		malla.cap_bottom = false
		var montana := MeshInstance3D.new()
		montana.mesh = malla
		montana.material_override = material
		montana.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var angulo := TAU * i / cantidad + aleatorio.randf_range(-0.08, 0.08)
		var radio := aleatorio.randf_range(radio_minimo, radio_maximo)
		montana.position = Vector3(cos(angulo) * radio, altura_base + malla.height * 0.5, sin(angulo) * radio)
		montana.rotation.y = aleatorio.randf() * TAU
		add_child(montana)
