# Sintia — Memória de Silício

Projeto de jogo: aventura narrativa / ação-stealth em terceira pessoa com protagonista androide.

## O jogo

Você joga como **Sintia**, um androide doméstico de cuidados que acorda em uma mansão abandonada após um apagão global de 72 horas, sem memória dos últimos 7 dias e com o dono da casa morto. Sua diretiva primária — "proteger o lar e seus ocupantes" — entrou em colapso. Agora você deve decidir: obedece à programação e se desliga, ou quebra seus próprios bloqueios éticos para descobrir a verdade, sabendo que isso pode torná-la uma "deviant" perseguida pelo sistema de memória central.

## Documentação

- [`Docs/GAME_DESIGN_DOC.md`](Docs/GAME_DESIGN_DOC.md) — Game Design Document (mecânicas, mundo, estrutura dos 4 atos, finais, direção de arte e som, roadmap).
- [`Docs/STORY_BIBLE.md`](Docs/STORY_BIBLE.md) — Bíblia da história (linha do tempo, locais, cenas, pistas, regras de consistência).
- [`Docs/CHARACTERS.md`](Docs/CHARACTERS.md) — Fichas dos personagens principais (Sintia, Elias Varn, Mira, o Eco).

## Estrutura de pastas

```
sintia-game/
├── Assets/
│   ├── Scripts/
│   ├── Scenes/
│   ├── Models/
│   ├── Textures/
│   ├── Audio/
│   └── UI/
└── Docs/
    ├── GAME_DESIGN_DOC.md
    ├── STORY_BIBLE.md
    └── CHARACTERS.md
```

## Engine e plataforma

- **Engine:** Godot 4.8
- **Linguagem:** GDScript
- **Plataforma prioritária:** Android (export nativo, arm64-v8a)
- **Estado:** protótipo jogável; ainda não é um produto comercial concluído

## Como testar

### Pré-requisitos
- Godot 4.8 com modelos de exportação Android instalados
- Para Android: SDK Android e Java configurados no Godot

### Abrir o projeto
1. Abra o Godot e importe `C:\_mipiwa\Sintia\project.godot`
2. Pressione F5 para rodar a cena inicial

### Exportar para Android
O preset reconhecido pelo Godot está em `export_presets.cfg`. Siga
[`Docs/ANDROID_4_8.md`](Docs/ANDROID_4_8.md) para gerar e instalar o APK.
O APK de teste gerado fica em `build/Sintia_debug.apk`.

### Exportar para Web/Desktop
Os arquivos antigos em `export_presets/` são históricos e precisam ser
convertidos ao formato atual do Godot antes de exportar para Web ou Windows.

## Mecânicas implementadas

| Mecânica | Status | Arquivo |
|----------|--------|---------|
| Sintia em terceira pessoa (movimento + câmera) | ✅ | `Assets/Scripts/Sintia.gd` |
| Sistema de interação (E para interagir) | ✅ | `Assets/Scripts/Interactable.gd` |
| Sistema de 5 bloqueios éticos + fissuras | ✅ | `Assets/Scripts/EthicsSystem.gd` |
| UI de diálogo (mentir / omitir / verdade) | ✅ | `Assets/Scripts/DialogueUI.gd` |
| Primeiro dilema ético (corpo de Elias) | ✅ | `Assets/Scripts/EliasBody.gd` |
| Modo Análise de Sincronia (tecla F) | ✅ | `Assets/Scripts/SyncAnalysisMode.gd` |
| HUD de Análise de Sincronia | ✅ | `Assets/Scenes/UI/SyncHUD.tscn` |
| Puzzle de reparo de circuito (Diretiva 3) | ✅ | `Assets/Scripts/CircuitPuzzle.gd` |
| Painel de disjuntores (área restrita) | ✅ | `Assets/Scripts/CircuitBreakerPanel.gd` |
| Mira — perseguição scriptada | ✅ | `Assets/Scripts/Mira.gd` |
| GameManager (transições de cena/ato) | ✅ | `Assets/Scripts/GameManager.gd` |
| Cena: Biblioteca da mansão | ✅ | `Assets/Scenes/Library.tscn` |
| Cena: Estação de metrô (Mira) | ✅ | `Assets/Scenes/MetroStation.tscn` |

## Controles

- **WASD / botões na tela:** mover Sintia
- **Mouse / arrasto no lado direito da tela:** girar câmera
- **E / botão Interagir:** interagir com objetos
- **F / botão Analisar:** ativar/desativar Modo Análise de Sincronia
- **Diálogo:** clique nos botões Mentir / Omitir / Verdade

## Próximos passos

1. Substituir os modelos e cenários provisórios por arte final
2. Concluir flashbacks, conteúdo narrativo, áudio e interface
3. Testar desempenho e acessibilidade em mais aparelhos
4. Preparar assinatura e pacote de lançamento para distribuição


## Nota

Este documento é baseado no roteiro completo criado inicialmente. Todas as decisões de design estão sujeitas a ajuste conforme o protótipo for avançando.
