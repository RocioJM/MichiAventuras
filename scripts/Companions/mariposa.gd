extends Node2D

@onready var texto_bocadillos = $CanvasLayer/VentanaAviso/Bocadillos/TextoBocadillos
@onready var animated_sprite_2d = $CanvasLayer/VentanaAviso/AnimatedSprite2D
@onready var ventana_aviso = $CanvasLayer/VentanaAviso
@onready var bocadillos = $CanvasLayer/VentanaAviso/Bocadillos

var mostrando_aviso: bool = false
var avisos_pendientes: Array[String] = []

var frases = {
	"inventario" = "Parece que tienes el inventario lleno.",
	"mordisquitos" = "¡Cuidado, Michi! Prueba a lanzarle algo para despistarlo.",
	"caida" = "¡Cuidado, Michi! Si caes desde demasiado alto, podrías hacerte daño.",
	"mordisco" = "¡Auch! ¡Menudos dientes! No te acerques tanto.",
	"vida_baja" = "¡Michi, estás muy débil! Busca un lugar donde descansar o algo de comer.",
	"vida_agotada" = "¡Ánimo, Michi! ¡Todavía nos queda mucho por descubrir!",
	"refugio_cerrado" = "Necesitas una llave para acceder a este refugio.",
	"mordisquitos_alerta" = "¡Michi! Mientras Mordisquitos te esté viendo, no podrás distraerlo. Aléjate un poco e inténtalo de nuevo.",
	"mordisquitos_descubierto" = "¡Oh, no! Mordisquitos te ha descubierto. Intenta lanzar el objeto lejos de ti para que vaya en la dirección contraria.",
}

# Duración habitual de los avisos.
const DURACION_AVISO = 3.0

# Duraciones especiales para mensajes más largos.
const DURACIONES_ESPECIALES = {
	"mordisquitos_alerta": 7.0,
	"mordisquitos_descubierto": 8.0
}

func _ready():
	ventana_aviso.hide()
	bocadillos.hide()

	var ancho_nube = bocadillos.get_rect().size.x
	var alto_nube = bocadillos.get_rect().size.y

	texto_bocadillos.size = Vector2(ancho_nube * 0.7, alto_nube * 0.6)
	texto_bocadillos.position = -texto_bocadillos.size / 2.0  
	texto_bocadillos.position.x = texto_bocadillos.position.x + 10
	texto_bocadillos.position.y = texto_bocadillos.position.y + 10


func mostrar_aviso(tipo_aviso: String):
	print("[MARIPOSA] Solicitud de aviso: ", tipo_aviso)
	if not frases.has(tipo_aviso):
		return

	if mostrando_aviso:
		if not avisos_pendientes.has(tipo_aviso):
			avisos_pendientes.append(tipo_aviso)
		return

	mostrando_aviso = true

	texto_bocadillos.text = frases[tipo_aviso]
	print("[MARIPOSA] ", frases[tipo_aviso])

	ventana_aviso.show()
	animated_sprite_2d.show()
	bocadillos.hide()

	# Aparece la mariposa.
	animated_sprite_2d.play("aparecer")
	await animated_sprite_2d.animation_finished

	# Muestra el mensaje y habla.
	bocadillos.show()
	animated_sprite_2d.play("talking")
	await animated_sprite_2d.animation_finished

	# Revolotea mientras leemos el mensaje.
	animated_sprite_2d.play("idle")

	# Obtenemos la duración personalizada del aviso.
	# Si no tiene una duración especial, usamos la habitual.
	var duracion: float = DURACIONES_ESPECIALES.get(tipo_aviso, DURACION_AVISO)

	await get_tree().create_timer(duracion).timeout

	# Oculta el mensaje y desaparece.
	bocadillos.hide()
	animated_sprite_2d.play("desaparecer")
	await animated_sprite_2d.animation_finished

	ventana_aviso.hide()
	mostrando_aviso = false
	
	if not avisos_pendientes.is_empty():
		var siguiente_aviso = avisos_pendientes.pop_front()
		mostrar_aviso(siguiente_aviso)
