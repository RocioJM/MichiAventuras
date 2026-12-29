@tool
extends Node2D

@export var superficie: Texture2D
@export var profundidad: Texture2D
@export_range(1, 20000, 1, "or_greater") var ancho: int = 1024
@export_range(0, 10000, 1, "or_greater") var altura: int = 192
@export_range(1, 30) var fps: int = 10

var tiempo := 0.0
var cuadros: Array[ImageTexture] = []
var origen: Texture2D
var anterior := Vector3i(-1, -1, -1)
var indice := 0

func _ready() -> void:
    texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED

func _process(delta: float) -> void:
    if superficie == null or profundidad == null:
        return
    if origen != superficie:
        var imagen := superficie.get_image()
        if imagen == null:
            return
        if imagen.is_compressed():
            imagen.decompress()
        cuadros.clear()
        for i in range(8):
            var zona := Rect2((i % 4) * 256, (i >> 2) * 64, 256, 64)
            cuadros.append(ImageTexture.create_from_image(imagen.get_region(zona)))
        origen = superficie
        anterior.x = -1
    tiempo = fmod(tiempo + delta * fps, 8.0)
    indice = int(tiempo)
    var actual := Vector3i(indice, ancho, altura)
    if actual != anterior:
        anterior = actual
        queue_redraw()

func _draw() -> void:
    if cuadros.size() != 8 or profundidad == null or altura <= 0:
        return
    var alto := altura + 12
    draw_texture_rect(cuadros[indice], Rect2(0, -alto, ancho, mini(alto, 64)), true)
    if alto > 64:
        draw_texture_rect(profundidad, Rect2(0, 64 - alto, ancho, alto - 64), true)
