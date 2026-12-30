extends Node

const FONDO = preload("res://assets/Sounds/BackgroundMusic.mp3")
const AMBIENTES = {
	2: [preload("res://assets/Sounds/Ambiente/agua_alcantarilla.ogg"), -4.0],
	4: [preload("res://assets/Sounds/Ambiente/pajaros_parque.ogg"), -9.0]
}
const SONIDOS = {
	"dano": [preload("res://assets/Sounds/Misi/dano.wav"), -5.0],
	"curacion": [preload("res://assets/Sounds/Misi/curacion.wav"), -4.0],
	"salto": [preload("res://assets/Sounds/Misi/salto.wav"), -7.0],
	"inspeccionar": [preload("res://assets/Sounds/Misi/inspeccionar.wav"), -4.0],
	"golpear": [preload("res://assets/Sounds/Misi/golpear.wav"), -2.0],
	"maullido": [preload("res://assets/Sounds/Misi/maullido.wav"), -6.0],
	"ladridos": [preload("res://assets/Sounds/Enemigos/ladridos.wav"), -5.0]
}
var musica := AudioStreamPlayer.new()
var ambiente := AudioStreamPlayer.new()
var efectos := {}
var ultimo_maullido := -1

func _ready():
	process_mode=Node.PROCESS_MODE_PAUSABLE
	musica.name="Musica"
	musica.stream=FONDO.duplicate()
	musica.stream.loop=true
	musica.bus="Musica"
	musica.volume_db=-16
	add_child(musica)
	ambiente.name="Ambiente"
	ambiente.bus="Efectos"
	add_child(ambiente)
	for clave in SONIDOS:
		var canal=AudioStreamPlayer.new()
		canal.name=clave
		canal.stream=SONIDOS[clave][0]
		canal.volume_db=SONIDOS[clave][1]
		canal.bus="Efectos"
		add_child(canal)
		efectos[clave]=canal

func mapa(numero:int):
	ambiente.stop()
	for canal in efectos.values(): canal.stop()
	if numero==0:
		musica.stop()
		return
	if not musica.playing: musica.play()
	if AMBIENTES.has(numero):
		ambiente.stream=AMBIENTES[numero][0]
		ambiente.volume_db=AMBIENTES[numero][1]
		ambiente.play()

func sonar(clave:String):
	# Maullar también usa la tecla de inspección. Evitar que suenen ambas acciones.
	if clave=="maullido":
		ultimo_maullido=Engine.get_physics_frames()
		efectos.inspeccionar.stop()
	elif clave=="inspeccionar" and ultimo_maullido==Engine.get_physics_frames():
		return
	efectos[clave].play()

