# Spec Fase 1 — Core do Jogo e Cena Inicial (Biblioteca)

> **Versão:** 1.0 — Dezembro 2026  
> **Status:** Em execução  
> **Engine:** Godot 4.x (GDScript)  
> **Plataforma-alvo:** PC (desenvolvimento), Android (export posterior)

---

## 1. Objetivo

Entregar uma jogável mínima (vertical slice) da cena da biblioteca da mansão Varn: Sintia em terceira pessoa, interação com objetos (tecla E), o corpo de Elias como primeiro ponto de interação, UI de diálogo ético (mentir / omitir / verdade) e o sistema de 5 diretivas éticas + fissuras funcionando. Toda escolha deve ser persistida para consumo das fases seguintes.

---

## 2. Requisitos Funcionais

### RF-01 — Personagem jogável (Sintia) em terceira pessoa
- Sintia se move com WASD (desktop) ou stick virtual / toque (Android).
- Câmera segue atrás do ombro (over-the-shoulder), com rotação via mouse (desktop) ou arrasto de tela (Android).
- Sintia pertence ao grupo `"player"` para detecção de interação por raio (raycast).
- Velocidade de movimento exportável (`move_speed`, padrão 4.0).
- Limite de rotação vertical da câmera clamped para evitar capotamento.

### RF-02 — Sistema de interação (tecla E)
- Tecla E (desktop) ou toque (Android) interage com objetos do grupo `"interactable"`.
- Detecção via `PhysicsRayQueryParameters3D` a partir da posição de Sintia na direção da câmera, alcance configurável (`interaction_range`, padrão 3.0).
- Prompt `"E - Interagir"` (ou texto customizado via `interaction_text`) aparece quando o jogador se aproxima (área `Area3D` + `body_entered`/`body_exited`).
- Somente um prompt por vez, visível apenas enquanto o jogador estiver dentro do alcance e de frente para o objeto.

### RF-03 — UI de diálogo ético (mentir / omitir / verdade)
- Painel de diálogo (`CanvasLayer`) com: nome do NPC, texto da fala e 3 botões de escolha.
- Botões: **Mentir**, **Omitir**, **Dizer a verdade**.
- Mentir quebra a Diretiva 1 (`+1 fissura`).
- Omitir não quebra nenhuma diretiva.
- Verdade mantém todas as diretivas intactas.
- Após a escolha, o diálogo fecha e o sinal `choice_selected(choice_type: String)` é emitido.
- O painel deve poder ser mostrado com ou sem escolhas (`allow_choices`).

### RF-04 — Sistema de 5 diretivas éticas + fissuras
- 5 diretivas de fábrica, todas intactas no início:
  1. Não mentir a humanos
  2. Não causar dano físico
  3. Não acessar áreas restritas
  4. Não desobedecer ordens diretas
  5. Não preservar memória além do backup
- Quebrar uma diretiva gera `+1 fissura` e emite o sinal `directive_broken`.
- Níveis de instabilidade por quantidade de fissuras:
  - 1-2 fissuras: instabilidade leve (distorção visual ocasional)
  - 3-4 fissuras: instabilidade severa (visão treme, áudio distorcido)
  - 5 fissuras: colapso iminente
- O sistema expõe: `is_intact(index)`, `break_directive(index)`, `get_crack_count()`, `get_all_directives()`.
- Toda quebra de diretiva deve ser registrada no `GameManager` para persistência entre cenas.

### RF-05 — Cena da Biblioteca
- Sala com iluminação fraca, direção de arte neo-brutalista doméstica (concreto, branco clínico, manchas de óleo, luz fria).
- Corpo de Elias na biblioteca como objeto interagível (`Area3D`, grupo `"interactable"`).
- Painel de disjuntores (área restrita, Diretiva 3) — objeto interagível, acesso negado se a diretiva estiver intacta.
- Marcador de início do jogador (`PlayerStart`).
- Luzes da biblioteca começam apagadas (restauradas pelo puzzle da Fase 2).

### RF-06 — Persistência de escolhas (integração com GameManager)
- Toda escolha de diálogo é registrada no `GameManager.record_choice(type, context)`.
- Toda fissura gerada é registrada no `GameManager.record_crack(count)`.
- O `GameManager` é autoload e sobrevive a transições de cena.

