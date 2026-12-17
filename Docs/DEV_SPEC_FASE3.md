# Spec Fase 3 — Mira, Cidade, Perseguição, Transições e Export Android

> **Versão:** 1.0 — Dezembro 2026  
> **Status:** Em planejamento / implementação  
> **Pré-requisito:** Fases 1 e 2 concluídas (core, diretivas/fissuras, análise, puzzle, fragmentos).

---

## 1. Objetivo

Implementar o primeiro encontro com Mira (S-9, perseguição scriptada), a cena da estação de metrô, o `GameManager` como autoload com transições de cena e persistência de escolhas/fissuras/fragmentos, e preparar o projeto para exportação Android (APK) testável no Galaxy.

---

## 2. Requisitos Funcionais

### RF-09 — Mira (perseguição scriptada)
- Mira é a androide de segurança S-9, caçadora de anomalias.
- Estados: `patrol` → `chase` → `lost` / `attack`.
- Velocidades: `patrol_speed = 3.0`, `chase_speed = 6.0`; `detection_range = 8.0`; `attack_range = 1.5`; `chase_duration = 10.0`s.
- Ao detectar Sintia dentro do alcance, emite `mira_spotted()` e persegue (movendo-se em direção ao jogador).
- Após `chase_duration` (10s) de perseguição sem ataque, desiste: emite `mira_lost()` e volta a patrulhar.
- Ao chegar a `attack_range`, emite `mira_attacked()` e quebra a Diretiva 2 (`CAUSE_PHYSICAL_HARM`, índice 1), voltando ao estado `chase` (combate direto é punitivo).
- `is_chasing()` e `get_state()` expostos para HUD/eventos.

### RF-10 — Cena da Estação de Metrô (MetroStation)
- Cena separada (`Assets/Scenes/MetroStation.tscn`) com Sintia (grupo `"player"`), Mira (grupo `"mira"`), `PlayerStart`, `EthicsSystem`, iluminação escura e ambiente ominoso.
- Iluminação mais escura que a biblioteca (environment com `ambient_light_energy` reduzida, `background_color` azul-escuro).
- Transição para a cena controlada pelo `GameManager`.

### RF-11 — GameManager (autoload singleton)
- Autoload configurado em `project.godot` como `GameManager = "*res://Assets/Scenes/GameManager.tscn"`.
- Controla transições de cena: `load_library()`, `load_metro()`; e emit `act_changed(act)`, `scene_changed(name)`.
- Persiste entre cenas: `player_choices`, `ethics_cracks`, `memory_fragments_collected`, `current_act`.
- Registra escolhas (`record_choice(type, context)`), fissuras (`record_crack(count)`) e fragmentos (`add_memory_fragment(id)`).
- Na inicialização, carrega a cena da biblioteca como ato 1 (ou a cena principal atual).
- Ponto de atenção: `_current_scene` é instanciado dinamicamente a partir dos `PackedScene` exportados (`library_scene`, `metro_scene`); garantir que os caminhos `res://Assets/Scenes/...` existam e que `load_scene` troque corretamente a cena ativa do jogo.

### RF-12 — Export Android (APK)
- Presets de exportação **já existem** em `export_presets/` (`android_debug_export_preset.cfg` → `build/Sintia_debug.apk`; `android_release_export_preset.cfg` → `build/Sintia_release.apk`). Não criar presets do zero.
- SDK/NDK do Android configurados no Editor de Configurações do Godot (seção Android). Passo a passo completo em `Docs/DEV_SETUP_ANDROID.md`.
- Gerar APK installável (debug) e verificar boot corretamente em aparelho Galaxy ou emulador.
- Suporte a toque: `emulate_touch_from_mouse=true` (já em `project.godot`); botões de UI operáveis por toque; stick virtual ou gesto para movimento e câmera.

---

## 3. Critérios de Aceitação

