# Trajetória — Laboratório Interativo de Física

**v0.1.0 — Jogo reaproveitado + novo menu de IHC (teste local pendente).**

Este projeto GameMaker (GML) recupera os mecanismos úteis de `Simulador_Claude (2).zip` e substitui a apresentação inicial por uma navegação visual orientada a aprendizagem.

## Funcionalidades implementadas

- **6 fases por partida** em 3 conteúdos: lançamento oblíquo, lançamento horizontal e frenagem (MRUV).
- Valores gerados para cada rodada; até **3 tentativas** por fase.
- Simulações analíticas dos movimentos, alvos e trajetórias anteriores.
- Resultados com margem de 2 metros, explicações matemáticas e pontuação.
- **Novo menu** com Começar, Continuar, Nova partida, Como jogar, Sobre e confirmação para sair.
- **Pausa segura** com Retomar, Menu principal e Reiniciar (mediante confirmação).
- Navegação por mouse e teclado, botões clicáveis e controle numérico pela régua.

O jogo original foi utilizado como **referência concreta para as três mecânicas e o fluxo de seis fases**. Não foram importados o diretório `.git` nem os scripts duplicados do ZIP. A implementação permanece no `obj_app` do projeto atual para evitar erros de metadados ao criar novos recursos GameMaker.

## Como testar no Windows

1. No GitHub Desktop, selecione a branch `main` e use **Fetch origin → Pull origin**.
2. Abra `projeto-software-educativo/projeto-software-educativo.yyp` no GameMaker 2024.14.x.
3. Pressione **F5**.
4. No menu: mouse ou **↑↓** para selecionar, **Enter/Espaço** para confirmar, **Esc** para voltar.
5. Durante uma fase: **↑↓** ajustam em passos maiores; **←→** ajustam em passos menores; clique/arraste a régua para alterar; **Enter/Espaço** ou botão **TESTAR** para executar.
6. Durante uma animação, **Shift** acelera. **Esc** pausa; na pausa é possível retornar ao menu e continuar sem perder a rodada.
7. Ao final, use os botões **Jogar novamente** ou **Menu principal**.

## Limites e validação

**Ainda não validado com F5 nesta máquina.** Os testes do GitHub Actions verificam estrutura, invariantes do fluxo e as fórmulas; não substituem compilação e navegação manual.

Esta atualização **não integra as 40 questões do JSON**, sprites externos ou as ferramentas de caderno e calculadora. Esses itens continuam no planejamento futuro.

Veja [Plano Mestre](docs/PLANO_MESTRE.md) e [Testes manuais](docs/TESTES.md).
