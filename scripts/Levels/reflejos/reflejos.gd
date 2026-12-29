extends Node2D

signal nido_iluminado
@export var pasos_iniciales := Vector3i(6,7,5)
@onready var cristales := [$Cristal1, $Cristal2, $Cristal3]
var pasos := [0,0,0]
var animando := false
var resuelto := false
var activos := 0
var tiempo := 0.0
var cerca := -1

func _ready():
    for i in 3:
        pasos[i] = posmod(pasos_iniciales[i],8)
        cristales[i].rotation = destino(i) + pasos[i]*PI/4
    actualizar()

func destino(i):
    var objetivo = cristales[i+1] if i<2 else $Receptor
    return (objetivo.position-cristales[i].position).angle()

func girar(i: int):
    if resuelto or animando or i<0 or i>=3: return
    animando = true
    var c = cristales[i]
    var tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
    tween.tween_property(c,"rotation",c.rotation+PI/4,0.19)
    await tween.finished
    pasos[i] = (pasos[i]+1)%8
    animando = false
    actualizar()

func actualizar():
    activos = 0
    for i in 3:
        if pasos[i] != 0: break
        activos += 1
    if activos == 3 and not resuelto:
        resuelto = true
        $Barrera/Colision.set_deferred("disabled",true)
        $Barrera.hide()
        $Lente.show()
        $Pista.hide()
        nido_iluminado.emit()

func _process(dt):
    tiempo += dt
    cerca = -1
    if not resuelto:
        var p = get_tree().get_first_node_in_group("player")
        if p and not p.get("descansando") and not p.get("reapareciendo") and not p.get("interactuando"):
            var local = to_local(p.global_position)
            for i in 3:
                if absf(local.x-cristales[i].position.x)<78 and absf(local.y+44)<80:
                    cerca = i
                    break
        $Pista.visible = cerca >= 0
        if cerca >= 0:
            $Pista.position = cristales[cerca].position+Vector2(-20,-102+3*sin(tiempo*3))
            if Input.is_action_just_pressed("inspeccionar"): girar(cerca)
    queue_redraw()

func haz(a: Vector2, b: Vector2, color: Color):
    for ancho in [23,13,7]:
        draw_line(a,b,Color(color,0.1 if ancho>7 else 0.65),ancho,true)
    draw_line(a,b,Color("fffbe1"),2.6,true)
    for i in 4:
        var centro = a.lerp(b,fmod(tiempo*0.52+i*0.25,1.0))
        draw_circle(centro,3.8,Color(1,1,0.8,0.92))

func _draw():
    if not is_node_ready(): return
    var oro = Color("ffbe36")
    var luz = Color("58faff") if not resuelto else oro
    for c in cristales:
        var pie = Vector2(c.position.x,-32)
        draw_line(pie,c.position,Color("492639"),25,true)
        draw_line(pie,c.position,Color("bb7937"),20,true)
        draw_line(pie,c.position,Color("205461"),13,true)
    haz($Sol.position,cristales[0].position,oro)
    for i in 3:
        if i > activos: break
        var c = cristales[i]
        var meta = cristales[i+1] if i<2 else $Receptor
        var largo = c.position.distance_to(meta.position) if i<activos else 122.0
        var final = c.position + Vector2.RIGHT.rotated(c.rotation)*largo
        haz(c.position,final,luz)
        draw_circle(c.position,59+sin(tiempo*4)*3,Color(luz,0.30))
    if resuelto:
        for i in 18:
            var u = fmod(tiempo*0.45+i/18.0,1.0)
            draw_circle($Receptor.position+Vector2.RIGHT.rotated(i*2.4+tiempo*0.4)*(66+u*51),3*(1-u),Color("fff99c"))
        draw_circle($Receptor.position,87,Color(1,0.84,0.23,0.27))
    else:
        haz($Barrera.position+Vector2(0,-190),$Barrera.position+Vector2(0,95),Color("fa597c"))


