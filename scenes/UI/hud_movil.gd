@tool
extends Control

const FUENTE = preload("res://assets/fonts/MichiNube.ttf")
const TINTA = Color("19233f")
const CREMA = Color("fff3d4")
const ORO = Color("ffd16c")
const PALANCA = Vector2(182,895)
const CENTROS = {"ui_accept":Vector2(1740,893),"golpear":Vector2(1526,911),"inspeccionar":Vector2(1644,701),"inventario":Vector2(1648,103),"pausa":Vector2(1810,103)}
const RADIOS = [99,85,84,66,63]
const COLORES = [Color("81edaf"),Color("ff8979"),Color("82caff"),ORO,ORO]
const EJES = ["left","right","up","down","correr"]
var dedos := {}
var pulsadas := {}
var eje := Vector2.ZERO
var p
var aviso
var raton: InputEventMouseButton
var inicio_hueco := 0
var inventario_abierto := false
var equipado := false
var pelicula := false

func _ready():
	if Engine.is_editor_hint(): return
	p=get_parent().get_parent().get_node("Player")
	aviso=get_parent().get_parent().get_node_or_null("UI_Layer/Aviso")
	process_priority=100
	# El ratón emulado por Android también dispararía golpear al tocar cualquier botón.
	for e in InputMap.action_get_events("golpear"):
		if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
			raton=e
			InputMap.action_erase_event("golpear",e)
			break

func _exit_tree():
	if Engine.is_editor_hint(): return
	limpiar()
	if raton and not InputMap.action_has_event("golpear",raton):
		InputMap.action_add_event("golpear",raton)

func _notification(what):
	if Engine.is_editor_hint(): return
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_PAUSED]:
		limpiar()

func limpiar():
	for a in pulsadas.keys(): activar(a,false)
	dedos.clear()
	eje=Vector2.ZERO
	if is_instance_valid(p): p.puntero_tactil=null
	queue_redraw()

func activar(a,estado):
	if estado==pulsadas.has(a): return
	if estado:
		Input.action_press(a)
		pulsadas[a]=true
	else:
		Input.action_release(a)
		pulsadas.erase(a)
	queue_redraw()

func mover(pos):
	eje=((pos-PALANCA)/119.0).limit_length()
	var valores=[eje.x < -0.22,eje.x > 0.22,eje.y < -0.28,eje.y > 0.28,absf(eje.x)>0.80]
	for i in EJES.size(): activar(EJES[i],valores[i])
	queue_redraw()

func _process(_dt):
	if Engine.is_editor_hint(): return
	var nivel=get_parent().get_parent()
	var cine=is_instance_valid(nivel.get("pelicula")) and nivel.get("pelicula").is_playing()
	var ocupado=p.objeto_equipado!=""
	var mostrar=cine or not (p.descansando or p.reapareciendo or p.interactuando)
	if ocupado!=equipado or cine!=pelicula or visible!=mostrar:
		limpiar()
		equipado=ocupado
		pelicula=cine
		visible=mostrar
	if p.panel_inventario.visible!=inventario_abierto:
		limpiar()
		inventario_abierto=p.panel_inventario.visible
		if inventario_abierto: p.panel_inventario.z_index=100
	if inventario_abierto:
		p.panel_inventario.transform=p.get_global_transform_with_canvas().affine_inverse()*Transform2D(0.0,Vector2(960,540)).scaled_local(Vector2.ONE*1.35)
	if aviso and aviso.visible and aviso.text!="":
		aviso.text=get_node("/root/Progreso").texto_movil(aviso.text)

func _input(e):
	if Engine.is_editor_hint() or not visible or get_tree().paused: return
	var mouse=e is InputEventMouseButton or e is InputEventMouseMotion
	if not mouse and not (e is InputEventScreenTouch or e is InputEventScreenDrag): return
	if mouse and e.device==InputEvent.DEVICE_ID_EMULATION:
		if p.panel_inventario.visible or equipado: get_viewport().set_input_as_handled()
		return
	if e is InputEventMouseButton and e.button_index!=MOUSE_BUTTON_LEFT: return
	var id=-1 if mouse else e.index
	var pos=e.position
	if e is InputEventMouseMotion or e is InputEventScreenDrag:
		if not dedos.has(id): return
		if dedos[id]=="mover": mover(pos)
		if dedos[id]=="apuntar": p.puntero_tactil=pos
	elif e.pressed:
		var accion=buscar(pos)
		if accion=="" and mouse and not pelicula: accion="golpear"
		if accion=="": return
		if not dedos.values().has(accion):
			dedos[id]=accion
			match accion:
				"mover": mover(pos)
				"pausa":
					limpiar()
					if pelicula: get_parent().get_parent().volver()
					elif equipado:
						if not p.equipando: p.desequipar_objeto()
					else: get_node("/root/Progreso").pausar_partida()
				"apuntar": p.puntero_tactil=pos
				"panel": pass
				_:
					if accion.begins_with("hueco"): inicio_hueco=Time.get_ticks_msec()
					else: activar(accion,true)
	else:
		if not dedos.has(id): return
		var accion=dedos[id]
		dedos.erase(id)
		var cancelar=e.canceled
		match accion:
			"mover": mover(PALANCA)
			"apuntar":
				if not cancelar and p.objeto_equipado in ["piedra","lata","hueso"] and not p.equipando:
					p.lanzar_piedra(p.get_canvas_transform().affine_inverse()*pos)
				p.puntero_tactil=null
			"panel": pass
			_:
				if accion.begins_with("hueco"):
					if not cancelar and p.panel_inventario.visible and buscar(pos)==accion:
						var i=int(accion.right(1))
						if i<p.inventario.size():
							if Time.get_ticks_msec()-inicio_hueco>=550: p.panel_inventario.objeto_soltado.emit(i)
							else: p.panel_inventario.objeto_seleccionado.emit(i)
				else: activar(accion,false)
	get_viewport().set_input_as_handled()

