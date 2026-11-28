# Trajetória — Laboratório Interativo de Física

**v0.2.0 — Caderno Investigativo: dados clicáveis, cartões livres, notas e salvamento local.**

Este projeto GameMaker (GML) recupera os mecanismos úteis de `Simulador_Claude (2).zip` e substitui a apresentação inicial por uma navegação visual orientada a aprendizagem.

## Funcionalidades implementadas

- **6 fases por partida** em 3 conteúdos: lançamento oblíquo, lançamento horizontal e frenagem (MRUV).
- Valores gerados para cada rodada; até **3 tentativas** por fase.
- Simulações analíticas dos movimentos, alvos e trajetórias anteriores.
- Resultados com margem de 2 metros, explicações matemáticas e pontuação.
- **Menu redesenhado** com Iniciar/Continuar expedição, Nova expedição, Como jogar, Sobre o jogo e confirmação para sair.
- **Pausa segura** com Retomar, Menu principal e Reiniciar (mediante confirmação).
- Navegação por mouse, roda e teclado, com **valor atual abaixo do marcador da régua**, sem botões − e +.
- Janela redimensionável, **F11 para tela cheia** e preservação proporcional da cena (16:9) com margens laterais/superiores quando necessário.

O jogo original foi utilizado como **referência concreta para as três mecânicas e o fluxo de seis fases**. Não foram importados o diretório `.git` nem os scripts duplicados do ZIP. A implementação permanece no `obj_app` do projeto atual para evitar erros de metadados ao criar novos recursos GameMaker.


## Tipografia e idioma

A interface utiliza **Segoe UI** no Windows, em tamanhos diferentes para corpo, destaques e títulos. Se ela não estiver disponível, tenta **Arial**. São carregados os caracteres **Unicode 32 a 255** (Latin-1), que incluem vogais acentuadas, cedilha, graus (°), expoente ² e sinais de pontuação usados no jogo.

- As fontes são obtidas do Windows em tempo de execução, sem distribuir arquivos TTF.
- A interface usa português brasileiro consistente, inclusive nos feedbacks matemáticos.
- O tamanho mínimo foi aumentado para melhorar leitura, com hierarquia tipográfica mais clara.
- O controle deslizante pode ser usado por clique, arraste, roda do mouse e setas, sem botões de incremento redundantes.
- No futuro, para exportar para outras plataformas, substituir as fontes de sistema por recursos de fonte específicos do GameMaker com os mesmos glifos.

**Verificação importante:** rodar no GameMaker e conferir se á, ã, é, ç, ° e ² são exibidos corretamente. Os testes automatizados checam os caracteres das strings e a presença das funções, mas não geram a textura real da fonte.

## Refinamento educativo e visual (v0.1.3)

- **Pergunta direta** no cabeçalho: o aluno sabe imediatamente o que deve calcular.
- **Dados físicos em etiquetas independentes**, com unidades e hipóteses explícitas.
- **Seis marcadores discretos de progresso** da expedição.
- **Alvo sinalizado** com distância e margem de acerto em linhas separadas.
- **Painel de resultado com três métricas:** distância obtida, alvo e diferença.
- **Dica contextual após tentativa incorreta**, sem revelar a solução. Após concluir a fase, permanece a explicação matemática.
- Todas as seis fases, controles, navegação e responsividade são preservados.

## Layout responsivo

- A interface usa um espaço lógico de **1280×720**, ajustado proporcionalmente à janela real com `display_set_gui_maximise`.
- O jogo não distorce o cenário em resoluções 4:3, 16:10 ou ultrawide. O espaço excedente aparece como margens da mesma cor do fundo.
- A janela pode ser redimensionada arrastando a borda; o limite mínimo é **960×540** para manter os textos legíveis.
- O atalho **F11** alterna tela cheia. Os cliques são lidos nas coordenadas do GUI, compatíveis com a escala.
- No painel inferior, o nome da grandeza fica à esquerda, a **régua com o valor móvel sob o marcador** ao centro e **TESTAR** à direita.

## Como testar no Windows

1. No GitHub Desktop, selecione a branch `main` e use **Fetch origin → Pull origin**.
2. Abra `projeto-software-educativo/projeto-software-educativo.yyp` no GameMaker 2024.14.x.
3. Pressione **F5**.
4. No menu: mouse ou **setas/Tab** para selecionar, **Enter/Espaço** para confirmar, **Esc** para voltar.
5. Durante uma fase: **↑↓** ajustam em passos maiores; **←→** em passos menores; clique/arraste a régua e veja o valor embaixo do marcador; **Enter/Espaço** ou **TESTAR** para executar.
6. Durante uma animação, **Shift** acelera. **Esc** pausa; na pausa é possível retornar ao menu e continuar sem perder a rodada.
7. Redimensione a janela e pressione **F11** para verificar o ajuste proporcional. Teste o mouse novamente após mudar o tamanho.
8. Em qualquer fase, clique em **CADERNO [C]** ou em um dado do enunciado. Teste a criação, o arraste e a edição de cartões; feche e reabra o jogo para confirmar o salvamento.
9. Ao final, você pode pressionar **C** para revisar o caderno ou iniciar outra expedição.

## Caderno Investigativo (v0.2.0)

Clique no botão **CADERNO [C]** durante qualquer missão ou pressione a tecla **C**. Também é possível **clicar diretamente nos dados do cabeçalho**: o jogo abre o caderno com a informação selecionada como um cartão.

- A coluna **Dados disponíveis** reúne cinco evidências vinculadas ao desafio (grandezas conhecidas, hipóteses e incógnita).
- Cada clique cria um cartão independente; clicar novamente **duplica a evidência**.
- Arraste os cartões livremente pela área de trabalho, sem afetar o tempo da simulação.
- **NOVA NOTA** abre um campo de texto para hipóteses, contas e observações. Português brasileiro é aceito.
- Com um cartão selecionado, use **DUPLICAR**, **EDITAR** (notas) ou **EXCLUIR**.
- As setas **< >** do caderno permitem revisar as páginas das fases já alcançadas.
- A expedição, as fases geradas, seus parâmetros, anotações e posições são **salvos localmente** no sandbox do GameMaker em `trajetoria_caderno_v2.sav` (buffer UTF-8).
- Após fechar e reabrir o aplicativo, selecione **CONTINUAR EXPEDIÇÃO** para retomar o mesmo conjunto de questões.
- Uma **NOVA EXPEDIÇÃO** zera intencionalmente os cartões e a rodada anterior (mediante confirmação).

**Atalhos do caderno:** C/Esc fecha; Tab seleciona o próximo cartão; setas movem o selecionado; N cria anotação; E edita a anotação; D duplica; Delete remove. Na edição, Enter salva e Shift+Enter cria nova linha.

O caderno usa um painel amplo, sobreposto ao cenário: isso reserva espaço para os cálculos e evita que os cartões escondam a simulação durante a investigação. O jogo fica pausado enquanto o caderno estiver aberto.

Veja o [guia do Caderno Investigativo](docs/CADERNO_INVESTIGATIVO.md).

## Limites e validação

**Ainda não validado com F5 no Windows.** Os testes do GitHub Actions verificam estrutura, geometria, regras do caderno e fórmulas; não substituem compilação, entrada de texto e testes de salvamento reais no GameMaker.

Esta atualização **não integra as 40 questões do JSON**, sprites externos, calculadora científica nem rabiscos livres. As ferramentas de caderno descritas acima estão implementadas.

Veja [Plano Mestre](docs/PLANO_MESTRE.md) e [Testes manuais](docs/TESTES.md).
