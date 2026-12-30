extends Control

const FUENTE = preload("res://assets/fonts/MichiNube.ttf")
const TINTA = Color("19233f")
const CREMA = Color("fff3d4")
const ORO = Color("ffd16c")
const MENTA = Color("94e6be")
var en_pausa := false
var lienzo := Control.new()
var pagina := ""
var video: VideoStreamPlayer
var primero: Button

func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	var fondo: Control
	if en_pausa:
		fondo = ColorRect.new()
		fondo.color=Color("0c1226ad")
	else:
		fondo=TextureRect.new()
		fondo.texture=preload("res://assets/Menu/portada.png")
		fondo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		fondo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	add_child(fondo)
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(lienzo)
	lienzo.size=Vector2(1920,1080)
	resized.connect(ajustar)
	ajustar()
	if en_pausa:
		mostrar("pausa")
	elif not Progreso.intro_vista:
		intro()
	else:
		mostrar("mapas" if Progreso.abrir_mapas else "inicio")
		Progreso.abrir_mapas=false

func ajustar():
	var factor = minf(size.x/1920.0,size.y/1080.0)
	lienzo.scale=Vector2.ONE*factor
	lienzo.position=(size-lienzo.size*factor)/2

func estilo(color: Color,borde: Color,r: int=28,ancho: int=3):
	var s=StyleBoxFlat.new()
	s.bg_color=color
	s.border_color=borde
	s.set_border_width_all(ancho)
	s.set_corner_radius_all(r)
	s.shadow_size=10
	s.shadow_offset=Vector2(0,5)
	s.shadow_color=Color("11152c70")
	return s

func panel(x,y,w,h):
	var p=Panel.new()
	lienzo.add_child(p)
	p.position=Vector2(x,y)
	p.size=Vector2(w,h)
	p.add_theme_stylebox_override("panel",estilo(Color("19233ff5"),Color("eeb771"),46,5))
	p.mouse_filter=Control.MOUSE_FILTER_IGNORE

func letra(texto,x,y,w,h,tam,color=CREMA,contorno=0):
	var l=Label.new()
	l.text=texto
	l.add_theme_font_override("font",FUENTE)
	l.add_theme_font_size_override("font_size",tam)
	l.add_theme_color_override("font_color",color)
	l.add_theme_color_override("font_outline_color",TINTA)
	l.add_theme_constant_override("outline_size",contorno)
	l.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	lienzo.add_child(l)
	l.position=Vector2(x,y)
	l.size=Vector2(w,h)
	return l

func boton(texto,x,y,w,h,accion,principal=false,tam=39,bloqueado=false):
	var b=Button.new()
	b.text=texto
	b.disabled=bloqueado
	b.focus_mode=Control.FOCUS_NONE if bloqueado else Control.FOCUS_ALL
	b.mouse_default_cursor_shape=Control.CURSOR_ARROW if bloqueado else Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",FUENTE)
	b.add_theme_font_size_override("font_size",tam)
	b.add_theme_stylebox_override("normal",estilo(ORO if principal else Color("33476a"),Color("ffefb0") if principal else Color("738eb1")))
	b.add_theme_stylebox_override("pressed",estilo(Color("ffb252"),CREMA))
	b.add_theme_stylebox_override("hover",estilo(Color("ffe39a") if principal else Color("496788"),CREMA))
	b.add_theme_stylebox_override("disabled",estilo(Color("273450"),Color("445472")))
	var foco=estilo(Color.TRANSPARENT,CREMA,30,4)
	foco.set_expand_margin_all(4)
	foco.shadow_size=0
	b.add_theme_stylebox_override("focus",foco)
	for k in ["font_color","font_hover_color","font_focus_color"]:
		b.add_theme_color_override(k,TINTA if principal else CREMA)
	b.add_theme_color_override("font_pressed_color",TINTA)
	b.add_theme_color_override("font_disabled_color",Color("abbad0"))
	lienzo.add_child(b)
	b.position=Vector2(x,y)
	b.size=Vector2(w,h)
	b.pressed.connect(accion)
	if not primero and not bloqueado:
		primero=b
	return b

