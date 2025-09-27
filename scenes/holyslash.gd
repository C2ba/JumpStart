extends Node2D

var Active = false
var direction = -1
var SPEED = 3
@onready var slash_sprite = $AnimatedSprite2D
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

func _activate(dir: bool) -> void:
	Active = true
	self.visible = true
	
	if dir:
		slash_sprite.flip_h = true
	else:
		slash_sprite.flip_h = false
		direction = 1

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	position.x += direction * SPEED
