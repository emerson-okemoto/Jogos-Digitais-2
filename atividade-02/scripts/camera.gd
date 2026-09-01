extends Camera2D

@export var target: Node2D

func _ready() -> void:
	buscar_alvo()
	if target:
		global_position = target.global_position

func buscar_alvo() -> void:
	if not target:
		var players = get_tree().get_nodes_in_group("player")
		if players.size() > 0:
			target = players[0]
		else:
			push_error("Player não encontrado no grupo 'player'!")

func _physics_process(_delta: float) -> void:
	if target:
		global_position = target.global_position
