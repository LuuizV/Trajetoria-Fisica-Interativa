# Testes de aceitação — Trajetória

## v0.4.8 — Reinício, tentativas e notação

- [ ] Errar uma fase fácil de cada modalidade, reiniciar antes de tentar novamente e conferir novos dados e tentativa preservada.
- [ ] Errar em fases intermediárias e difíceis, reiniciar e acertar: duas estrelas após um erro; uma após dois; após três erros, resolução sem nova tentativa.
- [ ] Reiniciar antes da primeira submissão; abrir e fechar o menu; cancelar reinício: sem penalidade.
- [ ] Interromper a animação, voltar ao catálogo, alternar modalidade e retomar a fase; conferir tentativas, estrelas e ausência de duplicações.
- [ ] Fechar a janela após uma submissão, recuperar a sessão e conferir a continuidade, inclusive no modo expedição.
- [ ] Repetir uma fase concluída: novo exercício, melhor marca legítima preservada.
- [ ] Conferir PDF, histórico e catálogo; verificar índices matemáticos e legibilidade em 960×540 e 1280×720.
- [ ] Compilar e executar no GameMaker Windows.

## v0.4.7 — Acabamento e sessão

- [ ] Conferir logotipo sem cortes, quatro miniaturas proporcionais e títulos simples no catálogo.
- [ ] Conferir logotipos estilizados nas fases e ausência da faixa amarela sob a bandeira.
- [ ] Concluir uma fase, repetir e voltar ao menu; manter a melhor quantidade de estrelas.
- [ ] Encerrar normalmente e abrir o jogo: estrelas e concluídas zeradas, mesmo com arquivo de progresso antigo.
- [ ] Interromper uma sessão, recuperar e conferir as estrelas; repetir descartando a sessão e conferir zero.
- [ ] Exportar PDF e confirmar que os dados da sessão e a versão estão corretos.

## v0.4.6 — Identidade, catálogo e menu sobreposto

- [ ] Abrir `desenvolvimento-seguro` e executar F5; conferir o nome Física Interativa na janela, menu, Sobre e PDF.
- [ ] Rolar os quatro cartões pela roda e arrastar a barra; clicar nas partes visíveis, inclusive no título e na arte.
- [ ] Navegar por setas/Tab, Enter e Esc; a seleção deve permanecer visível e Voltar fixo.
- [ ] Retornar das fases ao catálogo sem perder sua posição de rolagem.
- [ ] Verificar os três títulos, a arte da expedição e os contadores de fases e estrelas; repetir uma fase sem duplicar estrelas.
- [ ] Conferir bordas verde, laranja e vermelha nas fases 1–2, 3–4 e 5–6 e o foco visível.
- [ ] Na frenagem, rodas e bandeira sobre o asfalto, linhas amarelas ao fundo da pista e vegetação nos acostamentos.
- [ ] Abrir Menu durante ajuste, simulação e resultado; o relógio físico e as tentativas não avançam.
- [ ] Fechar com X, Esc e Continuar jogando; abrir Configurações e voltar ao mesmo menu.
- [ ] Cancelar e confirmar Reiniciar fase; o histórico anterior permanece e a pontuação não duplica.
- [ ] Ir ao menu principal e Continuar partida; restaurar o estado e os valores anteriores.
- [ ] Verificar a interface em 960×540, 1280×720 e tela cheia.

A lista abaixo mantém os testes históricos; onde houver diferenças de interface, prevalecem os requisitos da versão atual.

## Preparação

1. No GitHub Desktop, selecione `desenvolvimento-seguro` e execute **Fetch origin → Pull origin**.
2. Abra `projeto-software-educativo/projeto-software-educativo.yyp` no GameMaker 2024.14.x.
3. Pressione F5. Verifique se não surgem erros de carregamento, compilação ou runtime.

## Menu / IHC

