extends Node2D
## Instancia el efecto en el punto de origen. Los impactos se eliminan al terminar.
signal terminado
@export var textura: Texture2D
@export_enum("Pétalos", "Hojas", "Plumas", "Destellos", "Salpicadura", "Polvo", "Corazones", "Cristales", "Luciérnagas", "Ondas", "Alerta", "Eco") var tipo := 0
@export_range(1,80) var cantidad := 12
@export_range(0.1,20.0) var duracion := 1.0
@export var zona := Vector2(640,380)
@export var repetir := false
@export var automatico := true
@export var eliminar_al_terminar := true
var tiempo := 0.0
var activo := false
var semilla := 0.0

func _ready():
    set_process(false)
    if automatico: reproducir()

func reproducir():
    semilla = randf()*TAU
    tiempo = 0.0
    activo = true
    set_process(true)
    queue_redraw()

func _process(delta):
    tiempo += delta
    if not repetir and tiempo >= duracion:
        activo = false
        set_process(false)
        terminado.emit()
        if eliminar_al_terminar: queue_free()
    queue_redraw()

func _draw():
    if not activo: return
    var u = fmod(tiempo/duracion,1.0)
    if tipo >= 9:
        dibujar_trazo(u)
        return
    if not textura: return
    for i in cantidad:
        var a = i*2.4 + semilla
        var f = float(i)/cantidad
        var v = fmod(u+f,1.0) if repetir else clampf((u-f*0.18)/0.82,0.0,1.0)
        var brillo = sin(v*PI)
        var alfa = clampf(brillo*2.4,0.0,1.0)
        var p = Vector2.ZERO
        var tam = 16.0
        var giro = 0.0
        var r = 0.76 + 0.24*cos(a*3.4)
        match tipo:
            0,1:
                p = Vector2(sin(a)*zona.x*0.46 + 40*cos(v*TAU+a),zona.y*(v-0.5))
                giro = 1.5*sin(a+v*TAU) + v*3
                tam = (20.0 if tipo==0 else 31.0)*r
            2:
                p = Vector2(sin(a)*113*v, -260*r*v + 316*v*v)
                giro = sin(a+v*5)*1.8
                tam = 34.0*r
            3,7:
                p = Vector2.RIGHT.rotated(a)*(14+90*r*v)
                giro = a+v*3.0
                tam = 32.0*brillo*r
                if tipo==7: p.y += 85*v*v-60*v
            4:
                p = Vector2(107*sin(a)*v, -338*r*v*(1-v))
                giro = sin(a)*0.7
                tam = 19.0*r
            5:
                p = Vector2(sin(a)*82*v, -45*v*r)
                tam = 61.0*(0.2+v)*r
                alfa *= 1-v
            6:
                p = Vector2(53*sin(a)*v+9*cos(v*8+a), -135*v*r)
                giro = 0.32*sin(a+v*7)
                tam = 35.0*r*sqrt(maxf(brillo,0))
            8:
                p = Vector2(sin(a)*zona.x*0.44 + 36*cos(v*TAU+a),cos(a*3.1)*zona.y*0.4+22*sin(a+v*TAU*2))
                tam = 20.0*r
                alfa *= 0.76+0.24*sin(a+tiempo*4)
                draw_set_transform(p)
                for k in 5: draw_circle(Vector2.ZERO,6+k*4,Color(1,0.85,0.12,alfa*0.09))
        draw_set_transform(p,giro)
        var size = textura.get_size()*tam/maxf(textura.get_width(),textura.get_height())
        draw_texture_rect(textura,Rect2(-size*0.5,size),false,Color(1,1,1,alfa))

func dibujar_trazo(u):
    if tipo==10:
        draw_set_transform(Vector2(0,-16*sin(u*PI)),0,Vector2.ONE*(0.7+0.3*sin(PI*u)))
        for k in 2:
            var color = Color("572236") if k==0 else Color("ffdb57")
            color.a = minf(1,(1-u)*7)
            draw_line(Vector2(0,-45), Vector2(0,-18), color,16-7*k,true)
            draw_circle(Vector2(0,-4),8-3*k,color,true,-1,true)
        return
    for i in 3:
        var v = (u-i*0.14)/0.72
        if v <= 0 or v >= 1: continue
        if tipo==9:
            draw_set_transform(Vector2.ZERO,0,Vector2(1,0.22))
            draw_arc(Vector2.ZERO,12+82*v,0,TAU,64,Color(0.79,1,1,1-v),5,true)
        else:
            for lado in [0,PI]:
                draw_arc(Vector2.ZERO,20+98*v,lado-0.63,lado+0.63,32,Color(1,0.91,0.51,1-v),4,true)

