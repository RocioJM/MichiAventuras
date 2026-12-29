extends Node2D
## Las alcantarillas · El secreto de las aguas oscuras
signal nivel_superado
@onready var michi = $Player
@onready var cam: Camera2D = $FollowCamera
@onready var jefe: AnimatedSprite2D = $CamaraFinal/Colmillon
@onready var aviso: Label = $UI_Layer/Aviso
var cerradas := 0
var refugios_abiertos := false
var seguro := Vector2(210,603)
var vaciando := false
var paso_libre := false
var finalizado := false
var bases := []
var suelo_camara := 493.0

func _ready():
	# Alias local para la animación de salto del recurso original.
	var sprite = michi.get_node("AnimatedSprite2D")
	if sprite.sprite_frames.has_animation("juimp_right") and not sprite.sprite_frames.has_animation("jump_right"):
		sprite.sprite_frames = sprite.sprite_frames.duplicate()
		sprite.sprite_frames.rename_animation("juimp_right","jump_right")
	michi.energia_cambiada.connect($UI_Layer/HUD._on_player_energia_cambiada)
	michi.vida_cambiada.connect($UI_Layer/HUD._on_player_vida_cambiada)
	for fondo in $Fondos.get_children():
		bases.append(fondo.position.y)

func _physics_process(delta):
	var pos: Vector2 = michi.position
	if michi.is_on_floor():
		suelo_camara = pos.y - 115
		if michi.get_slide_collision_count() and michi.get_slide_collision(0).get_collider() == $Terreno:
			if absf(pos.x - seguro.x) > 160 and suelo_seco(pos):
				seguro = pos
	for canal in $Agua.get_children():
		if pos.x >= canal.position.x and pos.x < canal.position.x + canal.ancho and michi.is_on_floor():
			suelo_camara = pos.y - 42
		if pos.x >= canal.position.x and pos.x < canal.position.x + canal.ancho and pos.y > canal.position.y - canal.altura + 14:
			michi.position = seguro - Vector2(0,8)
			michi.velocity = Vector2.ZERO
			michi.cayendo = false
			michi.recibir_daño("peligroEscenario")
			pos = michi.position
			break
	cam.position.x = pos.x + 110.0
	cam.position.y = lerpf(cam.position.y, suelo_camara, 1.0-exp(-6.0*delta))
	for f in $Fondos.get_children():
		f.position.y = cam.position.y + clampf((bases[f.get_index()]-cam.position.y)*0.28,-120.0,120.0)
	aviso.text = ""
	if michi.descansando or michi.reapareciendo:
		return
	if pos.x < 495:
		aviso.text = "Las alcantarillas    ·    Cierra las tres válvulas"
	for objeto in $Atreszo.get_children():
		if objeto.is_in_group("cajas") and objeto.global_position.distance_to(pos) < 62:
			aviso.text = "Q   ·   Romper caja"
		if objeto.is_in_group("descanso") and absf(pos.x-objeto.position.x)<70 and absf(pos.y-objeto.position.y)<105 and michi.is_on_floor():
			if not refugios_abiertos and not michi.inventario.has("llave"):
				aviso.text = "Refugio cerrado   ·   Busca la llave en la caja agrietada de la primera válvula"
				return
			aviso.text = "E   ·   Descansar" if refugios_abiertos else "E   ·   Usar la llave y descansar"
			if Input.is_action_just_pressed("inspeccionar") and not michi.equipando:
				if not refugios_abiertos:
					michi.desequipar_objeto()
					if not michi.consumir_objeto("llave"):
						return
					refugios_abiertos = true
				aviso.text = ""
				michi.descansar()
				return
	for v in $Mandos.get_children():
		var distancia: Vector2 = pos - v.position
		if absf(distancia.x)<110 and absf(distancia.y)<120 and v.frame%3!=2:
			aviso.text="E   ·   Girar válvula    (%d/3)" % cerradas
			if Input.is_action_just_pressed("inspeccionar"):
				v.frame += 1
				v.get_node("Luz").frame = v.frame%3
				$CamaraFinal/Panel.get_child(v.get_index()).frame = v.frame%3
				if v.frame%3 == 2:
					cerradas += 1
					aviso.text = ""
	if not vaciando:
		if cerradas==3 and pos.x>166*64:
			vaciar()
		else:
			jefe.vigilar(delta,michi)
	if vaciando and not paso_libre:
		cam.position.x = maxf(cam.position.x, 175*64)
	if pos.x>185*64:
		if cerradas<3:
			aviso.text="Compuerta cerrada    ·    Válvulas %d/3" % cerradas
		elif paso_libre:
			aviso.text="E   ·   Salir hacia el desguace"
			if Input.is_action_just_pressed("inspeccionar") and not finalizado:
				finalizado=true
				nivel_superado.emit()
	if finalizado:
		aviso.text="¡Paso libre!    ·    Próxima parada, el desguace"

func vaciar():
	vaciando=true
	jefe.rendirse()
	for efecto in $Atreszo.get_children():
		if efecto is AnimatedSprite2D and efecto.animation == &"burbujas" and efecto.position.x >= $Agua/Canal5.position.x:
			efecto.hide()
	jefe.position.y=1030
	$CamaraFinal/Dialogo.position.x=jefe.position.x+213
	$CamaraFinal/Dialogo.show()
	var t=create_tween()
	t.tween_property($Agua/Canal5,"altura",254,2.4)
	t.parallel().tween_property(jefe,"position:y",1310.0,2.4)
	await t.finished
	$CamaraFinal/Dialogo.texture=preload("res://assets/Level2/Boss/Bocadillos/izquierda/06_retirada.png")
	jefe.play("retirada")
	await create_tween().tween_method(jefe.retroceder,0.0,1.0,1.5).finished
	$CamaraFinal/Dialogo.hide()
	jefe.hide()
	$CamaraFinal/Compuerta.frame=1
	await get_tree().create_timer(0.5).timeout
	$CamaraFinal/Compuerta.frame=2
	paso_libre=true

func suelo_seco(pos: Vector2) -> bool:
	for canal in $Agua.get_children():
		if pos.x > canal.position.x-46 and pos.x < canal.position.x+canal.ancho+46:
			return false
	for surtidor in $Vapores.get_children():
		if absf(surtidor.position.x-pos.x)<52:
			return false
	return true
