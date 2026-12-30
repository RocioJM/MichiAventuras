extends Node

const ARCHIVO := "user://michi_progreso.cfg"
const MENU := "res://scenes/main/main.tscn"
const VISTA_TEJADOS := "res://assets/Level6/muestra.tscn"
const MAPAS := [
	["El callejón de las Goteras", "res://scenes/environments/environment.tscn"],
	["Las alcantarillas", "res://scenes/levels/level_2.tscn"],
	["El desguace municipal", "res://scenes/levels/level_3.tscn"],
	["El parque botánico", "res://scenes/levels/level_4.tscn"],
	["La casona olvidada", "res://scenes/levels/level_5.tscn"],
	["Los tejados del campanario", "res://scenes/levels/level_6.tscn"]
]
var audio_juego = preload("res://scenes/main/audio_juego.gd").new()
var superados := 0
var sonido := {"Musica": true, "Efectos": true}
var error_guardado := false
var tactil := OS.has_feature("mobile")
var intro_vista := false
var abrir_mapas := false
var felicitacion := false
var pausa: CanvasLayer

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	var cfg := ConfigFile.new()
	var resultado := cfg.load(ARCHIVO)
	error_guardado = resultado != OK and resultado != ERR_FILE_NOT_FOUND
	tactil = OS.has_feature("mobile") or cfg.get_value("controles","tactil_pc",false)==true
	var cantidad = cfg.get_value("partida","superados",0)
	if cantidad is int:
		superados = clampi(cantidad,0,MAPAS.size())
	for bus in sonido:
		if AudioServer.get_bus_index(bus) < 0:
			AudioServer.add_bus()
			AudioServer.set_bus_name(AudioServer.bus_count-1,bus)
		sonido[bus] = cfg.get_value("audio",bus,true) == true
		aplicar_audio(bus)
	add_child(audio_juego)
	get_tree().scene_changed.connect(al_cambiar)

func al_cambiar():
	var actual := get_tree().current_scene
	var numero := 0
	for i in MAPAS.size():
		if actual and actual.scene_file_path == MAPAS[i][1]:
			numero = i+1
			break
	audio_juego.mapa(numero)
	if numero > 0 and actual.get_node_or_null("Player"):
		if tactil:
			actual.add_child(load("res://scenes/UI/HUD_Movil.tscn").instantiate())
		else:
			var capa := CanvasLayer.new()
			capa.name = "PausaPC"
			capa.layer = 70
			actual.add_child(capa)
			capa.add_child(preload("res://scenes/UI/boton_pausa.gd").new())
	if actual and actual.scene_file_path == MAPAS[1][1]:
		actual.connect("nivel_superado",terminar_segundo,CONNECT_ONE_SHOT)
	elif actual and actual.scene_file_path == MAPAS[2][1]:
		actual.connect("nivel_superado",terminar_tercero,CONNECT_ONE_SHOT)
	elif actual and actual.scene_file_path == MAPAS[3][1]:
		actual.connect("nivel_superado",terminar_cuarto,CONNECT_ONE_SHOT)
	elif actual and actual.scene_file_path == MAPAS[4][1]:
		actual.connect("nivel_superado",terminar_quinto,CONNECT_ONE_SHOT)

func guardar():
	var cfg := ConfigFile.new()
	cfg.set_value("partida","superados",superados)
	for bus in sonido:
		cfg.set_value("audio",bus,sonido[bus])
	if not OS.has_feature("mobile"):
		cfg.set_value("controles","tactil_pc",tactil)
	error_guardado = cfg.save(ARCHIVO) != OK
	if error_guardado:
		push_warning("No se pudo guardar el progreso local.")

func aplicar_audio(bus: String):
	AudioServer.set_bus_mute(AudioServer.get_bus_index(bus),not sonido[bus])

func alternar(bus: String):
	sonido[bus] = not sonido[bus]
	aplicar_audio(bus)
	guardar()

func completar(numero: int):
	superados = maxi(superados,numero)
	guardar()

func terminar_segundo():
	completar(2)
	call_deferred("jugar",2)

func terminar_tercero():
	completar(3)
	call_deferred("jugar",3)

func terminar_cuarto():
	completar(4)
	call_deferred("jugar",4)

func terminar_quinto():
	completar(5)
	felicitacion = false
	call_deferred("jugar",5)

func disponible(i: int) -> bool:
	return i >= 0 and i < MAPAS.size() and i <= superados and MAPAS[i][1] != ""

func jugar(i: int):
	if not disponible(i):
		return
	var resultado := get_tree().change_scene_to_file(MAPAS[i][1])
	if resultado == OK:
		cerrar_pausa()

func volver(selector: bool):
	intro_vista = true
	abrir_mapas = selector
	cerrar_pausa()
	get_tree().change_scene_to_file(MENU)

func cerrar_pausa():
	if is_instance_valid(pausa):
		pausa.queue_free()
		pausa = null
	get_tree().paused = false

func _unhandled_input(event):
	if not event.is_action_pressed("ui_cancel") or is_instance_valid(pausa):
		return
	var escena := get_tree().current_scene
	if escena and escena.scene_file_path == VISTA_TEJADOS:
		get_viewport().set_input_as_handled()
		call_deferred("volver", true)
		return
	pausar_partida()

func pausar_partida(desde_boton := false):
	if is_instance_valid(pausa): return
	var escena=get_tree().current_scene
	if not escena or not escena.scene_file_path in [MAPAS[0][1], MAPAS[1][1], MAPAS[2][1], MAPAS[3][1], MAPAS[4][1], MAPAS[5][1]]:
		return
	var p = escena.get_node_or_null("Player")
	if not p or p.interactuando or p.descansando or p.reapareciendo or (not desde_boton and p.objeto_equipado != ""):
		return
	get_viewport().set_input_as_handled()
	if not desde_boton and p.panel_inventario.visible:
		p.panel_inventario.hide()
		return
	pausa = CanvasLayer.new()
	pausa.layer = 90
	pausa.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(pausa)
	get_tree().paused = true
	var panel = load(MENU).instantiate()
	panel.en_pausa = true
	pausa.add_child(panel)

func texto_movil(t:String) -> String:
	if not tactil: return t
	return t.replace("Clic izquierdo   ·   Lanzar","Apunta y suelta para lanzar").replace("con Esc","con la cruz").replace("Esc cancela","La cruz cancela").replace("con A y D","con el joystick").replace("con Espacio","con A").replace("Pulsa I y haz clic en el hueso","Abre la mochila y toca el hueso").replace("Pulsa I y suelta algo con el clic derecho","Mantén pulsado un objeto de la mochila para soltarlo").replace("Pulsa I y suelta algo con el botón derecho","Mantén pulsado un objeto de la mochila").replace("haz clic para lanzar","suelta para lanzar").replace("con I.","tocando su icono.").replace("I para hacer sitio","Abre la mochila").replace("I   ·","Mochila   ·").replace("Q   ·","B   ·").replace("E   ·","X   ·").replace("con Q","con B").replace("con E","con X").replace("pulsa E","pulsa X").replace("Pulsa E","Pulsa X").replace("usa E","usa X")
