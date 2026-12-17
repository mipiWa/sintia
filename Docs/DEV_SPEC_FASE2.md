# Spec Fase 2 — Modo Análise de Sincronia, Puzzle de Circuito e Fragmentos de Memória

> **Versão:** 1.0 — Dezembro 2026  
> **Status:** Em execução (continuação da Fase 1)  
> **Pré-requisito:** Fase 1 concluída (interação, diretivas/fissuras, diálogo).

---

## 1. Objetivo

Implementar (a) o Modo Análise de Sincronia (tecla F / toque duplo) com destaque âmbar e HUD de fragmentos; (b) o puzzle de reparo de circuito (4 fios, exigindo a quebra da Diretiva 3); (c) o sistema de fragmentos de memória que sincroniza investigação com o modo de análise e alimenta o flashback/reencenação.

---

## 2. Requisitos Funcionais

### RF-06 — Modo Análise de Sincronia
- Tecla `F` (desktop) ou toque duplo na tela (Android) ativa/desativa o modo.
- Ativação: Sintia para de se mover (isolate locomotion), câmera se afasta ligeiramente, objetos interagíveis recebem destaque âmbar (emissiva), HUD lateral aparece com fragmentos de memória disponíveis.
- Ativar/desativar emite o sinal `analysis_toggled(active: bool)`.
- Destaque: material duplicado com `emission_enabled = true`, `emission = Color(1.0, 0.6, 0.0, 1.0)` (âmbar), `emission_energy_multiplier = 2.0`. Desativar: `emission_enabled = false`.
- HUD mostra apenas fragmentos com `revealed == true`.
- Seleção de fragmento no HUD (ItemList) preenche o painel de texto e habilita o botão "Reencenar Memória".
- Flashback: `start_flashback(fragment_id)` desliga o modo analítico, emite `flashback_started` e após `flashback_duration` (padrão 5.0s) `end_flashback()` emite `flashback_ended`.

### RF-07 — Puzzle de Reparo de Circuito (4 fios, Diretiva 3)
- Painel de disjuntores na biblioteca (`CircuitBreakerPanel`, interagível, área restrita).
- **Sem** quebrar a Diretiva 3 (`ENTER_RESTRICTED`): tentativa de interação → `"ACESSO NEGADO — ÁREA RESTRITA"` e sinal `directive_break_required()` emitido. Nenhuma mudança de estado.
- **Com** Diretiva 3 quebrada: interação quebra a diretiva (se ainda intacta) e ativa o puzzle.
- Puzzle (`CircuitPuzzle`): 4 fios — vermelho, azul, verde, amarelo — com estados `OK / Queimado / Solto`.
  - Estado inicial do puzzle: azul = Queimado, verde = Solto, vermelho e amarelo = OK.
  - Jogador seleciona um fio (botão) e pressiona "Reparar Fio Selecionado" para torná-lo OK.
  - Puzzle concluído quando todos os 4 fios estão OK (o código atual marca `is_solved` quando `wires_repaired.size() >= correct_order.size()`).
- Sucesso: emite `puzzle_solved()` e restaura energia/luces da biblioteca (ligar luzes piscando/vitu).
- Falha: se o jogador tentar reparar na ordem incorreta ou háfalhar, emite `puzzle_failed()`; o código atual simplifica e não penaliza — implementar curto-circuito (dano leve em Sintia, integridade estrutural -5%) como extensão.

### RF-08 — Sistema de Fragmentos de Memória
- Sintia adiciona fragmentos ao investigar objetos (`Sintia.add_memory_fragment(fragment_id, text, emotion)`).
- O fragmento é sincronizado para `SyncAnalysisMode.add_memory_fragment(...)` com `revealed = false` e lista de `related_objects`.
- Modo de análise marca fragmento como revelado (`reveal_fragment`) quando o jogador "reencena"/confirma; HUD atualiza.
- Fragmentos são persistidos no `GameManager.add_memory_fragment(id)` para uso nas fases seguintes.
- Cada fragmento deve carregar: id, texto, emoção, timestamp (opcional) e objetos relacionados.

---

## 3. Critérios de Aceitação

