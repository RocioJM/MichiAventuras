extends Button

@onready var jugador = get_parent().get_parent().get_node("Player")

func _ready():
	name = "Pausa"
	text = "   Pausa"
	accessibility_name = "Pausar y abrir el menú"
	focus_mode = Control.FOCUS_NONE
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
	set_anchors_preset(Control.PRESET_TOP_RIGHT)
	size = Vector2(193,76)
	position = Vector2(get_viewport_rect().size.x-231,34)
	add_theme_font_override("font",preload("res://assets/fonts/MichiNube.ttf"))
	add_theme_font_size_override("font_size",34)
	for estado in ["normal","hover","pressed"]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = Color("19233fde") if estado=="normal" else Color("374c73")
		estilo.set_border_width_all(3)
		estilo.border_color = Color("ffcf78")
		estilo.set_corner_radius_all(32)
		add_theme_stylebox_override(estado,estilo)
		add_theme_color_override("font_color" if estado=="normal" else "font_"+estado+"_color",Color("fff3d4"))
	pressed.connect(Progreso.pausar_partida.bind(true))

func _process(_delta):
	visible = not (jugador.interactuando or jugador.descansando or jugador.reapareciendo)

func _draw():
	for x in [25,40]:
		draw_rect(Rect2(x,23,9,30),Color("ffd16c"))

