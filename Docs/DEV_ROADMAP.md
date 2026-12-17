# Sintia — Cronograma de Desenvolvimento (Roadmap)

> **Versão:** 1.0 — Dezembro 2026  
> **Princípio:** cada fase entrega algo jogável e verificável; nenhuma fase começa sem os pré-requisitos da anterior.

---

## 1. Visão Geral das Fases

| Fase | Título | Entrega principal | Depende de |
|------|--------|-------------------|-----------|
| 1 | Core — Biblioteca | Sintia 3ª pessoa, interação (E), diálogo ético (mentir/omitir/verdade), 5 diretivas + fissuras, cena da biblioteca com corpo de Elias | — |
| 2 | Mecânicas | Modo Análise de Sincronia (F, destaque âmbar, HUD fragmentos), puzzle de circuito (4 fios, Diretiva 3), fragmentos de memória | Fase 1 |
| 3 | Mira / Cidade / Export | Perseguição scriptada da Mira (S-9), cena do metrô, GameManager autoload com transições e persistência, export Android (APK) | Fase 2 |
| 4+ (futuro) | Ato II/III/IV | Estação de recarga, Miguel, Mercado, invasão da Central, 4 finais | Fase 3 |

Detalhes executáveis por fase: `Docs/DEV_SPEC_FASE1.md`, `DEV_SPEC_FASE2.md`, `DEV_SPEC_FASE3.md`.

---

## 2. Ordem de Implementação (sprints sugeridos)

### Fase 1 — Core (sprint 1)
1. **Sintia.gd** — controller 3ª pessoa, câmera, raio de interação, tecla E.
2. **Interactable.gd + EliasBody.gd** — prompt, interação, primeiro dilema ético.
3. **DialogueUI.gd + DialogueUI.tscn** — 3 botões, emissão `choice_selected`, fechamento.
4. **EthicsSystem.gd** — 5 diretivas, fissuras, instabilidade por nível.
5. **GameManager.gd** — autoload, registro de escolhas/fissuras/fragmentos.
6. **Library.tscn** — arranjo, iluminação, `PlayerStart`, nós dos scripts.
7. **Verificação:** CA-01 a CA-08.

### Fase 2 — Mecânicas (sprint 2)
1. **SyncAnalysisMode.gd + SyncHUD.gd + SyncHUD.tscn** — ativa/desativa, destaque âmbar, HUD, flashback.
2. **CircuitPuzzle.gd + CircuitPuzzleUI.tscn** — 4 fios, estados, reparo, sucesso/falha.
3. **CircuitBreakerPanel.gd** — checagem de Diretiva 3, negação/aceitação de acesso.
4. **Integração** — `Sintia.add_memory_fragment` → `SyncAnalysisMode`; `GameManager.add_memory_fragment`.
5. **Verificação:** CA-09 a CA-16.

### Fase 3 — Mira / Cidade / Export (sprint 3)
1. **Mira.gd + MetroStation.tscn** — perseguição scriptada (patrol/chase/lost/attack), escuridão, setup.
2. **GameManager** — `load_library`/`load_metro`, persistência conferida entre cenas, evitar duplicação de `EthicsSystem`.
3. **Export Android** — presets `export_presets/*.cfg`, SDK/NDK, build debug, deploy.
4. **Verificação:** CA-17 a CA-23.

---

## 3. Dependências entre Fases (grafo)

```
Fase 1 (Core)
   ├─ RF-01/02 Interação ─────┬─ Fase 2 RF-07 Puzzle (CircuitBreakerPanel)
   ├─ RF-04 Diretivas/Fissuras┼─ Fase 2 RF-07 (Diretiva 3) e Fase 3 RF-09 (Diretiva 2 via Mira)
   └─ RF-03 Diálogo ──────────┼─ Fase 3 (Mira/Migrel futuro, diálogos de cena)
                              └─ Fase 3 RF-11/12 (persistência/export)

Fase 2 (Mecânicas)
   ├─ RF-06 Análise ──────────┼─ Fase 3 (instabilidade/rastreio ampliado, finais condicionados)
   └─ RF-08 Fragmentos ───────┼─ Fase 3 (HUD/persistência em Metro) → futura Ato IV

Fase 3 (Mira / Cidade / Export)
   └─ Entrega para testes no Galaxy
```

