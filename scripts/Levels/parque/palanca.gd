extends Node2D
var tirada := false

func activar():
    tirada = true
    queue_redraw()

func _draw():
    var punta = Vector2(-22 if tirada else 22,-50)
    for ancho in [12,6]:
        draw_line(Vector2.ZERO,punta,Color("422734") if ancho==12 else Color("ffc357"),ancho,true)
    draw_circle(punta,13,Color("492638"))
    draw_circle(punta,10,Color("57eead" if tirada else "fa5241"))
    draw_circle(punta-Vector2(3,3),3,Color("fff3c9"))
    draw_rect(Rect2(-23,-14,46,15),Color("204448"))
    draw_rect(Rect2(-23,-14,46,15),Color("fec467"),false,3)

