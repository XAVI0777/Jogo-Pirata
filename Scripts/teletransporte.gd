extends Area2D

# Teleporta o jogador para a posição do nó "Destino" dentro desta cena.
# Mova o nó filho "Destino" (Marker2D) para o lugar onde o player deve aparecer.

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.global_position = $Destino.global_position
