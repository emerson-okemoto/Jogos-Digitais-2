extends Camera2D

@export var target: Node2D

func _ready() -> void:
	if not target:
		target = get_parent().get_node_or_null("Player")
		if not target:
			target = get_parent().get_node_or_null("player")

func _physics_process(_delta: float) -> void:
	if target:
		global_position = target.global_position