func limpiar():
	primero=null
	for n in lienzo.get_children():
		lienzo.remove_child(n)
		n.queue_free()

func intro():
	pagina="intro"
	limpiar()
	video=VideoStreamPlayer.new()
	video.stream=load("res://assets/Menu/intro.ogv")
	if not video.stream:
		mostrar("inicio")
		return
	video.expand=true
	lienzo.add_child(video)
	video.size=lienzo.size
	video.finished.connect(omitir)
	video.play()
	boton("Saltar intro",1570,952,282,76,omitir,false,30)

func _process(_delta):
	# El clip dura 38,53 s. Algunos controladores de audio no señalan el fin.
	if pagina=="intro" and is_instance_valid(video) and video.stream_position>=38.6:
		omitir()

func omitir():
	if pagina!="intro":return
	pagina=""
	if is_instance_valid(video):video.stop()
	Progreso.intro_vista=true
	mostrar("inicio")

func volver():
	if pagina=="pausa":
		Progreso.cerrar_pausa()
	elif pagina=="intro":
		omitir()
	else:
		Progreso.felicitacion=false
		mostrar("pausa" if en_pausa else "inicio")

func _input(event):
	if pagina=="intro" and (event.is_action_pressed("ui_accept") or event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		omitir()
	elif pagina!="inicio" and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		volver()

func mostrar(destino):
	limpiar()
	pagina=destino
	match pagina:
		"inicio":
			letra("Michi",915,52,850,205,172,CREMA,30)
			letra("Aventuras",915,219,850,148,114,ORO,24)
			boton("Elegir mapa",1030,425,620,110,mostrar.bind("mapas"),true,50)
			boton("Controles",1030,560,620,92,mostrar.bind("controles"))
			boton("Opciones",1030,675,620,92,mostrar.bind("opciones"))
			boton("Salir",1030,790,620,92,get_tree().quit)
			boton("Ver intro",86,79,249,70,intro,false,31)
			if Progreso.superados>0:
				letra("%d de %d mapas superados" % [Progreso.superados,Progreso.MAPAS.size()],940,905,800,58,32,CREMA,9)
		"pausa":
			panel(560,70,800,940)
			letra("Pausa",560,99,800,115,74,ORO)
			boton("Seguir jugando",660,242,600,94,Progreso.cerrar_pausa,true)
			boton("Controles",660,358,600,88,mostrar.bind("controles"))
			boton("Opciones",660,468,600,88,mostrar.bind("opciones"))
			boton("Volver a los mapas",660,578,600,88,Progreso.volver.bind(true))
			boton("Menú principal",660,688,600,88,Progreso.volver.bind(false))
			letra("Conservarás los mapas superados.",570,814,780,60,30,MENTA)
			letra("Si sales, este mapa se reiniciará.",570,876,780,60,30)
		"mapas":
			mapas()
		"opciones":
			panel(861,170,920,730)
			letra("Opciones",861,215,920,110,67,ORO)
			for i in 2:
				var bus=["Musica","Efectos"][i]
				var nombre=["Música","Efectos de sonido"][i]
				var b=boton("",946,355+120*i,750,106,alternar.bind(bus,nombre),false,37)
				b.name=bus
				b.text=nombre+"   ·   "+("Sí" if Progreso.sonido[bus] else "No")
			if not OS.has_feature("mobile"):
				boton("Controles táctiles   ·   "+("Sí" if Progreso.tactil else "No"),946,603,750,92,cambiar_tactil,false,35)
			boton("Volver",1111,737,420,90,volver,true)
		"controles":
			panel(685,55,1140,970)
			letra("Controles",685,80,1140,110,64,ORO)
			var filas=[["A / D  o  flechas","Moverse"],["W / S  o  flechas","Subir o bajar escaleras"],["Espacio","Saltar"],["Mayús","Correr"],["E","Interactuar o recoger"],["Q / Clic izquierdo","Golpear"],["I","Abrir el inventario"],["Clic izquierdo","Elegir o usar un objeto"],["Clic derecho","Soltar un objeto"],["Esc","Pausa, cancelar o volver"]]
			if Progreso.tactil:
				filas=[["Joystick","Moverse y subir escaleras"],["Hasta el borde","Correr"],["A","Saltar"],["B","Golpear"],["X","Interactuar o recoger"],["Mochila","Abrir o cerrar inventario"],["Toque / pulsación larga","Usar o soltar un objeto"],["Arrastrar y soltar","Apuntar y lanzar"],["Cruz superior","Guardar objeto equipado"],["Pausa","Pausar el juego"]]
			for i in filas.size():
				letra(filas[i][0],717,202+65*i,440,59,32,MENTA)
				letra(filas[i][1],1180,202+65*i,590,59,32).horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
			boton("Volver",1045,878,420,87,volver,true)
	if Progreso.error_guardado:
		letra("No se pudo guardar en este equipo",480,1013,960,56,30,CREMA,9)
	if primero:
		primero.grab_focus()

func cambiar_tactil():
	Progreso.tactil=not Progreso.tactil
	Progreso.guardar()
	mostrar("opciones")

func alternar(bus,nombre):
	Progreso.alternar(bus)
	lienzo.get_node(bus).text=nombre+"   ·   "+("Sí" if Progreso.sonido[bus] else "No")

func mapas():
	Progreso.abrir_mapas=false
	panel(600,42,1240,996)
	letra("Elige un mapa",600,70,1240,108,66,ORO)
	var nota="%d de %d mapas superados" % [Progreso.superados,Progreso.MAPAS.size()]
	if Progreso.felicitacion:nota="¡Casona superada!   ·   Misi escapó de Titán-900"
	letra(nota,600,173,1240,56,31,MENTA)
	for i in Progreso.MAPAS.size():
		var activo=Progreso.disponible(i)
		var hecho=i<Progreso.superados
		var nuevo=activo and not hecho
		var y=255+i*105
		var b=boton("",660,y,1120,87,Progreso.jugar.bind(i),nuevo,32,not activo)
		b.name="Mapa"+str(i+1)
		b.accessibility_name=Progreso.MAPAS[i][0]
		var color=TINTA if nuevo else CREMA if activo else Color("b4c1d5")
		letra("%02d"%(i+1),673,y,90,87,33,color)
		letra(Progreso.MAPAS[i][0],780,y,660,87,36,color).horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
		var estado="Superado" if hecho else "Jugar" if activo else "Bloqueado" if Progreso.MAPAS[i][1]!="" else "Próximamente"
		letra(estado,1440,y,276,87,28,MENTA if hecho else color)
		b.draw.connect(dibujar_estado.bind(b,hecho,activo,color))
		if activo:primero=b
	boton("Volver",1010,900,420,88,volver)

func dibujar_estado(b,hecho,activo,color):
	var p=Vector2(1068,43)
	if hecho:
		b.draw_circle(p,23,MENTA)
		b.draw_polyline(PackedVector2Array([p+Vector2(-12,0),p+Vector2(-3,9),p+Vector2(13,-9)]),TINTA,6,true)
	elif activo:
		b.draw_colored_polygon(PackedVector2Array([p+Vector2(-9,-16),p+Vector2(15,0),p+Vector2(-9,16)]),color)
	else:
		b.draw_arc(p+Vector2(0,-5),11,PI,TAU,24,color,5,true)
		b.draw_rect(Rect2(p+Vector2(-16,-5),Vector2(32,25)),color)
		b.draw_circle(p+Vector2(0,5),4,TINTA)
