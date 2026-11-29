# PLANO MESTRE v1.0 — Trajetória

**Projeto:** Trajetória — Laboratório Interativo de Física
**Repositório:** `LuuizV/projeto-software-educativo`
**Plataforma inicial:** Windows / GameMaker 2024.14.x
**Linguagem:** GML
**Público-alvo:** estudantes do Ensino Médio
**Situação:** interface da v0.1.4 restaurada após a remoção integral do Caderno Investigativo v0.2.0; execução local com F5 deve ser confirmada.

## Objetivo central

Ensinar conceitos de Física através do ciclo **Problema → Hipótese → Cálculo → Simulação → Observação → Explicação → Nova tentativa**.

O foco é compreensão física; pontuação e efeitos visuais são secundários.

## Regras obrigatórias para todas as atualizações

1. Ler a versão atual do GitHub antes de começar.
2. Construir um marco por vez, com escopo fechado e sem extras.
3. Separar interface, dados, motor físico e avaliação conforme o projeto crescer.
4. Usar `questoes_fisica_v3.json` como fonte de desafios, após validar cada fórmula e parâmetro.
5. Não executar expressões arbitrárias vindas do JSON. Associar o desafio a funções próprias testadas.
6. Trabalhar em branch de desenvolvimento e integrar cada atualização concluída à `main` por pull request; não manter entregas prontas apenas em branches.
7. Rodar verificação estrutural e matemática; **não confundir CI com compilação GML**.
8. Após revisão e aprovação dos testes automatizados disponíveis, **fazer merge na `main` sempre ao concluir cada atualização**, conforme preferência do responsável. A compilação com **F5 no GameMaker** é uma validação posterior obrigatória a registrar; não afirmar que foi testado enquanto estiver pendente.
9. Corrigir todos os erros críticos antes de avançar ao próximo marco.
10. Registrar testes, bugs e decisões no repositório.
11. Não reutilizar os objetos nem scripts defeituosos do protótipo antigo.
12. Exigir que exemplos e feedback descrevam fenômenos físicos corretamente.

## Marcos / critérios de aprovação

### v0.0.1 — Base mínima (ESTE MARCO)

**Entregas:** projeto nativo `.yyp`, uma sala `rm_main`, objeto `obj_app`, eventos Create/Step/Draw GUI, menu com botão INICIAR, tela de confirmação, botão VOLTAR e instruções, documentação e teste estrutural.

**Aprovado quando:** GameMaker abre o `.yyp`, F5 compila, a tela aparece, clicar em INICIAR/ENTER muda de tela e VOLTAR/ESC retorna sem erros.

**Fora do escopo:** JSON, cálculos, sprites, simulações, pontuação, histórico, calculadora e caderno. Não gerar salas ou recursos adicionais vazios.

### v0.1.0 — Primeira missão jogável

**Missão:** Questão 1, **Rota de colisão**, do JSON v3.

Duas naves em MRU frontal. O escudo deve iniciar no tempo `d / (vA + vB) - carga`.

**Entregas:** carregar e validar somente a questão 1; exibir distância, velocidades e carga; entrada numérica com decimais; animação das naves; escudo; avaliação com 2% de tolerância; feedback sobre cedo/correto/tarde; repetir sem reiniciar.

**Aprovado quando:** uma rodada completa com resposta correta, antecipada e tardia funciona e os cálculos/visualização correspondem.

**Atenção:** validar cenário e intervalos que garantam tempo de acionamento não negativo. A carga completa não deverá ser tratada como escudo que pode permanecer ativo sem limite, pois o enunciado exige o momento exato.

### v0.2.0 — Ensino e ferramentas

**Entregas:** significado das variáveis, fórmula e sua dedução, dicas progressivas, explicação do resultado, caderno para anotações e calculadora básica com uso intuitivo.

**Aprovado quando:** o aluno consegue resolver o exercício com apoio interno, sem instruções do desenvolvedor.

