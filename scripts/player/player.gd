extends CharacterBody2D

signal objeto_lanzado(proyectil: RigidBody2D)
signal energia_cambiada(valor: float)
signal vida_cambiada(valor: float)

const HUD = preload("res://assets/Level1/inventario/Tira de iconos pixel art de objetos.png")

@export var piedra_scene: PackedScene
@export var collectible_scene: PackedScene
@export var zona_descanso_scene: PackedScene

@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var collision_shape_2d = $CollisionShape2D
@onready var panel_inventario = $Panel_Inventario
@onready var punto_equipamiento = $PuntoEquipamiento
@onready var spr_objeto_equipado = $PuntoEquipamiento/SprObjetoEquipado
@onready var linea_apuntado = $LineaApuntado
@onready var mira = $LineaApuntado/Mira
@onready var posicion_inicial: Vector2 = global_position

var reapareciendo: bool = false
var descansando: bool = false

const SPEED = 300.0
const SPEED_RUN = 400.0
var corriendo := false
const JUMP_VELOCITY = -400.0
const CLIMB_SPEED = 120.0
var en_escalera := false

var inventario: Array[String] = []
var objetos_sueltos = {
	"llave": Rect2(94.0, 203.649, 358.82, 357.351),
	"manzana": Rect2(506.0, 194.5, 337.0, 358.5),
	"piedra": Rect2(905.0, 248.5, 328.0, 289.5),
	"lata": Rect2(1299.0, 223.5, 328.0, 324.5),
	"raspa": Rect2(1669.0, 216.5, 417.0, 312.5)
}

#Variables para la energia
const MAX_ENERGIA = 100.0
const CONSUMO_ENERGIA = 10.0
const RECUPERACION_ENERGIA = 5.0
var energia: float = MAX_ENERGIA
var agotado := false
const MIN_ENERGIA_RUN = 20.0

#Variables para la vida
const MAX_VIDA = 100.0
const CURACION_MANZANA = 30.0
var vida: float = MAX_VIDA
var daños = {
	"caida" = 25,
	"mordisco" = 20,
	"peligroEscenario" = 15
}
const UMBRAL_VIDA_BAJA = 25.0
var aviso_vida_baja_mostrado: bool = false

# Variables para las caídas
var altura_inicio_caida: float = 0.0
var cayendo: bool = false
var contador_caidas_aviso: int = 0
const FRECUENCIA_AVISO_CAIDA = 50
const ALTURA_AVISO = 200.0
const ALTURA_DAÑO = 320.0

var objeto_equipado: String = ""
var indice_equipado: int = -1
var equipando: bool = false

#Variables para el lanzamiento de la piedra
const TIEMPO_LANZAMIENTO = 0.8
const PUNTOS_TRAYECTORIA = 30

# Variables para el empujón al recibir daño.
const FUERZA_KNOCKBACK_X = 450.0
const FUERZA_KNOCKBACK_Y = -200.0
const DURACION_KNOCKBACK = 0.25
var tiempo_knockback: float = 0.0

# Invulnerabilidad
var invulnerable: bool = false
const TIEMPO_INVULNERABILIDAD = 2.0

var aviso_mordisco_mostrado: bool = false

var interactuando: bool = false

func _ready():
	panel_inventario.objeto_seleccionado.connect(_on_objeto_seleccionado)
	panel_inventario.objeto_soltado.connect(soltar_objeto)
	animated_sprite_2d.animation_finished.connect(_on_animation_finished)
	spr_objeto_equipado.texture = spr_objeto_equipado.texture.duplicate()
	

func _physics_process(delta):
	if interactuando:
		# Impedimos el movimiento horizontal.
		velocity.x = 0.0

		# Permitimos que Michi aterrice.
		if not is_on_floor():
			velocity += get_gravity() * delta
		else:
			velocity.y = 0.0

		move_and_slide()
		return
	
	if descansando:
		velocity = Vector2.ZERO
		return
	
	if reapareciendo:
		velocity = Vector2.ZERO
		return
	
	# Gestionamos el empujón antes del movimiento habitual.
	if tiempo_knockback > 0.0:
		tiempo_knockback -= delta

		velocity += get_gravity() * delta

		move_and_slide()
		return
	
	if objeto_equipado != "":
		velocity.x = 0.0
		corriendo = false

		if not is_on_floor():
			velocity += get_gravity() * delta

		actualizar_energia(delta)
		update_animations()
		move_and_slide()
		controlar_caida()
		return
	
	if en_escalera:
		var direccion_vertical := Input.get_axis("up", "down")
		velocity.x = 0.0
		velocity.y = direccion_vertical * CLIMB_SPEED
	else:# Add the gravity.
		if not is_on_floor():
			velocity += get_gravity() * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY
		Progreso.audio_juego.sonar("salto")

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction = Input.get_axis("left", "right")

	corriendo = Input.is_action_pressed("correr") and direction != 0 and not agotado and energia > 0 and not en_escalera
	if direction:
		if corriendo:
			velocity.x = direction * SPEED_RUN
		else:
			velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	actualizar_energia(delta)
	update_animations()
	move_and_slide()
	controlar_caida()
	
