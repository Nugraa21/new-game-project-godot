extends CharacterBody2D

# Variabel Pengaturan
@export var speed = 50.0
@export var gravity = 900.0 # Kekuatan gravitasi
@export var health = 100

@onready var sprite = $AnimatedSprite2D

var player = null
var player_in_attack_range = false
var is_dead = false

func _physics_process(delta):
    # 1. Tambahkan Gravitasi (Selalu jalan setiap frame)
    if not is_on_floor():
        velocity.y += gravity * delta
    else:
        velocity.y = 0 # Reset velocity saat di tanah

    if is_dead:
        move_and_slide()
        return

    # 2. Logika Pergerakan & Animasi
    if player:
        if player_in_attack_range:
            # Berhenti dan serang
            velocity.x = 0
            sprite.play("attack")
        else:
            # Kejar player secara horizontal (sumbu X saja)
            var direction = (player.global_position.x - global_position.x)
            direction = sign(direction) # Menghasilkan 1 (kanan) atau -1 (kiri)
            
            velocity.x = direction * speed
            sprite.play("walk")
            sprite.flip_h = direction < 0
    else:
        # Diam jika tidak ada player
        velocity.x = move_toward(velocity.x, 0, speed)
        sprite.play("idle")

    # 3. Gerakkan karakter
    move_and_slide()

# --- Signal Detection Area ---
func _on_detection_area_body_entered(body):
    # Mencari apakah yang masuk area punya script player atau nama player
    if body.name.to_lower() == "player" or body.is_in_group("player"):
        print("Player terdeteksi!") # Ini akan muncul di Output bawah jika berhasil
        player = body

func _on_detection_area_body_exited(body):
    if body == player:
        print("Player keluar area")
        player = null

# --- Signal Attack Range ---
func _on_attack_range_body_entered(body):
    if body.name == "player":
        player_in_attack_range = true

func _on_attack_range_body_exited(body):
    if body.name == "player":
        player_in_attack_range = false