### v0.3.0 — Domínio progressivo

**Entregas:** variações parametrizadas válidas; 3 acertos consecutivos em problemas diferentes; erro zera sequência mas conserva histórico; registro de tentativas e dicas; persistência local; desbloqueio do próximo conteúdo.

**Aprovado quando:** sequência e progresso persistem ao reiniciar. Três acertos são apenas um indicador operacional de domínio, não prova conclusiva de aprendizagem.

### v0.4.0 — Identidade visual

**Entregas:** gráficos consistentes dos pacotes recebidos, com licença confirmada para redistribuição, melhorias de acessibilidade e organização sem sacrificar legibilidade.

**Aprovado quando:** interface testada por usuários e sem bloqueios de uso.

### v0.5.0 — Lançamento oblíquo

**Entregas:** nova missão com motor de Física separado de interface/feedback e reutilização da arquitetura existente.

**Aprovado quando:** novo tipo de desafio utiliza o mesmo fluxo sem reescrever os componentes centrais.

## Estrutura do projeto

```text
projeto-software-educativo/
  projeto-software-educativo.yyp
  rooms/rm_main/
  objects/obj_app/
  options/
docs/
  PLANO_MESTRE.md
  TESTES.md
tools/
  check_gamemaker.py
```

Na v0.1.0 em diante, acrescentar `scripts/`, `datafiles/` e objetos de cena apenas conforme necessário.

## Princípios pedagógicos

- Enunciado e objetivo compreensíveis.
- Manipular grandezas e observar consequências reais de parâmetros.
- Feedback explicativo, não apenas certo/errado.
- Tentar novamente sem punição arbitrária.
- Dicas progressivas que não revelam imediatamente toda a resposta.
- Registros de tentativas, uso de dicas e progresso quando implementados.

## Validação técnica contínua

- Metadados `.yyp`/`.yy` completos e compatíveis com GameMaker.
- Instâncias `$GMRInstance: v4` com `frozen:false`.
- Recurso `obj_app` único em `rm_main`.
- Existência de cada evento mencionado em `obj_app.yy`.
- GML simples, sem referências indevidas a funções locais em outro escopo.
- Verificação automática de estrutura + teste manual de compilação em Windows.
- Publicar atualizações concluídas na `main` após verificações automatizadas e revisão; registrar expressamente quando faltar a validação local com F5. Se houver falha crítica conhecida, corrigir antes de integrar. A aprovação do marco continua dependendo dos testes reais no GameMaker.

## Limites e escopo

Nesta fase não implementar as 40 missões de uma vez, multiplayer, contas, combate espacial, inventário, editor de fases, IA generativa, rankings, órbitas realistas ou efeitos caros.

**Regra final:** uma versão pequena, verificada e funcional vale mais que uma versão extensa e instável.


## Decisão de escopo — v0.1.0 (28/11/2026)

**Pedido posterior:** reaproveitar o jogo GameMaker do arquivo `Simulador_Claude (2).zip` e criar um menu mais profissional, com atenção especial à IHC.

Esta decisão **substitui apenas o escopo originalmente previsto para a v0.1.0**. A primeira integração do banco `questoes_fisica_v3.json` (missão Rota de colisão) passa a ser uma etapa futura, após o simulador reaproveitado estar validado no GameMaker.

### Implementação concreta da v0.1.0

- Preservar e adaptar os três modelos matemáticos já existentes (lançamento oblíquo, horizontal, frenagem).
- Preservar 6 fases, gerador de desafios, 3 tentativas, pontuação e resolução.
- Redesenhar o menu com hierarquia visual, elementos geométricos, contraste adequado e navegação consistente.
- Habilitar mouse e teclado para seleção, ajustes e início de simulação.
- Pausar com Esc, oferecer retomada, retorno ao menu com sessão em memória e reinício mediante confirmação.
- Evitar importação de scripts redundantes e da pasta `.git` presente no ZIP.
- Atualizar documentação e acrescentar testes automáticos de integridade e fórmulas.

