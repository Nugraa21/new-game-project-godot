extends CharacterBody2D

# ==== Variabel utama ====
var speed: float = 32.0
var gravity: float = 980.0
var is_moving_left: bool = true

# ==== Node references ====
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var attack_area: Area2D = $AttackAreaEnemy       # Area untuk kasih damage
@onready var detection_area: Area2D = $DetectionArea      # Opsional: area lebih besar untuk deteksi player

# ==== Edge detection ====
var edge_check_offset: float = 16.0   # Jarak horizontal dari tengah ke titik cek
var floor_check_distance: float = 20.0  # Jarak ke bawah untuk cek lantai

func _ready() -> void:
	# Pastikan collision shape ada (debug kalau perlu)
	if not $CollisionShape2D:
		push_error("CollisionShape2D tidak ada pada enemy!")
	
	# Mulai animasi berjalan
	if animated_sprite:
		animated_sprite.play("move")
	
	# AttackArea harus aktif supaya bisa kasih damage
	if attack_area:
		attack_area.monitoring = true
		attack_area.monitorable = true
	
	# DetectionArea (jika ada) untuk trigger attack animation
	if detection_area:
		detection_area.monitoring = true

func _physics_process(delta: float) -> void:
	# Jika sedang animasi attack, stop gerak horizontal
	if animated_sprite and animated_sprite.animation == "attack":
		velocity.x = 0
		move_and_slide()
		return
	
	# ==== Gravitasi ====
	if not is_on_floor():
		velocity.y += gravity * delta
	else:
		velocity.y = 0
	
	# ==== Gerak horizontal ====
	velocity.x = -speed if is_moving_left else speed
	
	# Gerakkan karakter (Godot 4 pakai move_and_slide untuk CharacterBody2D)
	move_and_slide()
	
	# Flip sprite sesuai arah
	if animated_sprite:
		animated_sprite.flip_h = is_moving_left
	
	# ==== Deteksi tabrakan dinding ====
	if is_on_wall():
		_turn_around()
	
	# ==== Deteksi ujung platform (hanya saat di lantai) ====
	if is_on_floor():
		_check_edge()

# Fungsi cek ujung platform tanpa RayCast2D
func _check_edge() -> void:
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
	
	# Jika tidak ada lantai di depan → berbalik
	if result.is_empty():
		_turn_around()

# Fungsi balik arah
func _turn_around() -> void:
	is_moving_left = !is_moving_left
	# Sprite sudah di-flip di _physics_process, jadi cukup ini saja

# Optional: Trigger attack saat player masuk detection area
func _on_detection_area_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):  # Pastikan player di group "player"
		if animated_sprite and animated_sprite.has_animation("attack"):
			animated_sprite.play("attack")

func _on_detection_area_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		if animated_sprite:
			animated_sprite.play("move")

# Optional: Kembali ke move setelah animasi attack selesai
func _on_animated_sprite_2d_animation_finished() -> void:
	if animated_sprite.animation == "attack":
		animated_sprite.play("move")