func update_animations():
	var animacion_actual = animated_sprite_2d.animation

	# Si Michi se está equipando o consumiendo un objeto,
	# esperamos a que termine antes de permitir otras acciones.
	if equipando:
		return

	# Permite cancelar un objeto equipado pulsando Escape.
	if objeto_equipado != "" and Input.is_action_just_pressed("ui_cancel"):
		desequipar_objeto()
		return

	# Si tiene un objeto equipado, mira hacia el ratón.
	if objeto_equipado != "":
		EquipadoAnimation()
		return

	if animated_sprite_2d.is_playing() and animacion_actual in [&"golpear", &"inspeccionar"]:
		return

	if Input.is_action_just_pressed("golpear"):
		GolpearAnimation()
		return

	if Input.is_action_just_pressed("inspeccionar"):
		InspeccionarAnimation()
		return

	toggle_inventory()
	BasicsMovementsAnimation()


func InspeccionarAnimation():
	if Input.is_action_just_pressed("inspeccionar"):
		animated_sprite_2d.play("inspeccionar")
		Progreso.audio_juego.sonar("inspeccionar")

		for area: Area2D in $HurtBox.get_overlapping_areas():
			var hurtbox: Node = area.get_parent()

			# Pasadizos
			if area.is_in_group("pasadizos"):
				area.interactuar(self)
				return

			# Refugios
			if area.is_in_group("refugios"):
				area.interactuar(self)
				return

			# Contenedores
			if hurtbox.is_in_group("contenedores") and hurtbox.has_method("toggle_ver_contenido"):
				hurtbox.call("toggle_ver_contenido")

			# Objetos recogibles
			elif hurtbox.is_in_group("collectibles") and hurtbox.has_method("recoger"):
				hurtbox.call("recoger")
		return

func GolpearAnimation():
	if Input.is_action_just_pressed("golpear"):
		animated_sprite_2d.play("golpear")
		Progreso.audio_juego.sonar("golpear")
		for area: Area2D in $HurtBox.get_overlapping_areas():
			var caja: Node = area.get_parent()

			if caja.is_in_group("cajas") and caja.has_method("romper"):
				caja.call("romper")
		return

func BasicsMovementsAnimation():
	if is_on_floor() and not en_escalera:
		if velocity.x != 0:
			if velocity.x < 0:
				if corriendo:
					animated_sprite_2d.play("run_left")
				else:
					animated_sprite_2d.play("walk_left")
			else:
				if corriendo:
					animated_sprite_2d.play("run_right")
				else:
					animated_sprite_2d.play("walk_right")
		else:
			animated_sprite_2d.play("idle_down")
	else:
		if en_escalera:
			if velocity.y > 0:
				animated_sprite_2d.play("walk_down")
			else:
				animated_sprite_2d.play("walk_up")
		else:
			if velocity.x != 0:
				if velocity.x < 0:
					animated_sprite_2d.play("jump_left")
				else:
					animated_sprite_2d.play("jump_right")

func _on_hurt_box_area_entered(area: Area2D):
	if area.is_in_group("escaleras"):
		var forma := area.get_node("CollisionShape2D") as CollisionShape2D
		en_escalera = true
		velocity = Vector2.ZERO
		self.global_position.x = forma.global_position.x

func _on_hurt_box_area_exited(area):
	if area.is_in_group("escaleras"):
		en_escalera = false

func toggle_inventory():
	if Input.is_action_just_pressed("inventario"):
		panel_inventario.visible = not panel_inventario.visible
		panel_inventario.inventario = inventario
		panel_inventario.actualizar_inventario()
		panel_inventario.tipo = panel_inventario.TipoInventario.Jugador