### Critérios de aceite

1. O GameMaker abre o YYP, compila e executa sem erro.
2. Menu, ajuda, saída, confirmação, continuar e reiniciar funcionam com mouse e teclado.
3. As 6 fases são jogáveis, incluindo acertos, erros e conclusão.
4. A pausa não avança a simulação nem perde o progresso.
5. Os controles visuais não ocultam o enunciado nem o alvo de forma impeditiva.
6. O GitHub Actions passa nos testes estruturais e numéricos.
7. Merge na `main` após testes automatizados, mantendo o resultado do teste manual com F5 identificado como pendente até confirmação do usuário.

**Não incluído:** sprites de terceiros, banco de 40 questões, caderno, calculadora, progressão persistente ou contas de estudantes.

### Próximos incrementos após validar a v0.1.0

- Polimento de textos e escalas com observação direta das telas no GameMaker.
- Separar progressivamente física, controle de desafios e apresentação sem mudar o funcionamento validado.
- Integrar a missão Rota de colisão do JSON com um motor de avaliação desacoplado.
- Acrescentar ferramentas pedagógicas, histórico e evolução por domínio.

## Atualização v0.1.1 — Fonte e aprimoramento de IHC

**Motivação:** relato de caracteres com renderização incorreta e inconsistências de idioma durante a execução.

### Entregas do marco

1. Adotar Segoe UI como fonte de sistema no Windows, com alternativa Arial.
2. Carregar caracteres de U+0020 até U+00FF para português, símbolo °, ² e ±.
3. Definir três tamanhos de fonte para corpo, destaque e título, sem novos recursos .yy.
4. Padronizar os textos de botões, instruções e feedbacks em português brasileiro.
5. Corrigir as mensagens de erro por distância antes ou além do alvo.
6. Melhorar legibilidade, hierarquia tipográfica, rótulos e espaçamentos.
7. Acrescentar botões de ajuste fino - e + ao controle deslizante.
8. Criar verificações automatizadas que detectem caracteres sem glifo na faixa adotada.
9. Integrar o PR na main após testes, conforme regra permanente.

**Critério técnico:** arquivos continuam válidos, ações e fórmulas não regrediram e testes automatizados passaram.

**Validação visual pendente:** verificar no GameMaker que a fonte carrega, todos os acentos são exibidos, textos não se sobrepõem e controles funcionam com F5. Fontes de sistema são adequadas ao alvo Windows atual, mas, para outras plataformas, deverão ser migradas para recursos embutidos do GameMaker.

**Próximas prioridades:** validar capturas reais de todas as telas, depois separar scripts e avançar para integração de novos desafios educativos.

## Atualização v0.1.2 — Redimensionamento e legibilidade dos controles

**Origem:** captura real enviada com múltiplos rótulos sobrepostos na barra inferior e solicitação de resolução dinâmica.

### Escopo

1. Manter o **espaço lógico de 1280×720** e permitir redimensionamento da janela.
2. Escalar uniformemente por `min(largura/1280, altura/720)`, centralizando com margens para preservar proporção.
3. Ajustar `display_set_gui_maximise` quando o tamanho da janela mudar, sem recarregar a sala.
4. Usar as coordenadas da camada GUI para o mouse, com controles sincronizados a uma única geometria.
5. Habilitar alternância para tela cheia via **F11** e pelo Windows.
6. Definir tamanho mínimo de 960×540 para proteger legibilidade.
7. Substituir rótulos conflitantes por instrução única e reposicionar o controle ao lado do ângulo/valor exibido.
8. Preservar as seis fases, os três modelos de Física, a pontuação e o menu.
9. Testar geometria em proporções 4:3, 16:9, 16:10 e ultrawide; executar CI e integrar na `main`.

**Critério de qualidade:** nenhuma sobreposição conhecida no painel de entrada e nenhum desalinhamento entre desenho e área clicável após redimensionamento.

