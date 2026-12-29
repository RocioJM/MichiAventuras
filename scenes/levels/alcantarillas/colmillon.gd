extends AnimatedSprite2D
## Mantener el fotograma completo entre los muros incluso durante la mordida.
@onready var canal = $"../../Agua/Canal5"
var fase := 0.0
var espera := 0.0
var direccion := -1
var estado := "acecho"
var golpeado := false
var centro: float
var recorrido: float
var altura: float
var tamano: Vector2

func _ready():
	tamano = scale
	altura = position.y
	centro = canal.position.x + canal.ancho/2.0
	recorrido = maxf(0.0, canal.ancho/2.0 - 256.0*scale.x - 6.0)
	z_index = -2

func vigilar(delta: float, jugador):
	fase += delta
	espera = maxf(espera-delta,0.0)
	if estado == "acecho":
		position.x = centro + sin(fase*0.86)*recorrido
		var dx: float = jugador.position.x-centro
		if absf(dx)>42:
			direccion = -1 if dx<0 else 1
		flip_h = direccion>0
		if absf(dx) < canal.ancho/2.0+12 and espera<=0 and not jugador.descansando and not jugador.reapareciendo:
			estado = "aviso"
			espera = 0.55
			golpeado = false
			play("alerta")
	elif estado == "aviso":
		position.y = move_toward(position.y,altura-102,delta*225)
		if espera<=0:
			estado = "ataque"
			flip_h = false
			play("morder_izq" if direccion<0 else "morder_der")
	elif estado == "ataque":
		var d: Vector2 = jugador.position-position
		var frente := d.x*direccion
		if frame>=7 and frame<=9 and not golpeado and frente>12 and frente<339 and absf(d.y-18)<53 and not jugador.descansando:
			golpeado = true
			jugador.recibir_daño("mordisco",global_position)
		if not is_playing():
			estado="bajar"
			espera=0.28
			play("sumergirse")
			flip_h=direccion>0
	elif estado=="bajar":
		position.y=move_toward(position.y,altura,delta*410)
		if espera<=0:
			estado="acecho"
			position.y=altura
			espera=1.25
			play("acecho")

func rendirse():
	estado="retirada"
	flip_h=false
	position.x=centro
	play("sorpresa")

func retroceder(t: float):
	# El dibujo de retirada ya se encoge y se desplaza a la izquierda.
	var avance := 1.0 - pow(1.0-t,2)
	position.x = centro - (canal.ancho*0.5-116.0)*avance
	position.y = lerpf(1310,1150,t)
	var avance_interno := pow(frame/11.0,2)
	var borde := (256.0 - 84.0*avance_interno)*tamano.x
	position.x = maxf(position.x,canal.position.x+borde+5.0)