func actualizar_energia(delta):
	if corriendo and is_on_floor() and not en_escalera:
		energia -= CONSUMO_ENERGIA * delta
	else:
		energia += RECUPERACION_ENERGIA * delta

	energia = clampf(energia, 0.0, MAX_ENERGIA)

	if energia <= 0:
		agotado = true
	elif energia >= MIN_ENERGIA_RUN:
		agotado = false
	
	energia_cambiada.emit(energia)

func agregar_objeto(objeto: String) -> bool:
	# Si el inventario esta lleno devolvemos que no lo hemos agregado, 
	# mandar mensaje de aviso en el juego.
	if inventario.size() >= 4:
		print("[PLAYER] ERROR: Inventario lleno")
		return false

	inventario.append(objeto)
	panel_inventario.inventario = inventario
	panel_inventario.actualizar_inventario()

	return true

func _on_objeto_seleccionado(indice: int):
	if indice >= inventario.size():
		return

	indice_equipado = indice
	objeto_equipado = inventario[indice]
	equipando = true

	panel_inventario.visible = false
	animated_sprite_2d.play("equipar")

	print("[PLAYER] Equipando: ", objeto_equipado)

func utilizar_objeto():
	match objeto_equipado:
		"llave":
			pass
		"manzana":
			pass
		"piedra", "lata", "hueso":
			lanzar_piedra()
		"raspa":
			pass

func _on_animation_finished():
	if animated_sprite_2d.animation == "equipar":
		equipando = false
		animated_sprite_2d.animation = "objeto_equipado"
		animated_sprite_2d.pause()
		mostrar_objeto_equipado()

		# Colocamos el objeto en la patita correspondiente.
		EquipadoAnimation()

		# La manzana se consume automáticamente al equiparla.
		if objeto_equipado in ["manzana", "bayas"]:
			comer_manzana()

# Consume una manzana y recupera vida.
func comer_manzana():

	# Si tenemos toda la vida, no consumimos la manzana.
	if vida >= MAX_VIDA:
		desequipar_objeto()
		return

	# Mostramos la manzana durante un breve instante.
	equipando = true
	await get_tree().create_timer(0.3).timeout

	# Evitamos consumirla si Michi ha muerto.
	if reapareciendo or vida <= 0.0:
		return

	# Recuperamos vida y mostramos el destello verde.
	recuperar_vida(CURACION_MANZANA)
	mostrar_destello("cura", 0.35, 0.6)

	# Eliminamos la manzana del inventario.
	inventario.remove_at(indice_equipado)
	panel_inventario.actualizar_inventario()

	# Ocultamos la manzana y volvemos a idle.
	desequipar_objeto()

var puntero_tactil = null

func destino_apuntado() -> Vector2:
	if puntero_tactil!=null:
		return get_canvas_transform().affine_inverse()*puntero_tactil
	return get_global_mouse_position()

func EquipadoAnimation():
	if destino_apuntado().x < global_position.x:
		animated_sprite_2d.frame = 0
		punto_equipamiento.position = Vector2(-25, -12)
	else:
		animated_sprite_2d.frame = 1
		punto_equipamiento.position = Vector2(25, -12)
	
	# Si tenemos una piedra o lata, activamos el apuntado.
	if objeto_equipado in ["piedra", "lata", "hueso"]:
		actualizar_linea_apuntado()
	else:
		linea_apuntado.visible = false

func desequipar_objeto():
	objeto_equipado = ""
	indice_equipado = -1
	equipando = false

	spr_objeto_equipado.visible = false
	linea_apuntado.visible = false
	animated_sprite_2d.play("idle_down")

func mostrar_objeto_equipado():
	var imagen = Collectible.icono(objeto_equipado, get_tree().current_scene)
	if imagen:
		spr_objeto_equipado.texture = imagen
		spr_objeto_equipado.visible = true
		return
	if not objetos_sueltos.has(objeto_equipado):
		return

	var atlasText = AtlasTexture.new()
	atlasText.atlas = HUD
	atlasText.region = objetos_sueltos[objeto_equipado]

	spr_objeto_equipado.texture = atlasText
	spr_objeto_equipado.visible = true

func calcular_velocidad_lanzamiento(inicio: Vector2, destino: Vector2) -> Vector2:
	var gravedad = get_gravity()
	var tiempo = TIEMPO_LANZAMIENTO

	return (destino - inicio - 0.5 * gravedad * tiempo * tiempo) / tiempo