**Limitação:** a geometria e a matemática são validadas no CI. A conferência visual, o ajuste do mouse na GPU e a execução no GameMaker Windows dependem do teste F5 local.


## Atualização v0.1.3 — Refinamento educativo e visual

**Origem:** análise da captura da interface real após a v0.1.2. Decisão: preservar a estrutura, deixar a pergunta e os controles claros e reduzir a densidade visual, sem refazer o projeto.

### Entregas

1. Separar objetivo da missão e dados de entrada nas três modalidades atuais.
2. Exibir cabeçalho compacto em três níveis: fase/placar, pergunta e etiquetas de valores físicos.
3. Adicionar progresso discreto das seis fases com marcadores por etapa.
4. Melhorar a sinalização do alvo, separando distância de margem de acerto.
5. Reorganizar o feedback em três comparações: distância obtida, alvo e diferença.
6. Oferecer uma dica didática contextual após erro; apresentar a resolução quando a fase for concluída.
7. Centralizar visualmente a janela de resultado e sincronizar o clique com o mesmo layout.
8. Preservar controles, responsividade proporcional, três fórmulas físicas, seis desafios e pontuação.
9. Ampliar os testes estáticos para detectar regressão de enunciado longo, geometria e painel de resultados.
10. Realizar merge na `main` após os testes automáticos e registrar a necessidade de validar F5 localmente.

**Fora do escopo:** integrar o JSON de 40 questões, adicionar novas simulações, alterar os modelos físicos, imagens externas ou persistência.

**Critério de aceitação visual:** na janela padrão e no mínimo 960×540, pergunta e dados ficam legíveis, cabeçalho não invade a simulação e o painel de resultados não cobre a ação de avançar. Testar manualmente cada uma das três modalidades e os três resultados (acerto, erro com nova tentativa e fim das tentativas).

## Atualização v0.1.4 — Barra simplificada (solicitação de IHC)

- Remover completamente botões `+` e `−` do desenho, do código de cliques e do helper.
- Ampliar a régua utilizando o espaço liberado, sem mudar os modelos físicos.
- Mostrar o **valor da grandeza selecionada abaixo da bolinha**, acompanhando a posição em tempo real.
- Manter limites mínimos e máximos acima das extremidades, sem sobreposições.
- Preservar ajustes por clique/arraste, roda e teclado.
- Verificar sincronização entre área clicável, rótulo e marcador em resoluções distintas.
- Criar testes que detectam retorno dos botões removidos e posição incorreta do valor.
- Atualizar `main` por PR após CI, conforme orientação permanente.

## Decisão posterior — remoção do Caderno Investigativo

A implementação do Caderno Investigativo v0.2.0 foi **retirada integralmente** após o teste e a avaliação negativa do responsável pelo projeto.

A aplicação retorna à interface e às mecânicas anteriores à implementação do caderno, preservando as seis fases, os três modelos de Física, os controles de ângulo/velocidade/frenagem, a responsividade e a remoção do painel de telemetria.

O código do caderno, suas dependências, os arquivos de documentação exclusivos, os testes de caderno e seu fluxo de persistência foram removidos da versão atual.

**Não reintroduzir o caderno ou recursos relacionados sem um novo pedido explícito.** O registro Git anterior permanece disponível para auditoria ou recuperação, se desejada.

O projeto não apaga automaticamente arquivos locais de salvamento criados pela versão descontinuada, para evitar exclusão inesperada de dados do usuário.

## Atualização v0.1.5 — Início da migração para recursos visuais nativos

**Requisito:** o usuário quer alterar elementos do jogo diretamente pelos editores visuais do GameMaker, em vez de depender de mudanças em scripts GML.

