extends "res://scripts/Bosses/enemies.gd"

const HUD = preload("res://assets/Level1/bosses/Mordisquitos/Burbujas de diálogo del jefe rata пера.png")
@onready var animated_sprite_2d = $CharacterBody2D/AnimatedSprite2D
@onready var collision_idle = $CharacterBody2D/CollisionShape2D
@onready var collision_walk = $CharacterBody2D/CollisionWalk
@onready var zona_ruido = $CharacterBody2D/ZonaRuido
@onready var cuerpo = $CharacterBody2D

var posicion_original_sprite: Vector2
const OFFSET_CAMINAR_Y = 30.0
const OFFSET_MORDISCO_Y = 0.0

# Variables para investigar ruidos.
const VELOCIDAD_CAMINAR = 150.0
const TIEMPO_INVESTIGACION = 5.0

var posicion_original: Vector2
var posicion_ruido: Vector2
var investigando: bool = false

var atacando := false

# Evita repetir el aviso de distracción fallida.
var aviso_alerta_mostrado: bool = false
# Evita repetir el aviso al ser descubierto.
var aviso_descubierto_mostrado: bool = false

# Posibles estados de comportamiento de Mordisquitos.
enum Estado {
	VIGILANDO,
	YENDO_AL_RUIDO,
	INVESTIGANDO,
	DESCUBIERTO,
	REGRESANDO
}

var estado_actual: Estado = Estado.VIGILANDO

# Tiempo restante de investigación.
var tiempo_investigacion: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready():
	posicion_original = cuerpo.global_position
	posicion_original_sprite = animated_sprite_2d.position
	rellenar_variables()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _physics_process(delta):
	# Comprueba si Michi ya está dentro de la zona de detección.
	if estado_actual in [Estado.YENDO_AL_RUIDO, Estado.INVESTIGANDO]:
		if en_alerta:
			cancelar_investigacion()
	
	match estado_actual:
		
		Estado.VIGILANDO:
			cuerpo.velocity.x = 0.0

			if not atacando:
				detectar_ruido()

		Estado.YENDO_AL_RUIDO:
			if caminar_hacia(posicion_ruido):
				estado_actual = Estado.INVESTIGANDO
				tiempo_investigacion = TIEMPO_INVESTIGACION

				print("[MORDISQUITOS] Investigando la zona")

		Estado.INVESTIGANDO:
			cuerpo.velocity.x = 0.0

			# Descontamos el tiempo de investigación.
			tiempo_investigacion -= delta

			if tiempo_investigacion <= 0.0:
				estado_actual = Estado.REGRESANDO

				print("[MORDISQUITOS] Regresando a su sitio")

		Estado.DESCUBIERTO:
			# Permanece quieto mientras muestra la alerta.
			cuerpo.velocity.x = 0.0

		Estado.REGRESANDO:
			if caminar_hacia(posicion_original):
				estado_actual = Estado.VIGILANDO
				investigando = false

				if en_alerta:
					animated_sprite_2d.play("alert")
				else:
					animated_sprite_2d.play("idle")

				print("[MORDISQUITOS] De nuevo vigilando")

	# Actualizamos la física independientemente del estado.
	if not cuerpo.is_on_floor():
		cuerpo.velocity += cuerpo.get_gravity() * delta

	cuerpo.move_and_slide()

func rellenar_variables():
	regiones = {
		"0": Rect2(0, 0, 779.034, 199.976),
		"1": Rect2(788.0, 12.782, 741.545, 199.976),
		"2": Rect2(24.781, 204.937, 741.545, 209.113),
		"3": Rect2(775.864, 210.604, 741.545, 209.113),
		"4": Rect2(18.924, 414.102, 741.545, 185.95),
		"5": Rect2(785.963, 415.172, 741.545, 185.95),
		"6": Rect2(27.734, 601.186, 741.545, 208.5),
		"7": Rect2(783.064, 602.796, 741.545, 208.5),
		"8": Rect2(18.32, 811.053, 775.637, 208.5),
		"9": Rect2(796.0, 815.0, 726.068, 197.467)
	}

	frases_reposo = [1, 2, 3, 5, 6, 8, 9]
	frases_amenaza = [0, 4, 7]

	super._ready()

func _on_animated_sprite_2d_animation_changed():
	if not is_node_ready():
		return

	# Recuperamos la posición original del sprite.
	animated_sprite_2d.position = posicion_original_sprite

	match animated_sprite_2d.animation:
		"walk_left", "walk_right":
			animated_sprite_2d.position.y += OFFSET_CAMINAR_Y

		"BocadoDer", "BocadoIzq":
			animated_sprite_2d.position.y += OFFSET_MORDISCO_Y

func mostrar_bocadillo():
	if investigando:
		return
	if atacando:
		return
	
	super.mostrar_bocadillo()
	
	if bocadillos.visible:
		animated_sprite_2d.play("talking")

