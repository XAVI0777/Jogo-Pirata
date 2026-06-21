# Como usar o Portal no teu jogo

## Arquivos adicionados:
- `Scripts/portal.gd` — script do portal (muda de cena)
- `Scripts/teletransporte.gd` — script do teletransporte (teleporta dentro da fase)
- `Scripts/portal.tscn` — cena do portal
- `teletransporte.tscn` — cena do teletransporte

## Portal (muda de cena)
1. No editor, abre a tua fase (`fase.tscn`)
2. Instancia a cena `Scripts/portal.tscn` (botão direito no Scene → Instantiate Child Scene)
3. Posiciona onde queres na fase
4. No Inspector, podes mudar `Cena Destino` para o caminho da próxima cena

## Teletransporte (dentro da mesma fase)
1. Instancia `teletransporte.tscn` na tua fase
2. Posiciona na entrada do portal
3. Move o nó filho **Destino** para onde o player deve aparecer após entrar

## Por que o código do teu amigo não funcionava?
O script dele usava `is_in_group("Player")` com P maiúsculo,
mas o teu player.gd usa `add_to_group("player")` com p minúsculo.
Nos scripts corrigidos isso já está arrumado.
