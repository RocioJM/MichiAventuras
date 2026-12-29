extends Sprite2D

var tween_lleno: Tween

signal objeto_seleccionado(indice: int)
signal objeto_soltado(indice: int)

@onready var grid_container = $GridContainer
const HUD = preload("res://assets/HUD.png")
const MAX_HUECOS = 4

var regiones = {
	"vacio": Rect2(57.188, 651.452, 112.32, 103.563),
	"llave": Rect2(283.638, 442.282, 113.854, 107.916),
	"manzana": Rect2(397.638, 442.256, 115.625, 107.916),
	"piedra": Rect2(513.538, 442.256, 115.625, 107.916),
	"lata": Rect2(631.21, 441.635, 115.625, 107.916),
	"raspa": Rect2(749.307, 439.918, 120.499, 112.142)
}

enum TipoInventario
{
	Jugador,
	Contenedor
}

var inventario: Array[String] = []
var tipo: TipoInventario = TipoInventario.Jugador

# Called when the node enters the scene tree for the first time.
func _ready():
	for i in range(MAX_HUECOS):
		var hueco = grid_container.get_child(i) as TextureRect

		hueco.texture = hueco.texture.duplicate()
		var icono = TextureRect.new()
		icono.name = "Icono"
		icono.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icono.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icono.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hueco.add_child(icono)
		icono.set_anchors_preset(Control.PRESET_FULL_RECT)
		icono.offset_left = 24
		icono.offset_right = -24
		icono.offset_top = 24
		icono.offset_bottom = -24

		hueco.mouse_filter = Control.MOUSE_FILTER_STOP
		hueco.gui_input.connect(_on_hueco_gui_input.bind(i))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func actualizar_inventario():
	for i in range(MAX_HUECOS):
		var hueco = grid_container.get_child(i) as TextureRect
		var atlasText = hueco.texture as AtlasTexture
		
		var tipo = inventario[i] if i < inventario.size() else "vacio"
		atlasText.region = regiones.get(tipo, regiones["vacio"])
		hueco.get_node("Icono").texture = Collectible.icono(tipo, get_tree().current_scene)

func _on_hueco_gui_input(event, indice):
	if event is InputEventMouseButton and event.pressed:
		if indice < inventario.size():
			if inventario[indice] != "vacio":

				if event.button_index == MOUSE_BUTTON_LEFT:
					objeto_seleccionado.emit(indice)
					get_viewport().set_input_as_handled() # Marcamos el evento de entrada actual como procesado.

				elif event.is_action_pressed("soltar_objeto"):
					if tipo == TipoInventario.Jugador:
						objeto_soltado.emit(indice)
						get_viewport().set_input_as_handled() # Marcamos el evento de entrada actual como procesado.
		
func parpadear_lleno():
	if tween_lleno and tween_lleno.is_running():
		return

	tween_lleno = create_tween()

	# Repetimos el parpadeo 3 veces.
	for i in range(3):
		tween_lleno.tween_property(self, "modulate", Color.RED, 0.15)
		tween_lleno.tween_property(self, "modulate", Color.WHITE, 0.15)
	
	var mariposa = get_tree().get_first_node_in_group("mariposa")
	if mariposa != null:
		mariposa.mostrar_aviso("inventario")
