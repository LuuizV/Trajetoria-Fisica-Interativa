# Caderno Investigativo — Trajetória v0.2.0

## Objetivo

Permitir que o estudante **colete evidências diretamente da questão**, organize cartões em posições livres, registre hipóteses e revise suas anotações ao testar fenômenos físicos.

A ferramenta não resolve automaticamente as questões e não altera o motor de Física, as três tentativas ou a pontuação.

## Como abrir e coletar

1. Inicie uma expedição com as seis fases.
2. No cabeçalho do desafio, clique em qualquer uma das quatro etiquetas de dados, identificadas por **+**. O caderno abre com o cartão correspondente.
3. Para abrir sem adicionar dados, clique no botão **CADERNO [C]** ou pressione `C`.
4. Na coluna lateral, clique em qualquer um dos cinco dados disponíveis. A quinta evidência é a incógnita. É permitido clicar repetidamente para obter cópias.
5. Use os botões de página `<` / `>` para consultar páginas de fases já alcançadas, sem alterar o estado da fase jogada.

Os cartões refletem os **parâmetros reais gerados para a expedição**. Nenhum valor é inferido do texto por expressões regulares.

## Organizar os cartões

- Segure o botão esquerdo sobre um cartão e arraste. O cartão selecionado é trazido para a frente.
- Os cartões não podem ultrapassar a área útil de trabalho.
- Clique em um cartão para selecioná-lo. A seleção fica destacada em ciano.
- `Tab` seleciona o próximo cartão. As setas movimentam o selecionado.
- `D` ou **DUPLICAR** cria outra cópia.
- `Delete` ou **EXCLUIR** apaga o selecionado.
- Cada fase admite até 40 cartões.

As cores distinguem dado, incógnita e anotação, mas os cartões também possuem rótulos.

## Criar anotações

1. Clique em **NOVA NOTA** ou pressione `N`.
2. Digite texto em português brasileiro; utilize backspace normalmente.
3. Pressione `Shift+Enter` ou clique em **NOVA LINHA** para separar cálculos.
4. Pressione `Enter` ou clique em **SALVAR** para concluir.
5. Pressione `Esc` ou clique em **CANCELAR** para desfazer a edição atual.
6. Selecione a nota e use **EDITAR** ou `E` para alterá-la novamente.

Até 400 caracteres são guardados por anotação. O cartão apresenta uma prévia; a edição exibe mais texto.

## Pausa, menu, histórico e salvamento

- A tela do caderno é sobreposta ao laboratório e **congela o avanço do Step físico** até fechar.
- A mesma fase conserva seus cartões e posições entre abrir/fechar o caderno, pausar e voltar ao menu.
- O estado completo da expedição — fases geradas, valores, resultados, tentativas, pontos e caderno — é salvo localmente a cada ação importante e em intervalos de até três segundos durante a partida.
- Ao reabrir o jogo, use **CONTINUAR EXPEDIÇÃO**. Os desafios não são sorteados novamente.
- Ao concluir as seis fases, use `C` na tela final para revisar as páginas. O menu mantém a opção **REVISAR EXPEDIÇÃO**.
- **NOVA EXPEDIÇÃO** inicia outros valores e zera intencionalmente a organização anterior.

O arquivo local `trajetoria_caderno_v2.sav` usa JSON serializado em buffer UTF-8 no armazenamento isolado do GameMaker. Não é enviado à internet. Se a gravação falhar, o rodapé informa **Falha ao salvar**; se funcionar, **Salvo no computador**.

Um arquivo ausente ou incompatível não impedirá iniciar uma expedição nova.

## Escopo e evolução

Implementado: evidências clicáveis, área de trabalho livre, duplicar, excluir, selecionar, mover por teclado, texto editável, múltiplas linhas, páginas por fase, salvamento e restauração local.

Futuro: editor de fórmulas, cartões conectados por linhas, rabiscos à mão, histórico de versões, exportação e calculadora.

## Roteiro de aceite no Windows

- [ ] Abrir o arquivo `.yyp` no GameMaker e executar com F5.
- [ ] Testar uma fonte de dados diferente em cada modalidade: oblíquo, horizontal e frenagem.
- [ ] Conferir que clicar no dado do cabeçalho abre o cartão correto, com unidade e valor.
- [ ] Duplicar, arrastar, selecionar, mover por teclado e excluir cartões.
- [ ] Inserir uma anotação com acentos e múltiplas linhas, cancelar uma edição e salvar outra.
- [ ] Alternar páginas já alcançadas, sem modificar as tentativas.
- [ ] Abrir caderno durante uma animação e verificar que o projétil fica imóvel enquanto ele está aberto.
- [ ] Redimensionar a janela e testar clique e arraste após F11.
- [ ] Retornar ao menu e continuar a mesma partida.
- [ ] Fechar e reabrir o executável; conferir valores, notas, posições e progresso.
- [ ] Reiniciar uma nova expedição e verificar que notas antigas não são usadas em novos valores.
- [ ] Testar textos com á, ã, ç, °, ² e vírgula decimal.
- [ ] Confirmar que o jogo mantém os seis desafios, três tentativas e explicações de Física.

**Importante:** GitHub Actions valida estrutura e contratos em GML, mas não executa o GameMaker. A verificação visual e funcional acima é necessária antes de considerar o marco homologado.
