# Lord of Mysteries 2D
RPG de ação 2D em pixel art para PC e Android, inspirado no universo de Lord of Mysteries.

## Sistemas implementados
- Combate direcional, inimigos perseguidores, elite, EXP, níveis e poções de cura.
- Inventário com moedas e ingredientes.
- Salvamento automático em eventos importantes, manual (F5) e carregamento (F9).
- Distrito seguro de Tingen, NPC Aurora, diálogo e missão inicial.
- Estrutura de caminhos Beyonder (Tolo, Sol e Porta), com início pelo Tolo — Sequência 9, Vidente.
- Atuação/digestão separada da experiência comum e preparação experimental de poção.
- Desbloqueio de Visão Espiritual pela missão inicial.

## Controles
- PC: WASD/setas mover; Espaço/Enter atacar; Q poção; E interagir; I inventário; F5 salvar; F9 carregar.
- Android: controles direcionais, ataque, poção e botão FALAR.

## Salvamento
O progresso é gravado no armazenamento local (user://lord_of_mysteries_save.json). O salvamento automático ocorre após derrotar inimigos e interagir com a NPC. F5 salva manualmente e F9 carrega.

## Executar e gerar APK
Abra project.godot no Godot 4.4.1 ou superior. O workflow Android não roda automaticamente a cada commit: use Actions → Build Godot game → Run workflow quando quiser gerar um APK.

Consulte docs/ROADMAP.md para a ordem completa das próximas expansões.