func actualizar_linea_apuntado():
	var inicio = spr_objeto_equipado.global_position
	var destino = destino_apuntado()
	var gravedad = get_gravity()

	var velocidad = calcular_velocidad_lanzamiento(inicio, destino)

	linea_apuntado.clear_points()

	for i in range(PUNTOS_TRAYECTORIA + 1):
		var tiempo = TIEMPO_LANZAMIENTO * float(i) / PUNTOS_TRAYECTORIA

		var punto = inicio + velocidad * tiempo + 0.5 * gravedad * tiempo * tiempo

		linea_apuntado.add_point(linea_apuntado.to_local(punto))

	mira.global_position = destino
	linea_apuntado.visible = true

func lanzar_piedra(destino: Vector2 = get_global_mouse_position()):
	if piedra_scene == null:
		return

	var inicio = spr_objeto_equipado.global_position

	var velocidad = calcular_velocidad_lanzamiento(inicio, destino)

	print("Escena lanzada: ", piedra_scene.resource_path)

	var piedra = piedra_scene.instantiate()
	piedra.tipo_objeto = objeto_equipado
	get_parent().add_child(piedra)
	piedra.global_position = inicio

	piedra.lanzar(velocidad)
	objeto_lanzado.emit(piedra)
	
	inventario.remove_at(indice_equipado)
	panel_inventario.actualizar_inventario()
	
	desequipar_objeto()

func soltar_objeto(indice: int):
	if indice < 0 or indice >= inventario.size():
		return

	if collectible_scene == null:
		return

	var objeto = inventario[indice]

	var collectible = collectible_scene.instantiate()
	collectible.tipo_objeto = objeto

	get_parent().add_child(collectible)
	collectible.global_position = global_position + Vector2(40, -20)

	inventario.remove_at(indice)
	panel_inventario.actualizar_inventario()

	#print("[PLAYER] Soltando objeto: ", objeto)

# Gestiona las entradas no consumidas por la interfaz.
# Permite utilizar el objeto equipado mediante el clic izquierdo.
# Bloquea estas acciones durante la reaparición.
func _unhandled_input(event):
	if interactuando:
		return
	if descansando:
		return
	if reapareciendo:
		return
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			if objeto_equipado != "" and not equipando:
				utilizar_objeto()
				get_viewport().set_input_as_handled()

func recibir_daño(tipo_daño: String, posicion_atacante: Vector2 = Vector2.ZERO):
	if reapareciendo or vida <= 0.0:
		return

	if invulnerable and tipo_daño != "caida":
		return

	if not daños.has(tipo_daño):
		return

	vida -= daños[tipo_daño]
	Progreso.audio_juego.sonar("dano")
	vida = clampf(vida, 0.0, MAX_VIDA)

	vida_cambiada.emit(vida)

	print("[PLAYER] Vida restante: ", vida)
	comprobar_vida()

	if reapareciendo:
		return

	match tipo_daño:
		"caida":
			vibrar_camara(7.0, 0.35)
			mostrar_destello("daño", 0.35, 0.6)

		"mordisco":
			aplicar_knockback(posicion_atacante)
			vibrar_camara(10.0, 0.4)
			mostrar_destello("daño", 0.45, 0.6)
			if not aviso_mordisco_mostrado:
				var mariposa = get_tree().get_first_node_in_group("mariposa")

				if mariposa != null:
					aviso_mordisco_mostrado = true
					mariposa.mostrar_aviso("mordisco")

		"peligroEscenario":
			vibrar_camara(5.0, 0.3)
			mostrar_destello("daño", 0.25, 0.5)

	if tipo_daño != "caida":
		invulnerable = true

		parpadear_invulnerabilidad()

		await get_tree().create_timer(TIEMPO_INVULNERABILIDAD).timeout

		invulnerable = false


func recuperar_vida(cantidad: float):
	var anterior := vida
	vida = clampf(vida + cantidad, 0.0, MAX_VIDA)
	if vida > anterior:
		Progreso.audio_juego.sonar("curacion")

	vida_cambiada.emit(vida)
	comprobar_vida()

func controlar_caida():
	if en_escalera:
		cayendo = false
		return

	if not is_on_floor():
		if not cayendo:
			altura_inicio_caida = global_position.y
			cayendo = true
		else:
			altura_inicio_caida = minf(altura_inicio_caida, global_position.y)

	elif cayendo:
		var altura_caida = global_position.y - altura_inicio_caida
		cayendo = false

		print("[PLAYER] Altura de caída: ", altura_caida)

		# Efectos y daños según la altura.
		if altura_caida >= ALTURA_DAÑO:
			recibir_daño("caida")

		elif altura_caida >= ALTURA_AVISO:
			vibrar_camara(3.0, 0.2)
			mostrar_destello("daño", 0.15, 0.4)

		# Aviso de la mariposa independiente del daño.
		if altura_caida >= ALTURA_AVISO:
			contador_caidas_aviso += 1

			if (contador_caidas_aviso - 1) % FRECUENCIA_AVISO_CAIDA == 0:
				var mariposa = get_tree().get_first_node_in_group("mariposa")

				if mariposa != null:
					mariposa.mostrar_aviso("caida")

