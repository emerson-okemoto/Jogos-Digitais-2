extends CharacterBody2D

# Referência ao nó filho AnimatedSprite2D para trocar animações e inverter o sprite.
@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

const SPEED = 300.0
const JUMP_VELOCITY = -400.0

func _physics_process(delta: float) -> void:
	# Gravidade
	# Se o pinguim não estiver no chão, aplica a gravidade da engine multiplicada por delta.
	if not is_on_floor():
		velocity += get_gravity() * delta

	# Pulo
	# Verifica se a ação 'jump' (Espaço / W / Seta Cima) foi pressionada enquanto está no chão.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Movimentação Horizontal
	# Retorna -1.0 (esquerda), 1.0 (direita) ou 0.0 (parado) com base em 'move_left' e 'move_right'.
	var direction := Input.get_axis("move_left", "move_right")
	if direction != 0.0:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, SPEED)

	# Inversão Horizontal do Sprite (flip_h)
	# Inverte o sprite quando o personagem muda de direção para a esquerda.
	if direction > 0.0:
		animated_sprite.flip_h = false
	elif direction < 0.0:
		animated_sprite.flip_h = true

	# Atualização das Animações
	# Atualiza a animação conforme o estado do pinguim (no chão ou no ar).
	if is_on_floor():
		if direction != 0.0:
			animated_sprite.play("walk")
		else:
			animated_sprite.play("idle")
	else:
		animated_sprite.play("jump")

	move_and_slide()
