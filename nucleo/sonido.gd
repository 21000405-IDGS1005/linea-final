extends Node

const VOCES := 12

const EFECTOS: Dictionary = {
	"salto": preload("res://assets/sonidos/salto.wav"),
	"item": preload("res://assets/sonidos/item.wav"),
	"golpe": preload("res://assets/sonidos/golpe.wav"),
	"boost": preload("res://assets/sonidos/boost.wav"),
	"caida": preload("res://assets/sonidos/caida.wav"),
	"cuenta": preload("res://assets/sonidos/cuenta.wav"),
	"ya": preload("res://assets/sonidos/ya.wav"),
	"meta": preload("res://assets/sonidos/meta.wav"),
	"disparo": preload("res://assets/sonidos/disparo.wav"),
	"haz": preload("res://assets/sonidos/haz.wav"),
	"eliminado": preload("res://assets/sonidos/eliminado.wav"),
	"lento": preload("res://assets/sonidos/lento.wav"),
	"avance": preload("res://assets/sonidos/avance.wav"),
	"clic": preload("res://assets/sonidos/clic.wav"),
	"vida": preload("res://assets/sonidos/vida.wav"),
}

const MUSICA: AudioStreamWAV = preload("res://assets/sonidos/musica.wav")

var _voces: Array[AudioStreamPlayer] = []
var _siguiente := 0
var _musica := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in VOCES:
		var voz := AudioStreamPlayer.new()
		voz.bus = &"Efectos"
		add_child(voz)
		_voces.append(voz)
	var musica: AudioStreamWAV = MUSICA
	musica.loop_mode = AudioStreamWAV.LOOP_FORWARD
	musica.loop_begin = 0
	musica.loop_end = int(musica.get_length() * musica.mix_rate)
	_musica.stream = musica
	_musica.bus = &"Musica"
	add_child(_musica)
	_musica.play()
	Juego.aplicar_volumenes()


func efecto(nombre: String, tono := 1.0, volumen_db := 0.0) -> void:
	if not EFECTOS.has(nombre):
		return
	var voz := _voces[_siguiente]
	_siguiente = (_siguiente + 1) % VOCES
	voz.stream = EFECTOS[nombre]
	voz.pitch_scale = tono
	voz.volume_db = volumen_db
	voz.play()
