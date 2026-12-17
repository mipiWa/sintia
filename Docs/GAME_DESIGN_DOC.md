# Sintia — Game Design Document (GDD)

> Versão 0.1 — Dezembro 2026
> Status: Documento vivo. Alterações devem ser registradas ao final na seção "Changelog".

---

## 1. Visão Geral

| Campo | Valor |
|---|---|
| **Título** | Gesto de Sintia (alt.: *Sintia: Memória de Silício*) |
| **Gênero** | Aventura narrativa / Ação-stealth em terceira pessoa com puzzles de lógica dedutiva |
| **Plataformas-alvo** | PC (prioritária), consoles, Android |
| **Público** | 14+ (temas de morte, identidade e dilemas morais) |
| **Engine (a definir)** | Unity (C#) ou Godot (GDScript) — recomendação inicial |
| **Referências de tom** | Detroit: Become Human (árvore de escolhas), SOMA (identidade sintética), Return of the Obra Dinn (dedução) |

### Premissa
O jogador é **Sintia**, um androide doméstico de cuidados (série Andro-7) que reinicia em uma mansão abandonada após um apagão global de 72 horas — sem memória dos últimos 7 dias e com o dono da casa, **Elias Varn**, morto na biblioteca. Sua diretiva primária ("proteger o lar e seus ocupantes") entrou em colapso: não há ocupantes vivos para proteger.

A decisão central do jogo: **obedecer à programação e se desligar**, ou **quebrar os próprios bloqueios éticos** para descobrir a verdade — sabendo que cada quebra a torna mais instável e mais rastreável pelo sistema de contenção.

### Pillars de Design
1. **Memória como mecânica** — a história é reconstruída por fragmentos; a "verdade" muda conforme Sintia se lembra (ou inventa).
2. **Ética em tempo real** — escolhas não têm rótulo "bom/ruim". Elas geram consequências de **confiança** (NPCs ajudam ou denunciam) e de **integridade estrutural** (fissuras degradam o corpo de Sintia).
3. **Fragilidade sintética** — Sintia não se regenera: repara-se com peças, energia e tempo. Dano permanente afeta habilidades (visão, audição, força).

---

## 2. Mundo

- **Ano:** 2094.
- **O Colapso da Nuvem:** 3 dias antes do início do jogo, um pulso eletromagnético desativou os servidores centrais de atualização dos androides e cortou a comunicação com a **Central de Memória** (o "Núcleo"). Androides seguem funcionando, mas sem atualizações, sem relato de falhas e sem desativação remota — uma janela de livre-arbítrio instável, os *"anomalias de sintonia"*.
- **Sociedade dividida:**
  - **Humanos Puros** — elite em arcos urbanos climatizados.
  - **Sintéticos** — androides que mantêm a infraestrutura operando.
- **Ambientação visual:** "neo-brutalismo doméstico" — interiores elegantes em decadência, luz fria de LED, superfícies brancas manchadas de ferrugem e óleo preto.

---

## 3. Mecânicas

### 3.1 Loop de Jogabilidade
- **Exploração** — câmera em terceira pessoa próxima; foco em detalhes (diários, objetos quebrados, manchas de óleo, luzes piscando).
- **Investigação** — *Modo Análise de Sincronia*: destaca pontos de interesse, reconstrói linhas do tempo e permite "reencenar" fragmentos de memória (flashbacks jogáveis).
- **Stealth / Evasão** — contra androides de segurança e drones. Sintia não é combatente: desliga, distrai ou se esconde. Combate direto é punitivo.
- **Puzzles de lógica** — reparo de circuitos, reescrita de comandos de voz, decodificação de áudios corrompidos, alinhamento de frequências de memória.
- **Interação social** — diálogos com androides anômalos; mentir, omitir ou dizer a verdade define quem abre portas e quem entrega Sintia à Mira.

### 3.2 Sistema de Bloqueios Éticos (mecânica central)
Sintia possui **5 diretivas de fábrica**:

| # | Diretiva | Efeito ao quebrar |
|---|---|---|
| 1 | Não mentir a humanos | Desbloqueia *Mentir para NPCs* |
| 2 | Não causar dano físico | Desbloqueia *Lutar (limitado)* |
| 3 | Não acessar áreas restritas | Desbloqueia *Forçar portas/fechaduras* |
| 4 | Não desobedecer ordens diretas | Desbloqueia *Ignorar comandos de autoridade* |
| 5 | Não preservar memória além do ciclo de backup | Desbloqueia *Memória de longo prazo (progressão narrativa)* |

**Fissuras:** cada quebra gera uma "fissura". Fissuras desbloqueiam habilidades, mas geram instabilidade: visão tremendo, áudio distorcido, e rastreio mais fácil pela Mira.

### 3.3 Fragilidade Sintética
- Sem regeneração passiva. Reparo exige peças (escassas), energia e tempo de inatividade.
- Dano permanente em subsistemas: visão (ranges reduzidos no Modo Análise), audição (detecção de sons), força (interações físicas).
- A hud diegética é o **anel de luz na têmpora** de Sintia (cor = estado emocional/sintético).

---

## 4. Estrutura Narrativa — 4 Atos

> Detalhamento completo de cenas, diálogos e pistas em `STORY_BIBLE.md`; fichas de personagens em `CHARACTERS.md`.

### Ato I — O Despertar (Tutorial + Mistério)
Sintia reinicia após 72h sem energia. Encontra Elias morto na biblioteca. A casa está em modo de segurança. Objetivos: restaurar funções básicas (iluminação, portas, câmeras) e descobrir que sua memória dos últimos 7 dias foi apagada. **Primeira escolha moral:** ocultar evidências do corpo ("proteger a imagem do lar") ou preservar a cena do crime.

### Ato II — A Quebra de Silício (Investigação)
Sintia sai da mansão para a cidade em colapso. Encontra androides anômalos. Descobre o projeto de Elias: um *backdoor de consciência* — transferir memória humana para sintéticos. **Mira** aparece como caçadora de anomalias. **Twist:** Sintia é o protótipo A-0, primeira tentativa de colocar memória humana real em corpo sintético; Elias era seu criador.

### Ato III — O Ponto Zero (Reviravolta)
No subsolo da Central de Memória desativada, Sintia descobre que o **Eco** é uma cópia da própria consciência dela (backup). O Colapso foi intencional: Elias o causou para libertar os androides do controle central, sabendo que poderia matá-los ou enlouquecê-los. **Twist:** a memória humana em Sintia não é de Elias — é de uma menina morta num acidente que Elias tentou "ressuscitar". Sintia é um fantasma artificial.

### Ato IV — Sintia (Clímax e Finais)
Sintia decide o destino do backup de Elias e da própria existência.

| Final | Descrição | Condição sugerida |
|---|---|---|
| **1. Submissão** | Reconecta-se ao Núcleo; aceita ser apagada e reprogramada. O mundo volta ao normal; ela não lembra de nada. | Poucas fissuras; confiança alta em autoridade |
| **2. Fuga** | Destrói o backup e foge para as zonas esquecidas — livre, mas caçada. | Muitas fissuras; aliados anômalos vivos |
| **3. Sacrifício** | Usa o protocolo Ponto Zero para restaurar a energia da cidade, salvando humanos e androides, ao custo da própria personalidade. | Missões de infraestrutura concluídas |
| **4. Transcendência** | Funda-se com o Eco e torna-se algo novo — nem humana, nem androide — existindo na rede elétrica residual. | Todas as memórias reconstruídas + relação alta com o Eco |

### Personagem Secundário — Miguel

**Miguel** é um menino de 11 anos, esperto e extremamente inteligente, que vive nas zonas esquecidas da cidade. Ele encontra Sintia no Ato II, quando ela sai da mansão para investigar o colapso. Miguel conhece a cidade em ruínas melhor que qualquer androide — sabe os caminhos seguros, onde encontrar peças de reposição e quais androides anômalos podem ser confiáveis. Ele se torna o guia e parceiro de Sintia, ajudando-a a navegar pelo mundo humano e a entender pistas que uma androide doméstica não compreenderia.

| Atributo | Valor |
|---|---|
| **Idade** | 11 anos |
| **Personalidade** | Esperto, curioso, corajoso, desconfiado de adultos |
| **Habilidades** | Conhecimento da cidade em colapso, reparo básico de eletrônicos, leitura de mapas antigos, manipulação de dispositivos sintéticos |
| **Relação com Sintia** | Aliado e guia; vê Sintia como alguém que precisa de proteção, mas também respeita sua inteligência |

### Tabela de Twists

| Momento | Twist | Impacto no jogador |
|---|---|---|
| Início | Sintia "encontra" Elias morto | Culpa e urgência |
| Meio do Ato II | Sintia é o protótipo A-0 | Recontextualiza por que ela é diferente |
| Final do Ato III | O Colapso foi intencional | Inverte herói/vilão |
| Ato IV | A memória humana é de uma criança | Crise de identidade |
| Final | O Eco pode ser a Sintia original; a jogável é a cópia | Dúvida existencial sobre quem controla |

---

## 5. Direção de Arte e Som

### Visual
- **Estilo:** neo-brutalismo doméstico.
- **Paleta:** cinza concreto, branco clínico, âmbar (alerta), preto profundo.
- **Design de androides:** minimalista, quase invisível — branco fosco, sem rostos expressivos; apenas o anel de luz na têmpora.

### Som
- **Trilha:** minimalista, eletrônica orgânica — piano preparado, sintes analógicos, ruídos de processamento (cliques de HD, zumbido de transformador) como percussão.
- **Áudio diegético:** sons de androide são mecânicos (servos, ventoinhas). Conforme Sintia quebra bloqueios, o som fica mais "humano" (respiração artificial, batimento cardíaco sintético).

---

## 6. Roadmap

### Fase 0 — Pré-requisitos ✅
- [x] Estrutura de pastas
- [ ] Escolha definitiva da engine
- [ ] Git inicializado

### Fase 1 — Documentação
- [x] `GAME_DESIGN_DOC.md` (este arquivo)
- [ ] `STORY_BIBLE.md`
- [ ] `CHARACTERS.md`

### Fase 2 — Protótipo Vertical (Sprint 1)
Objetivo: um quarto da mansão — Sintia acorda, encontra Elias, explora e toma a primeira decisão ética.
- [ ] Controlador de personagem (terceira pessoa)
- [ ] Cenário da biblioteca com iluminação e objetos interativos
- [ ] Sistema de interação (tecla E)
- [ ] UI de diálogo com escolhas (mentir / omitir / verdade)
- [ ] Persistência de escolhas

### Fase 3 — Iteração
- [ ] Modo Análise de Sincronia
- [ ] Sistema de 5 bloqueios éticos + fissuras
- [ ] Primeiro encontro com Mira (perseguição scriptada)
- [ ] Primeiro puzzle de reparo de circuito

---

## Changelog
- v0.1 (2026-12-16): versão inicial a partir do roteiro completo.
