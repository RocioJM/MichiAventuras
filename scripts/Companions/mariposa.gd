extends Node2D

@onready var texto_bocadillos = $CanvasLayer/VentanaAviso/Bocadillos/TextoBocadillos
@onready var animated_sprite_2d = $CanvasLayer/VentanaAviso/AnimatedSprite2D
@onready var ventana_aviso = $CanvasLayer/VentanaAviso
@onready var bocadillos = $CanvasLayer/VentanaAviso/Bocadillos

var lectura := 0.0
var mostrando_aviso: bool = false
var avisos_pendientes: Array[String] = []

var frases = {
	"impulso" = "¡Pisa los neumáticos o el muelle para impulsarte!",
	"torre" = "¡Súbete a la viga y salta a la torre de la derecha! Allí está el aceite para Rufus.",
	"aceitera" = "¡Ya tienes aceite! Cuando Rufus se distraiga, pulsa E junto a los engranajes.",
	"cebo" = "¡Distrae a Rufus con el hueso! Pulsa I y haz clic en el hueso.",
	"apuntar" = "Apunta al suelo lejos de los engranajes y haz clic para lanzar. Esc cancela.",
	"tornillos" = "¡Tres tornillos te curan hasta 30 de vida! Si estás al máximo, guardo la cura.",
	"curacion" = "¡Tres tornillos! Has recuperado vida.",
	"reserva" = "¡Tres tornillos! Te curaré tras el próximo golpe.",
	"desguace_lleno" = "¡Mochila llena! Pulsa I y suelta algo con el clic derecho. El objeto seguirá aquí.",
	"ruido" = "La lata también lo distrae. Lánzala y camina sin correr.",
	"fuera" = "Rufus está lejos. Recoge el objeto con E y lánzalo cerca de él.",
	"engranajes" = "¡Ahora, Misi! Acércate a los engranajes sin hacer ruido.",
	"engrasar" = "¡Pulsa E para engrasar el mecanismo y liberar a Rufus!",
	"falta_aceite" = "¡Necesitas la aceitera de la torre para liberar a Rufus!",
	"libre" = "¡Lo conseguimos! ¡Rufus está libre!",
	"aceite_uso" = "Guarda la aceitera con Esc. Pulsa E junto al mecanismo cuando Rufus se distraiga.",
	"inventario" = "Parece que tienes el inventario lleno.",
	"mordisquitos" = "¡Cuidado, Misi! Prueba a lanzarle algo para despistarlo.",
	"caida" = "¡Cuidado, Misi! Si caes desde demasiado alto, podrías hacerte daño.",
	"mordisco" = "¡Auch! ¡Menudos dientes! No te acerques tanto.",
	"vida_baja" = "¡Misi, estás muy débil! Busca un lugar donde descansar o algo de comer.",
	"vida_agotada" = "¡Ánimo, Misi! ¡Todavía nos queda mucho por descubrir!",
	"refugio_cerrado" = "Necesitas una llave para acceder a este refugio.",
	"mordisquitos_alerta" = "¡Misi! Mientras Mordisquitos te esté viendo, no podrás distraerlo. Aléjate un poco e inténtalo de nuevo.",
	"mordisquitos_descubierto" = "¡Oh, no! Mordisquitos te ha descubierto. Intenta lanzar el objeto lejos de ti para que vaya en la dirección contraria.",
}

# Duración habitual de los avisos.
const DURACION_AVISO = 3.0

# Duraciones especiales para mensajes más largos.
const DURACIONES_ESPECIALES = {
	"impulso": 4.5, "torre": 5.0, "aceitera": 4.5, "cebo": 5.0, "apuntar": 4.0,
	"tornillos": 5.0, "desguace_lleno": 5.0, "aceite_uso": 5.0,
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


# Las pistas de zona caducan al cambiar de objetivo.
func pista_actual(clave: String):
	if not frases.has(clave): return
	avisos_pendientes.clear()
	if mostrando_aviso and animated_sprite_2d.animation != &"desaparecer":
		texto_bocadillos.text = Progreso.texto_movil(frases[clave])
		lectura = DURACIONES_ESPECIALES.get(clave, DURACION_AVISO)
	else:
		mostrar_aviso(clave)

func mostrar_aviso(tipo_aviso: String):
	print("[MARIPOSA] Solicitud de aviso: ", tipo_aviso)
	if not frases.has(tipo_aviso):
		return

	if mostrando_aviso:
		if not avisos_pendientes.has(tipo_aviso):
			avisos_pendientes.append(tipo_aviso)
		return

	mostrando_aviso = true
	lectura = DURACIONES_ESPECIALES.get(tipo_aviso, DURACION_AVISO)

	texto_bocadillos.text = Progreso.texto_movil(frases[tipo_aviso])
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

	while lectura > 0.0:
		await get_tree().process_frame
		if not is_inside_tree(): return
		if not get_tree().paused:
			lectura -= get_process_delta_time()

	# Oculta el mensaje y desaparece.
	bocadillos.hide()
	animated_sprite_2d.play("desaparecer")
	await animated_sprite_2d.animation_finished

	ventana_aviso.hide()
	mostrando_aviso = false
	
	if not avisos_pendientes.is_empty():
		var siguiente_aviso = avisos_pendientes.pop_front()
		mostrar_aviso(siguiente_aviso)
