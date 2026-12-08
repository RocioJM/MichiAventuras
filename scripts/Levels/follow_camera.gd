extends Camera2D

@onready var player = $"../Player"
@onready var x_inicial: float = global_position.x

# Called when the node enters the scene tree for the first time.
func _ready():
	pass
	#player = get_tree().get_first_node_in_group("player")

func _process(delta):
	global_position.x = maxf(x_inicial, player.global_position.x)