Regra de ouro: **nunca avance de fase com falhas nos critérios de aceitação da fase anterior** (CA-01…CA-16 para Fase 3; CA-01…CA-08 para Fase 2).

---

## 4. Requisitos para Testar no Galaxy (Android)

### 4.1 Ferramentas
Os passos detalhados de instalação estão em `Docs/DEV_SETUP_ANDROID.md` (guia completo: Godot 4.3, Android Studio + SDK/NDK 26 + Build-Tools 34 + JDK 17, templates de exportação, depuração USB no Galaxy, `adb devices`, export via Godot, `adb install -r`, troubleshooting). **Não duplique esse conteúdo aqui.** Resumo:

- **Godot** 4.3 (ou superior), GDScript puro, com **templates de exportação Android** baixados no editor (Editor → Gerenciar Modelos de Exportação).
- **Android Studio** → SDK Platform 34, Build-Tools 34.0.0, Platform-Tools, NDK (r26 recomendado), JDK 17 (o JBR do Android Studio resolve).
- **Aparelho Galaxy** conectado por USB, Depuração USB ativada, autorizado no `adb devices` (deve aparecer `device`, não `unauthorized`).

### 4.2 Presets de exportação (já existem no projeto)
A pasta `export_presets/` já contém:
- `android_debug_export_preset.cfg` → gera `build/Sintia_debug.apk` (debug keystore `androiddebugkey`/`android`).
- `android_release_export_preset.cfg` → gera `build/Sintia_release.apk` (exige keystore próprio, só para distribuição).

O campo `run/main_scene` já aponta para `res://Assets/Scenes/Main.tscn` e `input/emulate_touch_from_mouse=true` já está ativo. Você apenas aponta o Godot para o SDK/NDK em **Editor → Configurações do Editor → Exportar → Android** e exporta.

### 4.3 Passos rápidos para rodar no Galaxy
1. Conectar o Galaxy por USB (cabo de dados) e autorizar a depuração no celular.
2. No Godot: **Projeto → Exportar...** → preset **Android (Debug)** → Export Path `C:/_mipiwa/Sintia/build/Sintia_debug.apk` → Exportar Projeto.
   - Linha de comando: `C:\Godot\Godot.exe --path C:\_mipiwa\Sintia --export-debug "Android" C:\_mipiwa\Sintia\build\Sintia_debug.apk`
3. `adb install -r C:\_mipiwa\Sintia\build\Sintia_debug.apk` → `Success`.
4. Abrir o ícone do Sintia no Galaxy; `adb logcat -s godot` para acompanhar logs.

### 4.4 Checklist de teste no Galaxy (Fase 3)
- [ ] APK instala e abre sem crash (`build/Sintia_debug.apk`).
- [ ] Sintia se move no metrô com controles toque.
- [ ] Mira persegue e para após 10s.
- [ ] Ataque quebra Diretiva 2 (contador de fissuras visível/registrado).
- [ ] Transição Library ↔ Metro funciona e escolhas/fissuras/fragmentos persistem.
- [ ] `adb logcat -s godot` sem erros críticos (FATAL EXCEPTION / SIGSEGV).

### 4.5 Notas
- `project.godot` já define `emulate_touch_from_mouse=true`, renderer `mobile` (`forward_mobile`) e driver `GLES3`; verificar se o preset Android usa o renderer mobile compatível e se `config/features` = `["4.3"]` na versão instalada do Godot.
- No preset de exportação, em *Architectures*, marcar **arm64-v8a** (todos os Galaxy modernos) e opcionalmente `armeabi-v7a`.
- Se o Galaxy for Android mais antigo que o mínimo do Godot 4.3, considerar downgrade para Godot 4.2 ou atualizar o aparelho/SDK.

---

## 5. Checklist de Conclusão (gate entre fases)

- [ ] Todos os CA da fase anterior passam.
- [ ] Nenhum erro crítico no console ao iniciar.
- [ ] Persistência (quando aplicável) sobrevive a troca de cena.
- [ ] Código revisado por sprint: sinais emitidos/consumidos consistentes, caminhos de nós (`get_node_or_null`) não nulos, referências a `EthicsSystem` válidas.

---

## 6. Changelog
- v1.0 (2026-12-17): roadmap consolidado; mapa de dependências entre Fase 1/2/3 e requisitos de teste no Galaxy.