- [ ] O menu **TRAJETÓRIA** aparece com título, proposta do jogo e quatro opções.
- [ ] Botões de mouse respondem em toda a área visual, inclusive na borda.
- [ ] ↑ e ↓ percorrem as opções, Enter/Espaço ativa, a opção selecionada é destacada.
- [ ] **Como jogar** descreve objetivo, ajustes, simulação, tentativas e pausas.
- [ ] **Sobre o jogo** abre uma tela legível; Esc e Voltar retornam.
- [ ] **Sair** exige confirmação e **Cancelar** funciona.
- [ ] Pressionar Esc no menu não encerra o jogo sem confirmação.
- [ ] Ao iniciar partida, retornar ao menu não apaga a rodada.
- [ ] Com partida ativa, o menu oferece **Continuar** e **Nova partida**.
- [ ] **Nova partida** exige confirmação, permite cancelar e só zera ao confirmar.

## Mecânicas preservadas

- [ ] Existem **6 fases**, com a sequência **oblíquo → horizontal → MRUV → oblíquo → horizontal → MRUV**.
- [ ] A tela exibe enunciado, grandeza ajustável, unidades, alvo e progresso.
- [ ] Ajustes por ↑↓ (passo grande), ←→ (passo pequeno), roda do mouse e clique/arraste na régua.
- [ ] **TESTAR** e Enter executam a simulação.
- [ ] Esc durante uma simulação pausa sem avançar o relógio físico.
- [ ] A pausa permite **Retomar**, **Menu principal** e **Reiniciar**; Reiniciar exige confirmação.
- [ ] Uma tentativa fora do alvo exibe a diferença e permite até 3 tentativas.
- [ ] Uma tentativa bem-sucedida pontua e apresenta explicação.
- [ ] Após 3 tentativas erradas, a explicação é exibida e a próxima fase é acessível.
- [ ] O placar final exibe a pontuação e oferece jogar novamente ou voltar ao menu.
- [ ] Nenhum botão, tecla ou fluxo gera erros de variáveis não inicializadas.

## Texto, fonte e acessibilidade — v0.1.1

- [ ] O título **TRAJETÓRIA** e os textos com acentos aparecem corretamente.
- [ ] Nenhum caractere é substituído por quadrado ou aparece faltando.
- [ ] Conferir especialmente: **á, à, ã, â, é, ê, í, ó, ô, õ, ú, ç, °, ² e ±**.
- [ ] Textos do menu, Como jogar, Sobre, pausa e resultados estão legíveis.
- [ ] As mensagens de erro são compreensíveis e usam português correto.
- [ ] A fonte é visualmente consistente no menu, no HUD e nas explicações.
- [ ] O tamanho de fonte não provoca sobreposição ou corte de linhas.
- [ ] A régua, a roda e as setas ajustam pelo passo fino; os botões −/+ foram removidos.
- [ ] Arraste do controle deslizante, setas, roda e botão TESTAR continuam funcionando.
- [ ] Foco do teclado e destaque ao passar o mouse permanecem distinguíveis.

## Correção de layout e redimensionamento — v0.1.2

- [ ] A barra de controle apresenta **valor da grandeza → botão − → régua → botão + → TESTAR**, sem sobreposição.
- [ ] Os rótulos antigos «SETAS/RODA», «AJUSTE FINO» e «ARRASTE PARA AJUSTAR» não aparecem mais sobrepostos.
- [ ] O arraste da régua, os botões − e + e a tecla Enter funcionam normalmente na resolução inicial.
- [ ] Redimensionar para **960×540**, **1280×720**, **1366×768**, **1600×900**, **1920×1080** e **1920×1200**; confirmar que a interface fica inteiramente visível.
- [ ] Em proporção 4:3 ou 16:10, a simulação permanece sem deformações (margens proporcionais).
- [ ] Após redimensionar, o clique na régua e nos botões continua coincidindo com a posição visual.
- [ ] **F11** alterna tela cheia/janela sem perder a missão e sem desalinhar o mouse.
- [ ] As telas **Menu, Como jogar, Sobre, Pausa, Resultado e Final** mantêm texto legível sem cortes nas resoluções testadas.
- [ ] O alvo, a régua de distância no solo e o HUD não ficam ocultos ao usar tela cheia.
- [ ] Durante uma simulação, redimensionar a janela não altera tempo físico, pontuação nem tentativas.
- [ ] Ao minimizar e restaurar a janela, o GUI continua visível e não gera divisões por zero.

