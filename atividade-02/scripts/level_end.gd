extends Area2D

@export_file("*.tscn") var next_level: String

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		call_deferred("load_next_scene")

func load_next_scene() -> void:
	if next_level != "":
		get_tree().change_scene_to_file(next_level)
	else:
		push_error("next_level não foi configurado para esta instância de levelEnd!")
