# Testes de aceitação — v0.1.3, HUD educativo e feedback

## Preparação

1. No GitHub Desktop, selecione `main` e execute **Fetch origin → Pull origin**.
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
- [ ] Botões **-** e **+** ajustam o valor pelo passo fino, de acordo com a grandeza.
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

## Testes automáticos

- `python tools/check_gamemaker.py`: integridade estrutural GameMaker.
- `python tools/check_menu_simulator.py`: regras de interface/estado e amostragem matemática.
- GitHub Actions executa os dois scripts após push/PR.

**Importante:** sem runtime GameMaker instalado no ambiente de desenvolvimento, não é possível alegar compilação ou teste visual real. Reportar erro com linha completa e versão do GameMaker para correção.
