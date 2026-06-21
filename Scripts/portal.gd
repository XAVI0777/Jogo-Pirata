extends Node2D

# Muda para a cena do menu quando o jogador entra no portal.
# Troque o caminho abaixo se quiser ir para outra cena (ex: "res://Cenas/fase2.tscn").
@export var cena_destino: String = "res://Cenas/menu.tscn"

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		get_tree().change_scene_to_file(cena_destino)
