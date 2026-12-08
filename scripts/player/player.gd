extends CharacterBody2D

signal energia_cambiada(valor: float)

@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var collision_shape_2d = $CollisionShape2D
@onready var panel_inventario = $Panel_Inventario

const SPEED = 300.0
const SPEED_RUN = 400.0
var corriendo := false
const JUMP_VELOCITY = -400.0
const CLIMB_SPEED = 120.0
var en_escalera := false
var inventario: Array[String] = []

const MAX_ENERGIA = 100.0
const CONSUMO_ENERGIA = 10.0
const RECUPERACION_ENERGIA = 5.0
var energia: float = MAX_ENERGIA

var agotado := false
const MIN_ENERGIA_RUN = 20.0

func _physics_process(delta):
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
	
func update_animations():
	var animacion_actual = animated_sprite_2d.animation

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
		for area: Area2D in $HurtBox.get_overlapping_areas():
			var contenedor: Node = area.get_parent()

			if contenedor.is_in_group("contenedores") and contenedor.has_method("toggle_ver_contenido"):
				contenedor.call("toggle_ver_contenido")
		return

func GolpearAnimation():
	if Input.is_action_just_pressed("golpear"):
		animated_sprite_2d.play("golpear")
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
