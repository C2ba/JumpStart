extends Node

@onready var HolySlash = preload("res://scenes/holyslash.tscn") 
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _suga(User: Node2D) -> void:
	var cloned_HolySlash = HolySlash.instantiate()
	add_child(cloned_HolySlash)

	cloned_HolySlash.position = User.position + Vector2(0,-15)
	
	cloned_HolySlash._activate(User._getDirection())

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
