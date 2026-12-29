extends Node2D
var segundos := 0.0

func _process(delta):
    segundos += delta
    $Agua.material.set_shader_parameter("segundos", segundos)
    queue_redraw()

func _draw():
    for i in 23:
        var y = 274.0 - fmod(i*43.0 + segundos*(11+i%6), 253.0)
        var x = 28.0 + fmod(131.0*i, 964.0) + 6.0*sin(i+segundos*1.8)
        var r = 1.8 + i%4
        draw_arc(Vector2(x,y),r,0,TAU,16,Color(0.7,1,1,0.42),1,true)
        draw_circle(Vector2(x-r*0.4,y-r*0.5),r*0.29,Color(1,1,0.92,0.78))

