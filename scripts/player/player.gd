extends CharacterBody2D

signal energia_cambiada(valor: float)

const HUD = preload("res://assets/inventario/Tira de iconos pixel art de objetos.png")


@onready var animated_sprite_2d = $AnimatedSprite2D
@onready var collision_shape_2d = $CollisionShape2D
@onready var panel_inventario = $Panel_Inventario
@onready var punto_equipamiento = $PuntoEquipamiento
@onready var spr_objeto_equipado = $PuntoEquipamiento/SprObjetoEquipado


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

const MAX_ENERGIA = 100.0
const CONSUMO_ENERGIA = 10.0
const RECUPERACION_ENERGIA = 5.0
var energia: float = MAX_ENERGIA
var agotado := false
const MIN_ENERGIA_RUN = 20.0

var objeto_equipado: String = ""
var indice_equipado: int = -1
var equipando: bool = false

func _ready():
	panel_inventario.objeto_seleccionado.connect(_on_objeto_seleccionado)
	animated_sprite_2d.animation_finished.connect(_on_animation_finished)
	animated_sprite_2d.animation_changed.connect(_on_animation_changed)
	spr_objeto_equipado.texture = spr_objeto_equipado.texture.duplicate()

func _physics_process(delta):
	if objeto_equipado != "":
		velocity.x = 0.0
		corriendo = false

		if not is_on_floor():
			velocity += get_gravity() * delta

		actualizar_energia(delta)
		update_animations()
		move_and_slide()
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
	if objeto_equipado != "" and Input.is_action_just_pressed("ui_cancel"):
		desequipar_objeto()
		return
	
	# Si Michi se está levantando, esperamos.
	if equipando:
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

func _on_objeto_seleccionado(indice: int):
	if indice >= inventario.size():
		return

	indice_equipado = indice
	objeto_equipado = inventario[indice]
	equipando = true

	panel_inventario.visible = false
	animated_sprite_2d.play("equipar")

	print("[PLAYER] Equipando: ", objeto_equipado)
	
func _on_animation_finished():
	if animated_sprite_2d.animation == "equipar":
		equipando = false
		animated_sprite_2d.animation = "objeto_equipado"
		animated_sprite_2d.pause()
		mostrar_objeto_equipado()

func _on_animation_changed():
	if animated_sprite_2d.animation in [&"equipar", &"objeto_equipado"]:
		animated_sprite_2d.scale = Vector2(0.26, 0.26)
		animated_sprite_2d.position = Vector2(0, -10)
	else:
		animated_sprite_2d.scale = Vector2(1.5, 1.5)
		animated_sprite_2d.position = Vector2(0, 0)

func EquipadoAnimation():
	if get_global_mouse_position().x < global_position.x:
		animated_sprite_2d.frame = 0
		punto_equipamiento.position = Vector2(-25, -12)
	else:
		animated_sprite_2d.frame = 1
		punto_equipamiento.position = Vector2(25, -12)
func desequipar_objeto():
	objeto_equipado = ""
	indice_equipado = -1
	equipando = false

	spr_objeto_equipado.visible = false
	animated_sprite_2d.play("idle_down")

func mostrar_objeto_equipado():
	if not objetos_sueltos.has(objeto_equipado):
		return

	var atlasText = AtlasTexture.new()
	atlasText.atlas = HUD
	atlasText.region = objetos_sueltos[objeto_equipado]

	spr_objeto_equipado.texture = atlasText
	spr_objeto_equipado.visible = true
