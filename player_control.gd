extends CharacterBody2D

@export var speed: float = 32.0
@export var damage: int = 2
var is_attacking: bool = false
var is_moving_left: bool = true
var gravity: float = 0.0

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_area: Area2D = $AttackAreaEnemy

# Edge detection
var edge_check_offset: float = 16.0
var floor_check_distance: float = 20.0

func _ready() -> void:
	gravity = float(ProjectSettings.get_setting("physics/2d/default_gravity"))
	
	if animated_sprite:
		animated_sprite.play("move")
		animated_sprite.animation_finished.connect(_on_animation_finished)
	
	attack_area.monitoring = false
	attack_area.body_entered.connect(_on_attack_area_body_entered)

func _physics_process(delta: float) -> void:
	# Skip movement kalau sedang attacking
	if is_attacking:
		velocity.x = 0.0
		move_and_slide()
		return
	
	# Gravity
	if not is_on_floor():
		velocity.y += gravity * delta
	
	# Horizontal movement (patrol)
	velocity.x = -speed if is_moving_left else speed
	
	# Flip sprite
	if animated_sprite:
		animated_sprite.flip_h = is_moving_left
	
	# Play move anim
	if animated_sprite and animated_sprite.animation != "move":
		animated_sprite.play("move")
	
	move_and_slide()
	
	# Wall & edge detection (hanya saat di lantai dan tidak attacking)
	if is_on_wall() or (is_on_floor() and _check_edge()):
		_turn_around()

func attack(attacker_body: Node2D) -> void:
	is_attacking = true
	velocity.x = 0.0
	attack_area.monitoring = true
	
	# Flip sprite menghadap player
	if animated_sprite and attacker_body:
		animated_sprite.flip_h = attacker_body.global_position.x < global_position.x
	
	animated_sprite.play("attack")

func _on_attack_area_body_entered(body: Node2D) -> void:
	if not body.is_in_group("player"):
		return
	
	if is_attacking:
		# Kasih damage kalau sudah mulai attack
		body.take_damage(damage)
		print("Enemy dealt ", damage, " damage to player!")
	else:
		# Mulai attack kalau player masuk area
		attack(body)

func _on_animation_finished() -> void:
	if animated_sprite.animation == "attack":
		is_attacking = false
		attack_area.monitoring = false
		animated_sprite.play("move")

func _check_edge() -> bool:
	var check_pos: Vector2 = global_position
	if is_moving_left:
		check_pos += Vector2(-edge_check_offset, floor_check_distance)
	else:
		check_pos += Vector2(edge_check_offset, floor_check_distance)
	
	var space_state = get_world_2d().direct_space_state
	var query = PhysicsPointQueryParameters2D.new()
	query.position = check_pos
	query.collision_mask = collision_mask
	
	var result = space_state.intersect_point(query)
	return result.is_empty()  # Return true kalau edge detected (no floor)

func _turn_around() -> void:
	is_moving_left = !is_moving_left
	print("Enemy turned around! Moving left: ", is_moving_left)