func buscar(pos):
	var i=0
	for a in CENTROS:
		if pos.distance_to(CENTROS[a])<=RADIOS[i]+12:
			if a=="pausa": return a
			if not pelicula and not equipado and (not p.panel_inventario.visible or a=="inventario"): return a
			return "panel"
		i+=1
	if pelicula: return ""
	if p.panel_inventario.visible:
		for slot in p.panel_inventario.grid_container.get_children():
			if Rect2(Vector2.ZERO,slot.size).has_point(slot.get_global_transform_with_canvas().affine_inverse()*pos):
				return "hueco"+str(slot.get_index())
		return "panel"
	if equipado:
		if not p.equipando and p.objeto_equipado in ["piedra","lata","hueso"]: return "apuntar"
		return "panel"
	if pos.distance_to(PALANCA)<178: return "mover"
	return ""

func disco(c,r,color,activo):
	var base=c+Vector2(0,7)
	draw_circle(base,r+5,TINTA,true,-1,true)
	draw_circle(c,r,CREMA,true,-1,true)
	draw_circle(c,r-5,color.darkened(0.28),true,-1,true)
	draw_circle(c-Vector2(0,4),r-9,color.lightened(0.18) if activo else color,true,-1,true)
	draw_arc(c-Vector2(0,4),r-16,3.8,5.25,32,Color(1,1,1,0.55),6,true)

func _draw():
	if not equipado and not pelicula and not inventario_abierto:
		draw_circle(PALANCA,149,Color("16203985"),true,-1,true)
		draw_arc(PALANCA,144,0,TAU,100,Color("ffeabcbb"),5,true)
		for i in 4:
			var v=Vector2.UP.rotated(i*PI/2)
			var o=v.orthogonal()*17
			draw_colored_polygon([PALANCA+v*133,PALANCA+v*109+o,PALANCA+v*109-o],CREMA)
		var c=PALANCA+eje*85
		disco(c,70,ORO,eje!=Vector2.ZERO)
		draw_circle(c+Vector2(0,12),23,TINTA,true,-1,true)
		for lado in [-1,1]:
			for punto in [Vector2(16,21),Vector2(14,-31),Vector2(37,-12)]:
				draw_circle(c+punto*Vector2(lado,1),14 if punto.y>0 else 11,TINTA,true,-1,true)
	for i in 5:
		if (equipado or pelicula) and i!=4: continue
		if inventario_abierto and i<3: continue
		var a=CENTROS.keys()[i]
		var c=CENTROS[a]
		var r=RADIOS[i]
		var activo=pulsadas.has(a)
		if activo: r*=0.91
		disco(c,r,COLORES[i],activo)
		if i<3:
			var tam=roundi(r*1.04)
			var y=(FUENTE.get_ascent(tam)-FUENTE.get_descent(tam))/2
			draw_string(FUENTE,c+Vector2(-r,y-4),["A","B","X"][i],HORIZONTAL_ALIGNMENT_CENTER,2*r,tam,TINTA)
		elif i==3:
			draw_arc(c+Vector2(0,-23),14,PI,TAU,22,TINTA,7,true)
			var s=StyleBoxFlat.new()
			s.set_corner_radius_all(14)
			s.bg_color=TINTA
			draw_style_box(s,Rect2(c-Vector2(29,27),Vector2(58,55)))
			draw_line(c+Vector2(-19,3),c+Vector2(19,3),ORO,5,true)
			draw_circle(c+Vector2(10,9),4,ORO)
		elif pelicula:
			draw_colored_polygon([c+Vector2(-22,-29),c+Vector2(14,-3),c+Vector2(-22,23)],TINTA)
			draw_rect(Rect2(c+Vector2(16,-28),Vector2(9,50)),TINTA)
		elif equipado:
			for k in [-1,1]: draw_line(c+Vector2(-19,19*k),c+Vector2(19,-19*k),TINTA,11,true)
		else:
			for x in [-21,7]: draw_rect(Rect2(c+Vector2(x,-29),Vector2(14,50)),TINTA)