Os testes automáticos verificam fórmulas de escalonamento, geometria da barra e regressões; **não** substituem a execução no GameMaker.

## HUD educativo e resultados — v0.1.3

- [ ] **Oblíquo:** a pergunta apresenta o alvo; as etiquetas mostram velocidade, gravidade e ausência de resistência do ar.
- [ ] **Horizontal:** a pergunta solicita a velocidade; as etiquetas mostram altura, gravidade e ausência de resistência do ar.
- [ ] **Frenagem:** a pergunta solicita desaceleração; as etiquetas mostram velocidade inicial, distância e hipótese de frenagem constante.
- [ ] O cabeçalho mantém título, pontos, tentativas e seis marcadores discretos sem cortar a pergunta.
- [ ] O alvo exibe **ALVO X m** e **Margem: ±2 m** separadamente.
- [ ] Um erro mostra **distância alcançada / alvo / diferença** e uma dica que não entrega a resposta numérica.
- [ ] Ao acertar ou esgotar as tentativas, o jogo apresenta a explicação matemática.
- [ ] O botão de repetir ou avançar ocupa exatamente a área clicável em resoluções diferentes.
- [ ] A barra inferior, canhão, alvo e terreno permanecem intactos.
- [ ] Pausa, Retomar, Menu, Reiniciar e F11 continuam funcionando.
- [ ] Não há sobreposição entre texto e botões em 960×540, 1280×720 e 1920×1080.

## Régua sem botões redundantes — v0.1.4

- [ ] Não há botões **+ ou −** na barra inferior em nenhuma modalidade.
- [ ] O **valor atual** aparece diretamente **abaixo do marcador móvel** da régua.
- [ ] Ao alterar o ângulo/velocidade/desaceleração, o valor acompanha horizontalmente a bolinha.
- [ ] As extremidades mínima e máxima permanecem identificadas acima da régua.
- [ ] O valor não colide com os rótulos nem com o botão TESTAR nas extremidades.
- [ ] Arraste, clique, roda do mouse e setas continuam ajustando a grandeza.
- [ ] Após testar, o valor selecionado permanece legível sem alterar o resultado físico.
- [ ] Redimensionar e alternar F11 não desloca o marcador da área clicável.

## Edição visual nativa, solo e dicas — v0.1.5

- [ ] A sala rm_main mostra instâncias de solo, bandeira, dica, carro e canhão.
- [ ] Os sprites desses elementos abrem no Sprite Editor.
- [ ] Alterar a posição Y do obj_solo modifica a altura da superfície física ao executar.
- [ ] Alterar Scale Y do obj_solo aumenta a profundidade visual da terra sem distorcer a Física.
- [ ] A bandeira segue o alvo calculado e o texto "Margem: ±2 m" não aparece acima dela.
- [ ] A zona de tolerância permanece ±2 m internamente; teste acerto e erro.
- [ ] O carro usa sprite nativo na fase de frenagem.
- [ ] O cano usa sprite nativo e gira de acordo com o ângulo escolhido.
- [ ] O botão DICA pode ser reposicionado e continua clicável nas novas coordenadas.
- [ ] Tecla H abre/fecha a dica; após erro, a dica aparece ao voltar a tentar.
- [ ] As dicas não revelam a resposta e são coerentes com cada tipo de movimento.
- [ ] Repetir testes com F11 e resolução de janela diferente.
- [ ] Menu, pontuação, seis desafios e três tentativas não apresentam regressões.

