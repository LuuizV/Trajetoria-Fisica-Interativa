# Testes de aceitação — v0.1.1, fontes e IHC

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

## Testes automáticos

- `python tools/check_gamemaker.py`: integridade estrutural GameMaker.
- `python tools/check_menu_simulator.py`: regras de interface/estado e amostragem matemática.
- GitHub Actions executa os dois scripts após push/PR.

**Importante:** sem runtime GameMaker instalado no ambiente de desenvolvimento, não é possível alegar compilação ou teste visual real. Reportar erro com linha completa e versão do GameMaker para correção.