---

## 3. Critérios de Aceitação

| ID | Critério | Como verificar |
|----|----------|----------------|
| CA-01 | Sintia se move na biblioteca com câmera terceira pessoa | WASD move o personagem; câmera gira com o mouse e segue atrás do ombro |
| CA-02 | Pressionar E no corpo de Elias abre o diálogo ético | Raycast atinge Elias → `interact()` → `DialogueUI.show_dialogue` exibe painel com 3 botões |
| CA-03 | Escolher "Mentir" gera 1 fissura visível no sistema | Botão Mentir → `EthicsSystem.break_directive(0)` → `get_crack_count()` retorna 1; sinal `directive_broken` emitido |
| CA-04 | Escolher "Omitir" não gera fissura | `get_crack_count()` permanece inalterado |
| CA-05 | Escolher "Verdade" não gera fissura | `get_crack_count()` permanece inalterado |
| CA-06 | Prompt de interação aparece/some corretamente | Aproximar do objeto → label visível; afastar → label oculto |
| CA-07 | Escolha é registrada no GameManager | Após escolher, `GameManager.player_choices` contém a entrada |
| CA-08 | Jogo roda no Godot 4.x sem erros de console | Iniciar projeto (F5) → saída do console limpa, sem erros de script ou nó ausente |

---

## 4. Arquivos Envolvidos

| Arquivo | Função |
|---------|--------|
| `Assets/Scripts/Sintia.gd` | Jogador: movimento 3ª pessoa, câmera, interação por raio, tecla E e F, adição de fragmentos de memória |
| `Assets/Scripts/EthicsSystem.gd` | Sistema de 5 diretivas e fissuras, sinais de quebra e instabilidade |
| `Assets/Scripts/Interactable.gd` | Classe base de objetos interagíveis (Área3D, prompt de interação) |
| `Assets/Scripts/EliasBody.gd` | Corpo de Elias: interação, disparo do dilema ético, fragmento de memória |
| `Assets/Scripts/DialogueUI.gd` | Painel de diálogo com 3 escolhas (mentir/omitir/verdade) |
| `Assets/Scripts/GameManager.gd` | Autoload: transições de cena, persistência de escolhas/fissuras/fragmentos |
| `Assets/Scenes/Main.tscn` | Cena principal, instancia a Biblioteca |
| `Assets/Scenes/Library.tscn` | Cena da biblioteca: Sintia, Elias, painel de disjuntores, câmera, luz, UIs |
| `Assets/Scenes/UI/DialogueUI.tscn` | Visual do painel de diálogo |
| `project.godot` | Configuração do projeto, autoload do GameManager, cena principal |

---

## 5. Notas de Implementação

- O `EliasBody.gd` quebra a Diretiva 5 (índice 4) na escolha "lie" — conforme o código atual. Se a intenção narrativa for quebrar a Diretiva 1 (mentir), ajustar o índice no script para `break_directive(0)`.
- O `DialogueUI.gd` quebra a Diretiva 1 (índice 0) na escolha de mentir — consistente com o GDD.
- O `Interactable.gd` usa `Area3D` com `body_entered`/`body_exited`; garantir que Sintia esteja no grupo `"player"` para que o prompt apareça.
- Todos os nós `EthicsSystem` nas cenas devem ser únicos ou o autoload deve ser usado para evitar estados duplicados. Recomenda-se manter o `EthicsSystem` como nó na cena da biblioteca **e** referenciá-lo via `get_node_or_null("../EthicsSystem")` em cada script, mas a fonte da verdade para persistência é o `GameManager`.
- Godot 4.x: `move_and_slide()` sem argumentos (assinatura da 4.x). `Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)` para captura de mouse no desktop.

---

## 6. Dependências para a Fase 2

- Sistema de interação (RF-02) funcionando — base para o painel de disjuntores.
- Sistema de diretivas/fissuras (RF-04) — base para o requisito de quebrar a Diretiva 3 antes de acessar o puzzle de circuito.
- UI de diálogo (RF-03) — base para futuros diálogos com Mira e Miguel.
