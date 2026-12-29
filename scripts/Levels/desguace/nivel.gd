extends Node2D
signal nivel_superado
@onready var p = $Player
@onready var cam = $FollowCamera
@onready var aviso = $UI_Layer/Aviso
var avisos := {}
var lleno := ""
var cura_guardada := false
var tornillos := 0
var altura := 670.0
var fin := false

func _ready():
	$Mariposa.ventana_aviso.position = Vector2(740,225)
	$Mariposa.texto_bocadillos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	p.objeto_lanzado.connect($Encuentro.seguir_lanzamiento)
	p.vida_cambiada.connect(revisar_cura)
	var gato = p.animated_sprite_2d
	if gato.sprite_frames.has_animation("juimp_right") and not gato.sprite_frames.has_animation("jump_right"):
		gato.sprite_frames = gato.sprite_frames.duplicate()
		gato.sprite_frames.rename_animation("juimp_right","jump_right")
	p.energia_cambiada.connect($UI_Layer/HUD._on_player_energia_cambiada)
	p.vida_cambiada.connect($UI_Layer/HUD._on_player_vida_cambiada)
	$Encuentro/Verja.acceso_al_parque.connect(terminar)
	for chapa in $Chapas.get_children():
		var cuerpo = StaticBody2D.new()
		var forma = CollisionShape2D.new()
		forma.shape = RectangleShape2D.new()
		forma.shape.size = Vector2(458,19)
		forma.one_way_collision = true
		forma.position.y = -27
		cuerpo.add_child(forma)
		chapa.add_child(cuerpo)
	cam.position = Vector2(640,altura)
	fondos(640)

func terminar(jugador):
	if fin or jugador != p: return
	fin = true
	nivel_superado.emit()

func fondos(x):
	$Fondos/Cielo.position = Vector2(x-836,cam.position.y-12)
	$Fondos/Ciudad.position = Vector2((x-640)*0.82,cam.position.y-12)
	$Fondos/Chatarra.position = Vector2((x-640)*0.52,cam.position.y+136)

func pista(clave: String):
	if not avisos.has(clave):
		avisos[clave] = true
		$Mariposa.pista_actual(clave)

func revisar_cura(vida):
	if cura_guardada and vida > 0 and vida < p.MAX_VIDA:
		cura_guardada = false
		curar.call_deferred()

func curar():
	if p.reapareciendo: return
	var antes = p.vida
	p.recuperar_vida(30)
	$UI_Layer/Contador.text = "3/3   +%d ♥" % int(p.vida-antes)
	p.mostrar_destello("cura",0.35,0.6)
	await get_tree().create_timer(2.0,false).timeout
	$UI_Layer/Contador.text = "3/3  ✓"

func tornillo():
	tornillos += 1
	$UI_Layer/Contador.text = "%d/3" % tornillos
	if tornillos == 1: pista("tornillos")
	if tornillos == 3:
		if p.vida >= p.MAX_VIDA:
			cura_guardada = true
			$UI_Layer/Contador.text = "3/3   Cura lista"
			pista("reserva")
		else:
			curar()
			pista("curacion")

func recoger_hallazgos(pos: Vector2):
	var cerca_lleno := ""
	for obj in $Hallazgos.get_children():
		if not obj.visible: continue
		var d = obj.position - pos
		if absf(d.x)>58 or (absf(d.y)>98 and obj.name not in [&"Aceitera",&"Hueso"]): continue
		if obj.name.begins_with("Tornillo"):
			obj.hide()
			tornillo()
			continue
		var tipo = String(obj.name).to_lower()
		if p.inventario.size() >= p.panel_inventario.MAX_HUECOS:
			cerca_lleno = tipo
			if lleno != tipo: $Mariposa.pista_actual("desguace_lleno")
			aviso.text = "Inventario lleno   ·   I para hacer sitio"
		elif p.agregar_objeto(tipo):
			obj.hide()
			if tipo == "hueso": pista("cebo")
			elif tipo == "aceitera": pista("aceitera")
			elif not p.inventario.has("hueso"): pista("ruido")
	lleno = cerca_lleno

func _physics_process(delta):
	var pos: Vector2 = p.position
	if p.is_on_floor(): altura = pos.y - 128
	var amplitud = smoothstep(3190,3760,pos.x) * (1.0-smoothstep(4580,5100,pos.x))
	cam.zoom = Vector2.ONE * lerpf(1.5,1.19,amplitud)
	cam.position.x = clampf(pos.x+95,640,9280)
	cam.position.y = lerpf(cam.position.y,lerpf(altura,556,amplitud),1.0-exp(-6*delta))
	fondos(cam.position.x)
	aviso.text = ""
	if p.descansando or p.reapareciendo or fin: return
	if pos.x >= 3120 and pos.x < 4660: pista("torre")
	if p.objeto_equipado in ["hueso","lata"]: pista("apuntar")
	if p.objeto_equipado == "aceitera": pista("aceite_uso")
	if pos.x < 530: aviso.text = "El desguace municipal"
	if pos.x > 1870 and pos.x < 2560: pista("impulso")
	if pos.x > 6060 and pos.x < 6520 and not $Caseta.desbloqueado:
		aviso.text = "E   ·   Abrir refugio" if p.inventario.has("llave") else "La llave está en la caja agrietada tras la torre"
	if $Caseta.desbloqueado and $Caseta.jugador_cerca: aviso.text = "E   ·   Descansar"
	for caja in $Cajas.get_children():
		if pos.distance_to(caja.position)<75:
			if not caja.rota:
				aviso.text = "Q   ·   Romper caja"
			elif caja.contenido=="llave" and not p.inventario.has("llave") and not $Caseta.desbloqueado:
				aviso.text = "E   ·   Recoger la llave del refugio"
	recoger_hallazgos(pos)
	for peligro in $Peligros.get_children():
		var cable = peligro.name.begins_with("Cable")
		if cable and peligro.frame < 3: continue
		var d = peligro.position - pos
		if absf(d.x)<(74 if cable else 57) and d.y<60 and d.y>0:
			p.recibir_daño("peligroEscenario")
	if p.velocity.y>=0 and not p.interactuando:
		for salto in $Saltos.get_children():
			var dist = salto.position-pos
			if absf(dist.x)<58 and dist.y>=29 and dist.y<=100 and not salto.is_playing():
				salto.play()
				p.velocity.y = -650 if salto.animation == &"muelle" else -585
				p.cayendo = false
		if p.is_on_floor():
			for chapa in $Chapas.get_children():
				var d = chapa.position-pos
				if absf(d.x)<127 and absf(d.y-51)<6 and not chapa.get_meta("usada",false):
					soltar(chapa)
	if pos.x>7650 or $Encuentro.activo:
		var pista = $Encuentro.avanzar(delta,p)
		if pista != "": aviso.text = pista

func soltar(chapa):
	chapa.set_meta("usada",true)
	chapa.play()
	var forma = chapa.get_child(0).get_child(0)
	await get_tree().create_timer(0.52).timeout
	forma.set_deferred("disabled",true)
	var y = chapa.position.y
	await create_tween().tween_property(chapa,"position:y",y+125,0.32).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN).finished
	chapa.hide()
	await get_tree().create_timer(2.0).timeout
	chapa.stop()
	chapa.position.y = y
	chapa.show()
	forma.set_deferred("disabled",false)
	chapa.set_meta("usada",false)