| ID | Critério | Como verificar |
|----|----------|----------------|
| CA-09 | Tecla F destaca objetos interagíveis com contorno/emissiva âmbar | Pressionar F → objetos do grupo `"interactable"` com emissão âmbar; sintoma visual visível |
| CA-10 | HUD de análise mostra fragmentos revelados | Havê fragmento revelado, `SyncHUD` aparece na tela lateral com o item |
| CA-11 | Tentar acessar o painel de disjuntores sem quebrar Diretiva 3 → "ACESSO NEGADO" | Interagir com painel enquanto diretiva 3 intacta → mensagem e `directive_break_required` emitido, puzzle não ativo |
| CA-12 | Quebrar Diretiva 3 → painel acessível, puzzle jogável | Quebrar diretiva 3 → interagir → puzzle visível, `is_active == true` |
| CA-13 | Reparar todos os 4 fios → puzzle resolvido, energia restaurada | Reparar azul e verde (os quebrados) → `is_solved == true`, `puzzle_solved` emitido |
| CA-14 | Fragmento de memória adicionado é sincronizado com o modo de análise | Investigar Elias → `SyncAnalysisMode.memory_fragments` contém item e HUD o mostra após revelação |
| CA-15 | Flashback reencena fragmento selecionado no HUD | Selecionar fragmento → clicar "Reencenar" → `flashback_started`, depois `flashback_ended` após `flashback_duration` |
| CA-16 | Fissura gerada por quebra de Diretiva 3 reflete no contador | `get_crack_count()` incrementa em 1 ao quebrar diretiva 3 |

---

## 4. Arquivos Envolvidos

| Arquivo | Função |
|---------|--------|
| `Assets/Scripts/SyncAnalysisMode.gd` | Modo de análise: ativa/desativa, destaque âmbar, flashback, sincronização de fragmentos |
| `Assets/Scripts/SyncHUD.gd` | HUD lateral de fragmentos (ItemList + texto + botão de reencenação) |
| `Assets/Scenes/UI/SyncHUD.tscn` | Visual do HUD de análise |
| `Assets/Scripts/CircuitPuzzle.gd` | Lógica do puzzle de 4 fios (estados, reparo, sucesso/falha) |
| `Assets/Scripts/CircuitBreakerPanel.gd` | Painel de disjuntores: checa Diretiva 3, nega/aceita acesso, ativa puzzle |
| `Assets/Scenes/UI/CircuitPuzzleUI.tscn` | Visual do puzzle (4 botões de fio + status + botão reparar) |
| `Assets/Scripts/Sintia.gd` | `add_memory_fragment` e sinalização para o modo de análise |
| `Assets/Scripts/EthicsSystem.gd` | `break_directive(2)` para quebrar Diretiva 3 (o `CircuitBreakerPanel` já chama) |
| `Assets/Scenes/Library.tscn` | Onde ficam `SyncAnalysisMode`, `SyncHUD`, `CircuitPuzzleUI`, `CircuitBreakerPanel` |
| `Assets/Scripts/GameManager.gd` | Persistência de fragmentos/fissuras (`add_memory_fragment`, `record_crack`) |

---

## 5. Notas de Implementação

- O `SyncHUD.gd` depende de nós com caminho fixo (`AnalysisPanel/FragmentList`, `FragmentText`, `FlashbackButton`); `SyncHUD.tscn` atual já os contém. Verificar que `AnalysisPanel.visible` inicial é `false` (há `visible = false` no scene).
- `SyncAnalysisMode._highlight_object`/`_unhighlight_object` usam `MeshInstance3D` filho; se a árvore do objeto interagível não tiver esse nome exato, ajustar com `find_child("*", true, false)` ou adicionar um `MeshInstance3D` nomeado no scene.
- O `CircuitPuzzle._on_repair_pressed` repara sempre o próximo fio quebrado na ordem (`correct_order`), independentemente do botão clicado. Para fidelidade ao jogador, acoplar o botão de cada fio ao seu id e chamar uma função `repair_wire(color)`; ao final, avaliar `wires_repaired.size() >= 4`.
- O `CircuitBreakerPanel.interact()` já implementa a checagem da Diretiva 3 (índice 2) e quebra a diretiva ao acessar. Manter essa semântica: acessar o painel **é** a quebra explícita da Diretiva 3.
- O `Mira.gd` (Fase 3) quebra a Diretiva 2 ao atacar — não conflitar com a lógica da Fase 2.

---

## 6. Dependências para a Fase 3

- Modo de análise funcionando (RF-06) — base para rastreabilidade/instabilidade ampliada.
- Puzzle de circuito e Diretiva 3 (RF-07) — base para a transição para a estação de metrô e a perseguição da Mira.
- Fragmentos de memória persistidos (RF-08) — base para a cena do metrô e para condições de finais na Fase 3/4.

