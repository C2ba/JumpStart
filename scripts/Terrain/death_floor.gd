extends Area2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	connect("area_entered", _on_area_entered)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	pass

func _on_area_entered(body: Node2D):
	var VictimNode = body.get_parent().get_parent()
	if VictimNode.name == "Player":
		VictimNode.get_node("CharacterBody2D")._takeDamage()