func vibrar_camara(intensidad: float, duracion: float):
	var camara = get_viewport().get_camera_2d()

	if camara != null and camara.has_method("vibrar"):
		camara.vibrar(intensidad, duracion)

# Solicita un destello de pantalla según el tipo de efecto.
func mostrar_destello(tipo: String, intensidad: float, duracion: float):
	var efectos = get_node("../UI_Layer/EfectosPantalla")
	efectos.destello(tipo, intensidad, duracion)

func parpadear_invulnerabilidad():
	var tween = create_tween()
	tween.set_loops(5)

	tween.tween_property(animated_sprite_2d, "modulate:a", 0.2, 0.2)
	tween.tween_property(animated_sprite_2d, "modulate:a", 1.0, 0.2)

	await tween.finished

	animated_sprite_2d.modulate.a = 1.0

func comprobar_vida():
	if vida <= 0.0:
		print("[PLAYER] ¡Michi se ha quedado sin vida!")
		reaparecer()
		return

	if vida <= UMBRAL_VIDA_BAJA:
		if not aviso_vida_baja_mostrado:
			var mariposa = get_tree().get_first_node_in_group("mariposa")

			if mariposa != null:
				aviso_vida_baja_mostrado = true
				mariposa.mostrar_aviso("vida_baja")
	else:
		aviso_vida_baja_mostrado = false

func reaparecer():
	if reapareciendo:
		return

	reapareciendo = true
	velocity = Vector2.ZERO
	corriendo = false

	var efectos = get_node("../UI_Layer/EfectosPantalla")

	# Fundido progresivo a negro.
	await efectos.fundir_a_negro(1.0)

	# Esperamos con la pantalla completamente negra.
	await get_tree().create_timer(0.5).timeout

	# Recargamos la escena actual.
	get_tree().reload_current_scene()

# Empuja a Michi en dirección contraria al origen del daño.
func aplicar_knockback(posicion_atacante: Vector2):

	var direccion = 1.0

	if global_position.x < posicion_atacante.x:
		direccion = -1.0

	corriendo = false
	en_escalera = false

	velocity.x = direccion * FUERZA_KNOCKBACK_X
	velocity.y = FUERZA_KNOCKBACK_Y

	tiempo_knockback = DURACION_KNOCKBACK

# Inicia la secuencia de descanso de Michi.
func descansar():
	if descansando or reapareciendo:
		return

	if zona_descanso_scene == null:
		return

	# Bloqueamos al jugador.
	descansando = true
	corriendo = false
	velocity = Vector2.ZERO

	# Cerramos el inventario.
	panel_inventario.visible = false

	# Dejamos a Michi en reposo.
	animated_sprite_2d.play("idle_down")

	# Creamos la pantalla de descanso.
	var pantalla = zona_descanso_scene.instantiate()
	var ui_layer = get_node("../UI_Layer")

	# Conectamos la señal de recuperación.
	pantalla.descanso_finalizado.connect(recuperar_descanso)

	ui_layer.add_child(pantalla)

	# Esperamos hasta que desaparezca la pantalla.
	await pantalla.tree_exited

	# Devolvemos el control al jugador.
	descansando = false

# Recupera completamente la vida y energía.
func recuperar_descanso():
	recuperar_vida(MAX_VIDA)

	energia = MAX_ENERGIA
	agotado = false

	energia_cambiada.emit(energia)

	print("[PLAYER] Vida y energía recuperadas")

# Elimina una unidad del objeto indicado del inventario.
func consumir_objeto(objeto: String) -> bool:
	var indice = inventario.find(objeto)

	if indice == -1:
		return false

	inventario.remove_at(indice)
	panel_inventario.actualizar_inventario()

	return true

#func _input(event):
	#if event is InputEventMouseButton:
		#if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			#var control = get_viewport().gui_get_hovered_control()
#
			#if control != null:
				#print("[CLICK] Nodo: ", control.name)
				#print("[CLICK] Ruta: ", control.get_path())
				#print("[CLICK] Mouse Filter: ", control.mouse_filter)
			#else:
				#print("[CLICK] Ningún Control detectado")
