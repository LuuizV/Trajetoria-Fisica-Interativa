# Trajetória — Física Interativa

**v0.4.8 — Correções de tentativas, progresso e notação matemática.**

Reiniciar uma atividade em andamento preserva as tentativas consumidas. Nas fases fáceis, uma nova tentativa após erro utiliza parâmetros diferentes. Uma atividade interrompida pode ser retomada pelo catálogo com os registros preservados; uma nova sessão continua zerando o progresso. A submissão é registrada no checkpoint antes da animação, e a repetição de uma atividade encerrada gera um exercício independente. O guia e as resoluções apresentam índices matemáticos desenhados na fonte existente.

Os fundos de campo, penhasco e estrada ficam em `spr_campo_organico`, `spr_penhasco_organico` e `spr_estrada_organica`. Cada fundo tem um quadro e uma camada editável no Sprite Editor ; os cartões utilizam ilustrações próprias. As superfícies de jogo continuam desenhadas no Draw GUI a partir de `GROUND_Y`, e a plataforma do lançamento horizontal acompanha a altura do exercício. O HUD, as áreas clicáveis e os diagramas também são definidos em GML.

Os sprites de estilingue, bola, alvo, carro, bandeira, guia, estrela e vento utilizam as artes aprovadas do projeto. Campo e penhasco foram atualizados com os novos fundos; a estrada conserva a direção visual do pack Background Elements, de Kenney ([CC0](https://creativecommons.org/publicdomain/zero/1.0/)). O elástico, a trajetória e as superfícies continuam em GML. A bola é puxada de acordo com a velocidade inicial e o ângulo; o elástico passa pelo centro da bola e a soltura antecede a simulação física. O alvo ampliado conserva a margem de acerto de 2 m, sem marcas brancas redundantes no cenário. A régua ocupa uma faixa separada, a escala do lançamento oblíquo varia conforme a dificuldade e os objetos respeitam o plano de contato.

Selecione **Jogar** para navegar pelo catálogo vertical e escolher uma das 18 fases ou iniciar uma expedição completa. Cada modalidade apresenta fases concluídas e estrelas (até 18 por modalidade, 54 no total). O primeiro acerto vale três, duas ou uma estrela conforme a tentativa. O melhor resultado de cada fase é mantido apenas na sessão de aprendizagem atual. Uma nova sessão começa sem estrelas ou fases concluídas; voltar ao menu ou repetir uma fase não apaga esse progresso. Se uma sessão interrompida for recuperada, seus registros restauram as melhores estrelas de cada fase. O arquivo antigo `trajetoria-progresso.ini` não é mais utilizado. Use o botão **Dicas** ou a tecla **H** para consultar as explicações e pausar a simulação.

Na prática de lançamento oblíquo, arraste o alvo nas fases fáceis, ajuste o ângulo nas intermediárias e considere o vento nas difíceis. As fases 5 e 6 do lançamento horizontal também têm vento a favor e contrário, respectivamente. A seta horizontal pré-lançamento representa a velocidade inicial. Os lançamentos usam um alvo deitado sobre o chão. A frenagem usa a bandeira.

Os detalhes a seguir registram a base histórica do projeto.

Este projeto GameMaker (GML) recupera os mecanismos úteis de `Simulador_Claude (2).zip` e substitui a apresentação inicial por uma navegação visual orientada a aprendizagem.

## Funcionalidades implementadas

- **6 fases por partida** em 3 conteúdos: lançamento oblíquo, lançamento horizontal e frenagem (MRUV).
- Valores gerados para cada rodada; até **3 tentativas** por fase.
- Simulações analíticas dos movimentos, alvos e trajetórias anteriores.
- Resultados com margem de 2 metros, explicações matemáticas e pontuação.
- **Menu centralizado** com logotipo, Jogar, Continuar partida quando disponível, Meu desempenho, Como jogar, Configurações e Sair.
- **Menu** com retorno à partida preservada e configurações de vídeo.
- Navegação por mouse, roda e teclado, com **valor atual abaixo do marcador da régua**, sem botões − e +.
- Janela redimensionável, **F11 para tela cheia** e preservação proporcional da cena (16:9) com margens laterais/superiores quando necessário.

O jogo original foi utilizado como **referência concreta para as três mecânicas e o fluxo de seis fases**. Não foram importados o diretório `.git` nem os scripts duplicados do ZIP. A implementação permanece no `obj_app` do projeto atual para evitar erros de metadados ao criar novos recursos GameMaker.


## Tipografia e idioma

A interface utiliza **Segoe UI** no Windows, em tamanhos diferentes para corpo, destaques e títulos. Se ela não estiver disponível, tenta **Arial**. São carregados os caracteres **Unicode 32 a 255** (Latin-1), que incluem vogais acentuadas, cedilha, graus (°), expoente ² e sinais de pontuação usados no jogo.

- As fontes são obtidas do Windows em tempo de execução, sem distribuir arquivos TTF.
- A interface usa português brasileiro consistente, inclusive nos feedbacks matemáticos.
- O tamanho mínimo foi aumentado para melhorar leitura, com hierarquia tipográfica mais clara.
- O controle deslizante funciona por clique, arraste, teclado e roda do mouse; sem botões + e −.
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
- No painel inferior, o nome da grandeza fica à esquerda, a **régua com o valor móvel sob o marcador** ao centro e **Dicas** e **Testar** em áreas independentes à direita. O botão Menu retorna à tela principal sem perder a rodada.

## Correção do canhão articulado — v0.1.7

O canhão usa dois sprites independentes no GameMaker: `spr_roda` (**base fixa**) e `spr_cano` (**peça móvel**). A base fica apoiada no chão; o cano gira ao ajustar o ângulo. O pivô dos dois sprites é comum.

A **bolinha nasce na boca do cano** — não no centro da roda — e a trilha começa exatamente na mesma posição. O cálculo do lançamento oblíquo também foi atualizado: altura de saída, tempo de voo, alvo gerado, distância final e explicação didática utilizam a nova origem, preservando respostas corretas e a tolerância de ±2 m. A base deixou de ser desenhada duas vezes.

As duas imagens permanecem editáveis no Sprite Editor. Para modificar o pivô, as origens ou a boca do canhão, consulte o [manual de edição visual](docs/EDICAO_VISUAL_GAMEMAKER.md) antes de mudar as coordenadas.

**Fonte oficial do código consolidado: a branch `main`; desenvolvimento na branch `desenvolvimento-seguro`.** Não há dependência de projetos ZIP separados.

## Artes ilustradas integradas — v0.1.6

Os desenhos gerados para o Trajetória foram aplicados **na branch main do próprio projeto** (não no ZIP antigo):

- **`spr_carro`**: carro vermelho ilustrado, redimensionado e com origem na base dianteira, acompanhando a frente do veículo na frenagem.
- **`spr_alvo`**: bandeira amarela ilustrada, com origem na base da haste, acompanhando os alvos gerados em todas as modalidades.
- **`spr_roda` + `spr_cano`**: o canhão ilustrado foi separado em duas camadas de arte, suporte e cano, para continuar girando com o ângulo selecionado.

Os PNGs são salvos nas duas posições do recurso GameMaker: **quadro de animação** e **camada editável**; os `.yy` mantêm `sequence.resourceVersion = "2.0"` e origens customizadas. As seis fases, os cálculos e os controles foram preservados.

Esses visuais continuam editáveis pelo **Sprite Editor**, e o posicionamento geral usa as instâncias da sala `rm_main`.

## Primeira etapa de edição visual nativa

O cenário agora utiliza **Sprites** e **Objects** nativos: solo, bandeira, carro, roda/corpo do canhão, cano giratório e botão DICA. Esses recursos podem ser modificados diretamente no **Sprite Editor**; as instâncias podem ser movidas e escaladas na sala **rm_main** pelo **Room Editor**.

O solo foi elevado de Y=590 para Y=550 e sua espessura agora é determinada pela escala do sprite na sala. A bandeira não exibe mais o rótulo de margem, embora o cálculo de tolerância continue ativo.

O botão **DICA** também é um sprite reposicionável. Ele explica o conceito físico sem apresentar a solução numérica, inclusive após erro.

**Limite atual:** o jogo ainda possui textos e painéis dinâmicos desenhados por `Draw GUI`; eles **ainda não são editáveis por arraste** na sala. Converter toda a UI requer uma etapa adicional com UI Layers/objetos e revisão dos cliques responsivos.

[Manual de edição visual no GameMaker](docs/EDICAO_VISUAL_GAMEMAKER.md).

## Como testar no Windows

1. No GitHub Desktop, selecione a branch `desenvolvimento-seguro` e use **Fetch origin → Pull origin**.
2. Abra `projeto-software-educativo/projeto-software-educativo.yyp` no GameMaker 2024.14.x.
3. Pressione **F5**.
4. No menu: mouse ou **setas/Tab** para selecionar, **Enter/Espaço** para confirmar, **Esc** para voltar.
5. Durante uma fase: **↑↓** ajustam em passos maiores; **←→** em passos menores; clique/arraste a régua e veja o valor embaixo do marcador; **Enter/Espaço** ou **TESTAR** para executar.
6. Durante uma animação, **Shift** acelera. **Esc** ou **Menu** abre as opções sobre a partida; Continuar jogando fecha o painel sem avançar a simulação.
7. Redimensione a janela e pressione **F11** para verificar o ajuste proporcional. Teste o mouse novamente após mudar o tamanho.
8. Ao final, use **Nova expedição** ou **Menu principal**.

## Limites e validação

**Ainda não validado com F5 nesta máquina.** Os testes do GitHub Actions verificam estrutura, invariantes do fluxo e as fórmulas; não substituem compilação e navegação manual.

Esta versão não inclui o Caderno Investigativo, removido após avaliação de uso. O banco de 40 questões e a calculadora também não estão integrados.

Veja [Plano Mestre](docs/PLANO_MESTRE.md) e [Testes manuais](docs/TESTES.md).

## Sessão de aprendizagem e relatório

Abra **Meu desempenho** no menu principal para acompanhar os exercícios da sessão atual. Use **Histórico** para filtrar por modalidade e dificuldade ou revisar cada tentativa. O tempo ativo exclui menus, perda de foco e animações.

**Exportar relatório** pede o nome completo e abre a caixa de salvamento do Windows. O PDF reúne o resumo, os recortes por modalidade e dificuldade e o histórico. O nome só é usado na exportação. O estudante compartilha o PDF com o professor fora do jogo.

Use **Sair** no menu para encerrar normalmente. O fechamento direto pelo Windows pode contornar o diálogo do jogo; nesse caso, os dados pendentes são recuperáveis na próxima abertura. A recuperação restaura o histórico e marca o exercício que estava em andamento como abandonado. Os checkpoints temporários são alternados em dois arquivos; as estrelas são reconstruídas a partir dos registros da sessão recuperada.