| ID | Critério | Como verificar |
|----|----------|----------------|
| CA-17 | Mira persegue Sintia quando detectada | Aproximar Sintia de Mira (< 8m) → estado muda para `chase`, Mira move-se em direção a Sintia, sinal `mira_spotted` emitido |
| CA-18 | Perseguição termina após 10s ou quando perde rastro | Após 10s de perseguição → `mira_lost`, estado volta a `patrol`; se Sintia se afastar além do alcance, idem |
| CA-19 | Ataque de Mira quebra Diretiva 2 | Encostar em Mira (< 1.5m) durante perseguição → `break_directive(1)` → `get_crack_count()` incrementa |
| CA-20 | Transição Library → Metro funciona | Chamar `GameManager.load_metro()` → cena do metrô instanciada, `act_changed(2)` emitido |
| CA-21 | Persistência de escolhas/fissuras/fragmentos entre cenas | Fazer escolha na biblioteca → trocar para o metrô → `GameManager.player_choices`/`ethics_cracks`/`memory_fragments_collected` ainda contêm os dados |
| CA-22 | APK gerado sem erros de compilação | `export_presets` válido + build de exportação Android conclui sem erros |
| CA-23 | Jogo roda no emulador ou aparelho Android | APK instalado abre no menu/cena inicial e a cena carrega |

---

## 4. Arquivos Envolvidos

| Arquivo | Função |
|---------|--------|
| `Assets/Scripts/Mira.gd` | Perseguição scriptada da S-9 (patrol/chase/lost/attack) |
| `Assets/Scenes/MetroStation.tscn` | Cena da estação de metrô com Sintia, Mira, EthicsSystem e ambiente escuro |
| `Assets/Scripts/GameManager.gd` | Gerenciador global (autoload): transições, persistência |
| `Assets/Scenes/GameManager.tscn` | Cena que hospeda o nó do GameManager e exporta `library_scene` / `metro_scene` |
| `export_presets/*.cfg` | Presets de exportação Android (debug/release) |
| `project.godot` | Autoload `GameManager`, `run/main_scene`, `emulate_touch_from_mouse`, renderer `mobile` (Forward Mobile/GLES3) |
| `Assets/Scenes/Main.tscn` | Cena principal (instancia a Biblioteca); pode ser ajustada para roteamento via GameManager |

---

## 5. Notas de Implementação

- `Mira.gd` usa `get_node_or_null("../EthicsSystem")`; o nó `EthicsSystem` deve ser irmão da Mira no `MetroStation.tscn` (o scene atual o tem na raiz do Metrô, então está ok).
- `Mira.gd` `_patrol()` atualmente se move em linha reta fixa; para uma patrulha correta, usar os pontos de um `Marker3D`/`Array[Vector3]` em loop.
- `GameManager.gd` instancia cenas como filhas do nó GameManager (que é o autoload na raiz). Isso funciona, mas a cena ativa do jogo (`get_tree().current_scene`) continua sendo `Main.tscn`; para trocar de cena efetivamente usar `get_tree().change_scene_to_packed(...)` ou liberar/manter a `Main` e gerenciar a árvore manualmente. Decidir e documentar no código.
- Para evitar duplicação de `EthicsSystem` entre a cena da biblioteca e a cena do metrô, migrar a fonte da verdade para o `GameManager` (ex.: `GameManager.ethics` ou espelhar `ethics_cracks`). Mover o nó `EthicsSystem` para dentro do GameManager ou rehidratar o estado ao carregar cada cena a partir do `GameManager`.
- Export Android: em `project.godot`, o projeto já tem `renderer/rendering_method="forward_plus"` com `mobile` → `forward_mobile` e `driver_name` → `GLES3`. Para Android, verificar que "Mobile" ou "Compatibility" está selecionado no preset de exportação e que `config/features` está compatível (Godot 4.3).
- Uso de toque: UI de botões (DialogueUI, CircuitPuzzleUI, SyncHUD) já é `Button`/`ItemList` (funciona via toque). Falta um joystick virtual/tela para movimento; pode usar `TouchScreenButton`/Controles na tela ou `InputEventScreenTouch`/`InputEventScreenDrag`.
- `Main.tscn` é a `run/main_scene`; decidir se o `GameManager` autoload deve efetivamente dirigir o fluxo de cenas (troca para a biblioteca/m metrô) ou se a `Main` continua sendo apenas o container inicial. Recomenda-se: `Main` = bootstrap; `GameManager` = autoload que faz `change_scene_to_packed(get_tree().current_scene)` quando necessário.

---

## 6. Pós-Fase 3 (próximos passos)

- Ato II completo (estação de recarga pública, Miguel, mercado abandonado).
- Ato III (subsolo da Central) e Ato IV (4 finais condicionados pelas diretivas/fissuras/confiança).
- Testes no Galaxy: instalação do APK via `adb install` ou transferência direta, verificação de boot, toque (movimento, câmera, interação, UI) e persistência.

