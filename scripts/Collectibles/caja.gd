extends Node2D

@export var explosion_scene: PackedScene

# Called when the node enters the scene tree for the first time.
func _ready():
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func romper():
	var explosion_instance = explosion_scene.instantiate()
	add_sibling(explosion_instance) #Añade como hermano y no como hijo
	explosion_instance.position = position
	queue_free()
