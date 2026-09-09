extends CharacterBody2D


enum PlayerState {
	IDLE,
	WALK,
	JUMP,
	DUCK
}


@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D


const SPEED = 150.0
const JUMP_VELOCITY = -300.0
const MAX_JUMPS = 3

const DUCK_SCALE_Y = 0.5
const DUCK_POSITION_Y = 3.0


var status: PlayerState

var direction = 0.0
var jump_count = 0

var original_scale = Vector2.ZERO
var original_position_y = 0.0


func _ready() -> void:
	# Guarda os valores originais do colisor.
	original_scale = collision_shape.scale
	original_position_y = collision_shape.position.y

	go_to_idle_state()


func _physics_process(delta: float) -> void:
	# Aplica gravidade enquanto o personagem está no ar.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Executa o comportamento do estado atual.
	match status:
		PlayerState.IDLE:
			idle_state()

		PlayerState.WALK:
			walk_state()

		PlayerState.JUMP:
			jump_state()

		PlayerState.DUCK:
			duck_state()

	move_and_slide()


# --------------------------------------------------
# TROCA DE ESTADOS
# --------------------------------------------------

func go_to_idle_state() -> void:
	status = PlayerState.IDLE
	animated_sprite.play("idle")


func go_to_walk_state() -> void:
	status = PlayerState.WALK
	animated_sprite.play("walk")


func go_to_jump_state() -> void:
	status = PlayerState.JUMP
	jump_count += 1

	animated_sprite.play("jump")
	velocity.y = JUMP_VELOCITY


func go_to_duck_state() -> void:
	status = PlayerState.DUCK
	animated_sprite.play("duck")

	velocity.x = 0.0

	collision_shape.scale.y = DUCK_SCALE_Y
	collision_shape.position.y = DUCK_POSITION_Y


func exit_from_duck_state() -> void:
	collision_shape.scale = original_scale
	collision_shape.position.y = original_position_y


# --------------------------------------------------
# ESTADOS
# --------------------------------------------------

func idle_state() -> void:
	handle_movement()

	if not is_zero_approx(velocity.x):
		go_to_walk_state()
		return

	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return

	if Input.is_action_pressed("duck"):
		go_to_duck_state()
		return


func walk_state() -> void:
	handle_movement()

	if is_zero_approx(velocity.x):
		go_to_idle_state()
		return

	if Input.is_action_just_pressed("jump"):
		go_to_jump_state()
		return


func jump_state() -> void:
	handle_movement()

	# Permite novos pulos enquanto não atingir o limite.
	if Input.is_action_just_pressed("jump") and jump_count < MAX_JUMPS:
		go_to_jump_state()
		return

	# Ao tocar no chão, reinicia o contador de pulos.
	if is_on_floor():
		jump_count = 0

		if is_zero_approx(velocity.x):
			go_to_idle_state()
			return
		else:
			go_to_walk_state()
			return


func duck_state() -> void:
	update_direction()

	# Continua agachado enquanto a tecla estiver pressionada.
	if not Input.is_action_pressed("duck"):
		exit_from_duck_state()
		go_to_idle_state()
		return


# --------------------------------------------------
# MOVIMENTAÇÃO
# --------------------------------------------------

func handle_movement() -> void:
	update_direction()

	if direction != 0.0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)


func update_direction() -> void:
	direction = Input.get_axis("move_left", "move_right")

	if direction < 0.0:
		animated_sprite.flip_h = true

	elif direction > 0.0:
		animated_sprite.flip_h = false
