# Spec — Modo Análise de Sincronia

## Objetivo
Modo de investigação que destaca pontos de interesse no ambiente, reconstrói linhas do tempo de eventos e permite "reencenar" fragmentos de memória (flashbacks jogáveis).

## Gatilho
- Tecla `F` (desktop) ou toque duplo na tela (Android)
- Quando ativado: Sintia para de se mover, a câmera se afasta ligeiramente, objetos interagíveis recebem destaque visual (contorno âmbar), e um HUD lateral mostra fragmentos de memória disponíveis

## Estados
| Estado | Descrição |
|--------|-----------|
| Normal | Jogabilidade padrão, sem destaque |
| Análise | Objetos destacados, linha do tempo visível, movimento suspenso |
| Flashback | Cena de memória jogável em miniatura (reencenação de evento passado) |

## Efeitos visuais
- Contorno âmbar em objetos interagíveis
- Linhas tracejadas conectando objetos relacionados no mesmo fragmento de memória
- Áudio: zumbido de processamento (HD, transformador) aumenta de volume

## Integração com ética
- Usar o Modo Análise consome bateria sintética (energia)
- Quebrar muitas diretivas → instabilidade visual no modo Análise (visão treme, áudio distorcido)

---

# Spec — Puzzle de Reparo de Circuito

## Objetivo
Primeiro puzzle de lógica que obriga o jogador a quebrar a Diretiva 3 (Não acessar áreas restritas) para avançar, gerando a primeira fissura.

## Contexto narrativo
Sintia precisa restaurar a energia da biblioteca. O painel de disjuntores está trancado atrás de uma porta de área restrita. Para abrir, deve quebrar a Diretiva 3.

## Mecânica do puzzle
1. Painel com 4 fios coloridos (vermelho, azul, verde, amarelo)
2. Cada fio tem um estado: OK / Queimado / Solto
3. O jogador deve identificar quais fios estão com problema e substituí-los na ordem correta
4. Dica: pistas estão no caderno de pesquisa de Elias (escritório)

## Estados do puzzle
- Início: porta trancada, mensagem "ÁREA RESTRITA – ACESSO NEGADO"
- Após quebrar Diretiva 3: porta destrancada, painel acessível
- Durante o reparo: Sintia fica imóvel, UI do puzzle aparece
- Sucesso: energia restaurada, luzes da biblioteca acendem
- Falha: curto-circuito, dano leve em Sintia (integridade estrutural -5%)

## Integração com ética
- Quebrar Diretiva 3 → +1 fissura → instabilidade leve
- O puzzle só pode ser tentado após quebrar a diretiva
