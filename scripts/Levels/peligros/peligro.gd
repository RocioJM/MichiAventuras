extends Area2D

@export_enum("Espinas", "Aspersor", "Fruto") var tipo := 0
@export_range(0.0, 10.0) var desfase := 0.0
@export_range(0.5, 10.0) var pausa := 2.2
@export_range(0.3, 5.0) var duracion := 1.35
@export_range(120, 600) var altura_caida := 305
@export var automatico := true
var activo := false
var reloj := 0.0
var jugando := false
var chorro := 0.0
var progreso := 0.0
var sombra := 0.0
var golpeados := {}
var enfriamiento := 0.0

func _ready():
    reloj = -desfase
    jugando = automatico or tipo == 0

func lanzar():
    if tipo == 0 or (jugando and not automatico): return
    jugando = true
    reloj = 0.0
    golpeados.clear()

func _physics_process(dt):
    if not jugando: return
    reloj += dt
    enfriamiento -= dt
    if reloj < 0: return
    if tipo == 0:
        activo = true
    else:
        var aviso = 0.8
        var tiempo = duracion if tipo == 1 else sqrt(2.0 * altura_caida / 1200.0)
        var fin = aviso + tiempo
        progreso = clampf((reloj-aviso)/tiempo, 0.0, 1.0)
        activo = reloj >= aviso and reloj < fin
        if tipo == 1:
            chorro = smoothstep(0.0,0.12,reloj-aviso) * (1.0-smoothstep(fin-0.12,fin,reloj))
            $Imagen.modulate = Color(1.35,1.15,0.7) if reloj < aviso else Color.WHITE
            $Zona.position.y = -62.0 - 84.0 * chorro
            $Zona.scale.y = maxf(0.001, chorro)
            activo = activo and chorro > 0.12
        else:
            sombra = clampf(reloj / aviso,0.0,1.0) if reloj < fin else 0.0
            $Imagen.visible = activo
            $Imagen.position.y = -20.0 - altura_caida*(1.0-progreso*progreso)
            $Imagen.rotation = progreso * 3.2
            $Zona.position.y = $Imagen.position.y
        if reloj >= fin + (pausa if automatico else 0.0):
            jugando = automatico
            golpeados.clear()
            reloj = 0.0
        queue_redraw()
    if not activo or enfriamiento > 0: return
    for p in get_overlapping_bodies():
        if not p.is_in_group("player") or not p.has_method("recibir_daño"): continue
        if p.get("descansando") or p.get("reapareciendo") or p.get("invulnerable"): continue
        if tipo != 0 and golpeados.has(p.get_instance_id()): continue
        p.recibir_daño("peligroEscenario")
        if tipo == 0: enfriamiento = 0.9
        else: golpeados[p.get_instance_id()] = true

func _draw():
    if tipo == 2 and sombra > 0:
        draw_set_transform(Vector2(0,-2),0,Vector2(1,0.25))
        draw_circle(Vector2.ZERO,14+22*sombra,Color(0.14,0.04,0.14,0.63))
        draw_arc(Vector2.ZERO,36.0,0,TAU*sombra,48,Color("ffb849"),4,true)
    if tipo != 1 or reloj < 0: return
    var fuente = Vector2(0,-65)
    if reloj < 0.8:
        for i in 3:
            var u = fmod(reloj*2.7 + i/3.0,1.0)
            draw_circle(fuente+Vector2((i-1)*9*u,-68*u*(1-u)),3,Color("91f7ff"))
    if chorro <= 0.01: return
    for i in range(-2,3):
        var linea = PackedVector2Array()
        for j in 17:
            var t = j/16.0
            linea.append(fuente + Vector2(i*(4+t*t*10)+sin(t*12-reloj*17+i)*t*2,-chorro*(168-abs(i)*12)*t))
        draw_polyline(linea,Color(0.03,0.63,0.89,0.68),12,true)
        draw_polyline(linea,Color(0.52,0.99,1,0.9),4,true)
    for i in 24:
        var f = fmod(reloj*2.1+i/24.0,1.0)
        var punto = fuente+Vector2(sin(i*42.0)*(7+34*f),-chorro*168*(1.0-pow(2*f-1,2)))
        draw_circle(punto,2+i%3,Color("ddffff"))

