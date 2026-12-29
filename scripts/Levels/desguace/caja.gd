extends Sprite2D
const PREMIO = preload("res://scenes/Colectibles/collectible.tscn")
@export_enum("manzana","llave") var contenido := "manzana"
var rota := false

func _ready():
    if contenido == "llave":
        texture = preload("res://assets/Level3/objetos/caja_agrietada.png")

func romper():
    if rota:
        return
    rota = true
    remove_from_group("cajas")
    texture = preload("res://assets/Level3/objetos/caja_agrietada.png")
    await get_tree().create_timer(0.12).timeout
    texture = preload("res://assets/Level3/objetos/caja_rota.png")
    var objeto = PREMIO.instantiate()
    objeto.tipo_objeto = contenido
    objeto.position = get_parent().get_parent().to_local(global_position) - Vector2(0,20)
    objeto.linear_velocity = Vector2(0,-155)
    objeto.z_index = 4
    get_parent().get_parent().add_child(objeto)

