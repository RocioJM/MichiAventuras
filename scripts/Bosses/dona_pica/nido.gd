extends Node2D

## Asigna el nodo del puzle Reflejos si está en otra rama del árbol.
@export var reflejos: Node2D
@export var alinear_con_receptor := true
@export var encendido := false
var tiempo := 0.0

func _ready():
    if not reflejos:
        for nodo in get_parent().get_children():
            if nodo.has_signal("nido_iluminado"):
                reflejos = nodo
                break
    if reflejos and reflejos.has_signal("nido_iluminado"):
        reflejos.connect("nido_iluminado", iluminar)
        if alinear_con_receptor and reflejos.has_node("Receptor"):
            var receptor = reflejos.get_node("Receptor")
            global_position = receptor.global_position
            receptor.hide()
        if reflejos.get("resuelto"): encendido = true
    if encendido: iluminar()

func iluminar():
    encendido = true
    if reflejos and reflejos.has_node("Lente"): reflejos.get_node("Lente").hide()
    queue_redraw()

func _process(delta):
    if not encendido: return
    tiempo += delta
    queue_redraw()

func _draw():
    if not encendido: return
    var radio = 24.0 + 1.2*sin(tiempo*4)
    for i in range(8,0,-1):
        draw_circle(Vector2.ZERO, radio+i*5, Color(1.0,0.69,0.08,0.065))
    draw_circle(Vector2.ZERO,radio,Color("ffb01c"),true,-1,true)
    draw_circle(Vector2.ZERO,radio*0.78,Color("ffdf62"),true,-1,true)
    var estrella = PackedVector2Array()
    for i in 8:
        estrella.append(Vector2.RIGHT.rotated(i*PI/4+tiempo*0.32)*(17 if i%2==0 else 6))
    draw_colored_polygon(estrella,Color("fffde2"))
    for i in 15:
        var t = fmod(tiempo*0.52+i/15.0,1.0)
        var punto = Vector2.RIGHT.rotated(i*2.4+tiempo*0.3)*(36+80*t)
        draw_circle(punto,2.7*(1-t),Color(1.0,0.96,0.6,1-t))