## Testes automáticos

- `python tools/check_gamemaker.py`: integridade estrutural GameMaker.
- `python tools/check_menu_simulator.py`: regras de interface/estado e amostragem matemática.
- GitHub Actions executa os dois scripts após push/PR.

**Importante:** sem runtime GameMaker instalado no ambiente de desenvolvimento, não é possível alegar compilação ou teste visual real. Reportar erro com linha completa e versão do GameMaker para correção.

## Correção de carregamento dos sprites — GameMaker 2024.14

- [ ] O projeto `.yyp` abre sem erros de JSON nos sprites `spr_alvo`, `spr_cano`, `spr_carro`, `spr_dica`, `spr_roda` e `spr_solo`.
- [ ] Cada recurso de sprite possui `sequence.resourceVersion = "2.0"`, conforme a estrutura nativa do GameMaker.
- [ ] Conferir visualmente os sprites no Asset Browser e executar F5 após atualizar a main.
- [ ] A alteração dos metadados não muda a aparência dos sprites, a Física, os controles ou as fases.

O teste `tools/check_gamemaker.py` agora inspeciona recursos aninhados que tenham `resourceType`, impedindo omissões de `resourceVersion` como a que bloqueou o carregamento. Ele não substitui a importação real na IDE.

## Sprites ilustrados — v0.1.6

- [ ] Abrir `rm_main` e os sprites `spr_carro`, `spr_alvo`, `spr_roda` e `spr_cano` sem erros de parsing.
- [ ] Os desenhos são os aprovados: carro vermelho, bandeira amarela e canhão metálico.
- [ ] Todos os sprites podem ser modificados pelo Sprite Editor, inclusive camadas.
- [ ] O carro anda com a simulação de MRUV e permanece apoiado no terreno.
- [ ] A bandeira acompanha a distância variável do alvo e mantém a margem somente no cálculo.
- [ ] A base do canhão fica no chão e o cano gira conforme o valor da régua sem deslocar o suporte.
- [ ] As trajetórias, as três modalidades, o menu, a tela cheia e o feedback continuam funcionando.
- [ ] Os PNGs das camadas têm o mesmo conteúdo dos quadros, dimensões corretas e origens coerentes.
- [ ] O teste de regressão rejeita imagens trocadas ou campos `sequence.resourceVersion` ausentes.

Os testes automatizados conferem os arquivos e a ligação da arte com o GML. O teste visual e a compilação **F5 no GameMaker Windows ainda são necessários**.

## Testes do canhão articulado — v0.1.7

- [ ] O GameMaker carrega `spr_roda` e `spr_cano`, inclusive sua `sequence.resourceVersion`.
- [ ] A base do canhão fica fixa no chão e não aparece duplicada.
- [ ] Ao ajustar 5°, 20°, 45°, 70° e 85°, só o cano gira; a base não gira.
- [ ] O eixo do cano permanece encaixado na base durante a rotação.
- [ ] Ao clicar em TESTAR, **a bolinha surge na boca do cano no primeiro quadro**.
- [ ] A primeira marca da trajetória coincide com a boca, não com a roda.
- [ ] O arco continua suave e o projétil pousa no nível do solo.
- [ ] A distância atingida exibida no resultado coincide com o local onde a bolinha pousa.
- [ ] Um ângulo correto gerado pelo jogo atinge o alvo dentro da tolerância de ±2 m.
- [ ] Verificar ângulos baixos e altos e velocidades 20, 22, 25, 28 e 30 m/s.
- [ ] Repetir com janela redimensionada e com F11; alvo, base e bolinha permanecem alinhados.
- [ ] Conferir também lançamento horizontal e frenagem: sem regressões visuais e físicas.
- [ ] Confirmar que o Sprite Editor permite alterar separadamente a base e o cano.

Os testes estruturais e matemáticos do GitHub Actions não substituem a execução do GameMaker com F5.