func ocultar_bocadillo():
	super.ocultar_bocadillo()
	if investigando:
		return
	
	if atacando:
		return
	
	if en_alerta:
		animated_sprite_2d.play("alert")
	else:
		animated_sprite_2d.play("idle")

func _on_zona_deteccion_area_entered(area):
	super._on_zona_deteccion_area_entered(area)

	# Si descubre a Michi durante la distracción,
	# cancela la investigación y vuelve a su sitio.
	if estado_actual in [Estado.YENDO_AL_RUIDO, Estado.INVESTIGANDO]:
		cancelar_investigacion()
		return

	if investigando or atacando:
		return

	animated_sprite_2d.play("alert")

func _on_zona_deteccion_area_exited(area):
	super._on_zona_deteccion_area_exited(area)

	if investigando or atacando:
		return

	animated_sprite_2d.play("idle")

func atacar(jugador):
	if investigando:
		return
	if atacando:
		return

	atacando = true

	ocultar_bocadillo()

	if jugador.global_position.x < animated_sprite_2d.global_position.x:
		animated_sprite_2d.play("BocadoIzq")
	else:
		animated_sprite_2d.play("BocadoDer")

	while animated_sprite_2d.frame < 2:
		await animated_sprite_2d.frame_changed

	if is_instance_valid(jugador):
		jugador.recibir_daño("mordisco", animated_sprite_2d.global_position)

	await animated_sprite_2d.animation_finished

	atacando = false

	if en_alerta:
		animated_sprite_2d.play("alert")
	else:
		animated_sprite_2d.play("idle")

# Busca piedras o latas lanzadas que estén en reposo
# dentro de la zona de ruido.
func detectar_ruido():
	for area in zona_ruido.get_overlapping_areas():

		var objeto = area.get_parent()

		# Ignoramos los objetos que no sean lanzables.
		if not objeto is Piedra:
			continue

		# Comprobamos que el objeto ha sido lanzado y está quieto.
		if objeto.piedra_lanzada and objeto.sleeping:

			# Damos el lanzamiento por procesado.
			objeto.piedra_lanzada = false
			print("[DEBUG] Ruido detectado. En alerta: ", en_alerta)

			# Si Mordisquitos está viendo a Michi,
			# no podemos distraerlo.
			if en_alerta:

				if not aviso_alerta_mostrado:
					var mariposa = get_tree().get_first_node_in_group("mariposa")

					if mariposa != null:
						aviso_alerta_mostrado = true
						mariposa.mostrar_aviso("mordisquitos_alerta")

				print("[MORDISQUITOS] Distracción fallida: Michi está a la vista")
				return

			# Si no está en alerta, investiga normalmente.
			reaccionar_ruido(objeto.global_position)
			return

# Inicia la investigación de un ruido.
func reaccionar_ruido(posicion: Vector2):
	if estado_actual != Estado.VIGILANDO or atacando:
		return

	investigando = true
	estado_actual = Estado.YENDO_AL_RUIDO
	posicion_ruido = posicion

	ocultar_bocadillo()

	print("[MORDISQUITOS] Investigando ruido en: ", posicion)
	
# Desplaza a Mordisquitos hacia una posición horizontal.
# Devuelve true cuando llega a su destino.
func caminar_hacia(destino: Vector2) -> bool:
	var distancia = destino.x - cuerpo.global_position.x

	# Comprobamos si ha llegado.
	if absf(distancia) <= 10.0:
		cuerpo.velocity.x = 0.0
		animated_sprite_2d.play("idle")
		return true

	# Determinamos la dirección del movimiento.
	var direccion = signf(distancia)

	cuerpo.velocity.x = direccion * VELOCIDAD_CAMINAR

	if direccion < 0:
		animated_sprite_2d.play("walk_left")
	else:
		animated_sprite_2d.play("walk_right")

	return false

# Cancela la distracción y muestra la advertencia.
func cancelar_investigacion():
	estado_actual = Estado.DESCUBIERTO
	tiempo_investigacion = 0.0
	cuerpo.velocity.x = 0.0

	print("[MORDISQUITOS] ¡He descubierto a Michi!")
	# Avisamos al jugador de por qué ha fallado la distracción.
	if not aviso_descubierto_mostrado:
		var mariposa = get_tree().get_first_node_in_group("mariposa")

		if mariposa != null:
			aviso_descubierto_mostrado = true
			mariposa.mostrar_aviso("mordisquitos_descubierto")

	# Desactivamos temporalmente el bucle de alerta.
	animated_sprite_2d.sprite_frames.set_animation_loop("alert", false)

	# Reproducimos la animación desde el principio.
	animated_sprite_2d.play("alert")
	animated_sprite_2d.set_frame_and_progress(0, 0.0)

	# Esperamos a que termine la animación.
	await animated_sprite_2d.animation_finished

	# Restauramos el bucle original de alerta.
	animated_sprite_2d.sprite_frames.set_animation_loop("alert", true)

	estado_actual = Estado.REGRESANDO

	print("[MORDISQUITOS] Regresando a su sitio")
