extends AnimatedSprite2D
## Conserva el punto de salida del atlas. La gota cae hasta la primera superficie.
const GOTA = preload("res://assets/Level2/efectos/gotas.png")
var reloj := 0.0
var distancia := 0.0
var fin := 0.0
var origen := Vector2.ZERO
var jug
var ciclo := 2.5
var impacto := false

func _ready():
	stop()
	sprite_frames = sprite_frames.duplicate()
	# El atlas original animaba sólo los primeros 128 píxeles de caída.
	var recorte := AtlasTexture.new()
	recorte.atlas = GOTA
	recorte.region = Rect2(436, 3, 24, 30)
	sprite_frames.set_frame("gotas", 0, recorte)
	frame = 0
	origen = position - Vector2(0,55)
	jug = get_tree().get_first_node_in_group("player")
	reloj = fmod(position.x*0.004, 2.4)
	modulate = Color(1.5, 1, 0.46)
	z_as_relative = false
	z_index = 4

func _physics_process(delta):
	if fin == 0.0:
		var p: Vector2 = get_parent().to_global(origen)
		var r := PhysicsRayQueryParameters2D.create(p,p+Vector2(0,900),1)
		var golpe := get_world_2d().direct_space_state.intersect_ray(r)
		fin = golpe.position.y-p.y if golpe else 550.0
		for agua in get_parent().get_parent().get_node("Agua").get_children():
			if p.x >= agua.position.x and p.x < agua.position.x+agua.ancho:
				fin = minf(fin, agua.position.y-agua.altura-p.y)
		ciclo = 1.65 + sqrt(maxf(0,fin)/510)
	reloj += delta
	if reloj >= ciclo:
		reloj = fmod(reloj,ciclo)
		impacto = false
	distancia = 510.0 * pow(maxf(reloj - 0.65,0.0),2)
	position = origen + Vector2(0,distancia)
	scale = Vector2.ONE * lerpf(0.28,1.35,minf(reloj/0.65,1.0))
	visible = not impacto and distancia < fin-4
	if visible and distancia > 1 and jug and not jug.descansando:
		var d: Vector2 = jug.global_position - global_position
		if absf(d.x)<31 and absf(d.y+5)<36:
			jug.recibir_daño("peligroEscenario")
			impacto = true
			hide()