Entregas:
- Recursos de sprite e objetos nativos para solo, bandeira, carro, canhão/cano e botão de dica.
- Instâncias na sala `rm_main`, permitindo reposicionamento e escala visual no Room Editor.
- Posição vertical física do solo derivada da instância `obj_solo` e origem horizontal do lançamento derivada de `obj_canhao`.
- Solo mais alto, com faixa de grama e faixa de terra editáveis no Sprite Editor.
- Remoção somente do texto visual de margem acima do alvo; tolerância de 2 metros preservada.
- Dicas contextuais antes e depois de erro, com botão editável por sprite e posição da instância.
- Preservação de resolução proporcional, seis fases, três motores físicos, animações e pontuação.

**Limite importante:** esta entrega migra os elementos visuais do cenário. Não declarar que a interface inteira é arrastável no Room Editor: cabeçalhos, menus, textos dinâmicos, régua e resultados ainda dependem de `Draw GUI`.

**Próxima etapa antes de afirmar edição visual integral:** reconstruir painéis e controles com objetos/componentes ou UI Layers editáveis no GameMaker, mantendo a lógica de entrada e escala. Confirmar o suporte exato da IDE 2024.14 usada pelo usuário, testar visualmente cada cena e evitar arquivos `.yy` inválidos.

Guia: `docs/EDICAO_VISUAL_GAMEMAKER.md`. A compilação e a execução com F5 no GameMaker Windows permanecem pendentes até verificação local.

## v0.1.6 — Integração das artes ilustradas na main

**Decisão:** atualizar os recursos de sprite que já existem no repositório principal, sem empregar a cópia antiga `Simulador_Claude` como fonte de código.

1. Substituir os PNGs de `spr_carro`, `spr_alvo`, `spr_roda` e `spr_cano` por versões otimizadas das três artes geradas e aprovadas.
2. Manter quadro, camada editável e metadados `.yy` sincronizados, incluindo `sequence.resourceVersion = "2.0"`.
3. Ajustar as origens para que carro e bandeira fiquem sobre o solo e cano/base permaneçam alinhados ao girar.
4. Preservar as seis fases, as três fórmulas físicas, a barra de ajuste, as dicas e o cenário existente.
5. Executar testes automáticos de integridade do recurso, hash de PNG, layout e física.
6. Integrar via PR com squash merge para `main` após os testes.
7. Não declarar a compilação visual concluída sem F5 no GameMaker real.

**Limitação mantida:** painel e textos são dinâmicos em Draw GUI, portanto nem todos os controles da interface são arrastáveis no Room Editor. Os sprites ilustrados são recursos nativos editáveis pelo Sprite Editor.

## Correção v0.1.7 — Canhão articulado com boca física

**Origem:** o teste visual do GameMaker mostrou a base e o cano sobrepostos de forma incorreta e o projétil saindo da base.

**Entregas:**
- Substituir as imagens dos sprites nativos existentes `spr_roda` e `spr_cano`, com base fixa e cano móvel gerados especificamente para o jogo.
- Preservar recursos e caminhos no `.yyp` e `.yy`, alterando somente o PNG do quadro, a camada correspondente, dimensões e origens.
- Construir um pivô compartilhado e calcular a boca a partir do mesmo sprite e da mesma rotação usados pelo desenho.
- Iniciar bolinha e trilha na boca do cano, sem salto visual.
- Corrigir lançamento oblíquo com altura de saída real: `t = [vy + sqrt(vy² + 2*g*h)] / g`; distância final `x0 + vx*t`.
- Gerar os alvos com o modelo corrigido e atualizar explicação didática, mantendo ±2 m de margem de acerto.
- Evitar renderizar a instância do canhão duas vezes.
- Preservar menu, barra de ângulo, responsividade, carro, bandeira, dicas e as seis fases.
- Testar geometria de imagens, assinatura/hash PNG, ângulos e velocidades na CI; exigir teste F5 para validar a imagem e o compilador GameMaker.

**Fonte única:** desenvolver diretamente na `main` do repositório GitHub via branches de trabalho e PRs. Não integrar projetos ZIP paralelos.
