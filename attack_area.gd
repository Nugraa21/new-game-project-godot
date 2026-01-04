extends Area2D

@export var damage := 2

func _ready() -> void:
	monitoring = false
	
func _on_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage(damage)
