extends Area2D

@export var damage: int = 2

func _ready() -> void:
	monitoring = true
	monitorable = true

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage)
		print("Enemy dealt ", damage, " damage to ", body.name)