extends Node2D

signal nivel_cambiado(fraccion: float)
signal salida_abierta

var estados := [0, 0, 0]
var nivel := 1.0
var apertura := 0.0
var activada := false
var tex := {}

func _ready():
    for nombre in ["marco","hoja","valvulas","luces","panel_base","soporte","palanca_movil","nivel","flotador","boca","rejilla_movil","manometro","aguja","base_engranajes","rueda"]:
        tex[nombre] = load("res://Mecanismos/" + nombre + ".png")

func girar(i: int):
    if i >= 0 and i < 3 and estados[i] < 2:
        estados[i] += 1
        queue_redraw()

func accionar():
    if nivel <= 0.0 and estados.count(2) == 3:
        activada = true

func reiniciar():
    estados.fill(0)
    activada = false
    apertura = 0.0
    nivel = 1.0
    nivel_cambiado.emit(nivel)
    queue_redraw()

func _process(delta):
    if estados.count(2) == 3 and nivel > 0.0:
        nivel = move_toward(nivel, 0.0, delta / 2.5)
        nivel_cambiado.emit(nivel)
        queue_redraw()
    if activada and apertura < 1.0:
        apertura = move_toward(apertura, 1.0, delta / 1.5)
        if apertura == 1.0:
            salida_abierta.emit()
        queue_redraw()

func _unhandled_input(event):
    if event is InputEventKey and event.pressed and not event.echo:
        match event.keycode:
            KEY_1, KEY_2, KEY_3: girar(event.keycode - KEY_1)
            KEY_SPACE: accionar()
            KEY_R: reiniciar()
    if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
        var p := get_local_mouse_position()
        for i in 3:
            if p.distance_to(Vector2(102 + i*160,160)) < 64:
                girar(i)
        if Rect2(506,92,160,160).has_point(p):
            accionar()

func rotar(nombre, centro, angulo):
    draw_set_transform(centro, angulo)
    draw_texture(tex[nombre], -tex[nombre].get_size()/2)
    draw_set_transform(Vector2.ZERO)

func _draw():
    draw_rect(Rect2(0,0,960,540), Color("183444"))
    var msg := "Gira cada válvula dos veces con 1, 2 y 3"
    if estados.count(2) == 3:
        msg = "Vaciando el depósito…" if nivel > 0 else "Pulsa espacio para accionar la palanca"
    if activada:
        msg = "Abriendo la compuerta…" if apertura < 1 else "Paso libre"
    draw_string(ThemeDB.fallback_font,Vector2(42,54),msg,-1,-1,24)
    draw_string(ThemeDB.fallback_font,Vector2(754,54),"R para reiniciar",-1,-1,18)
    draw_texture(tex.panel_base,Vector2(148,246))
    for i in 3:
        draw_texture_rect_region(tex.valvulas,Rect2(38+160*i,96,128,128),Rect2(estados[i]*128,i*128,128,128))
        draw_texture_rect_region(tex.luces,Rect2(164+64*i,260,64,64),Rect2(estados[i]*64,0,64,64))
    draw_rect(Rect2(727,145,170,192),Color("091825"))
    var dy := roundi(apertura*196)
    if dy < 196:
        draw_texture_rect_region(tex.hoja,Rect2(684,144,256,196-dy),Rect2(0,48+dy,256,196-dy))
    draw_texture(tex.marco,Vector2(684,96))
    draw_texture(tex.soporte,Vector2(506,92))
    rotar("palanca_movil",Vector2(586,172),-0.75+1.5*minf(1,apertura*5))
    draw_texture(tex.nivel,Vector2(530,295))
    draw_texture(tex.flotador,Vector2(554,439-120*nivel))
    draw_texture(tex.manometro,Vector2(330,360))
    rotar("aguja",Vector2(394,424),-2+4*nivel)
    draw_texture(tex.base_engranajes,Vector2(61,360))
    rotar("rueda",Vector2(117,424),apertura*TAU)
    rotar("rueda",Vector2(199,424),PI/12-apertura*TAU)
    draw_rect(Rect2(767,382,90,90),Color("091825"))
    var subida := roundi((1-nivel)*88)
    if subida < 88:
        draw_texture_rect_region(tex.rejilla_movil,Rect2(748,380,128,88-subida),Rect2(0,20+subida,128,88-subida))
    draw_texture(tex.boca,Vector2(748,360))
    if nivel > 0:
        draw_rect(Rect2(0,540-100*nivel,960,100*nivel),Color("409e7999"))
        draw_line(Vector2(0,540-100*nivel),Vector2(960,540-100*nivel),Color("bde77a"),3)
