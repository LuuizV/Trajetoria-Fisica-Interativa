# Edição visual no GameMaker — Trajetória

## Objetivo

A partir da v0.1.5, os elementos do cenário deixam de depender inteiramente de desenho por código. Eles são recursos **Sprites** e **Objects** nativos, adicionados como instâncias à sala `rm_main`. Podem ser vistos e alterados no **Room Editor** e no **Sprite Editor**.

**Atenção:** isto é a **primeira etapa da migração**, não uma conversão de toda a GUI. Cabeçalhos, painel de respostas, régua e menus ainda são desenhados no evento `Draw GUI`, pois exibem valores dinâmicos; não são arrastáveis na sala neste marco. A migração dessas áreas para UI Layers/objetos próprios deverá ser tratada separadamente, após teste F5 do cenário.

## Recursos nativos

| Instância na sala | Objeto | Sprite | Como editar |
| --- | --- | --- | --- |
| Solo | `obj_solo` | `spr_solo` | Mover verticalmente muda a altura física do solo. `Scale Y` muda sua espessura visual |
| Bandeira | `obj_bandeira` | `spr_alvo` | Sprite Editor muda a aparência; mover instância ajusta o offset em relação ao alvo calculado |
| Dica | `obj_dica` | `spr_dica` | Mover a instância reposiciona o botão na tela; Sprite Editor muda aparência e tamanho |
| Carro | `obj_carro` | `spr_carro` | Sprite Editor muda o veículo; mover a instância altera seu offset gráfico |
| Canhão | `obj_canhao` | `spr_roda` | Sprite Editor muda a base; mover X altera a origem física de disparo |
| Cano do canhão | — | `spr_cano` | Sprite Editor muda o cano, cuja rotação acompanha o ângulo selecionado |

## Artes ilustradas aplicadas (v0.1.6)

Foram substituídos os desenhos provisórios por três artes geradas para o projeto:
um carro vermelho, uma bandeira amarela e um canhão metálico. O canhão foi
recortado em duas camadas compatíveis para continuar girando ao ajustar o ângulo.

- `spr_carro`: 86 × 56, origem **85,55** (base dianteira), alinhada ao solo.
- `spr_alvo`: 46 × 95, origem **14,94** (base da haste), alinhada ao alvo.
- `spr_roda`: 137 × 110, origem **53,86** (apoio do canhão).
- `spr_cano`: 137 × 110, origem **53,47** (pivô de giro do cano).

As imagens estão disponíveis tanto na moldura da animação quanto na camada de
edição dos sprites, para permitir modificações no Sprite Editor. **Se mudar a
origem do canhão ou o desenho do cano**, confira com F5 se o giro continua
alinhado à base e ao lançamento. Os desenhos nativos do solo e do botão DICA
continuam os mesmos nesta atualização.

## Passo a passo no GameMaker

1. Abra `projeto-software-educativo.yyp`, e abra a sala **rm_main**.
2. Expanda a camada **Instances**. Selecione `obj_solo`.
3. No Inspector, altere `Y` para subir/descer a superfície de colisão. Valor inicial: **550**, versus o anterior **590**. Não use valores muito altos: o canhão e o alvo precisam permanecer abaixo do cabeçalho de questões.
4. Altere `Scale Y` do solo para aumentar ou reduzir a profundidade do terreno. Valor inicial **10** em um sprite de **8 px**, produzindo 80 px de altura. `Scale X` inicial **320** em um sprite de 4 px cobre os 1280 px da sala.
5. Para alterar a cor, o formato ou o desenho do terreno, abra o sprite **spr_solo** no Sprite Editor. Há uma faixa verde superior e terra escura abaixo.
6. Abra **spr_alvo**, **spr_carro**, **spr_roda** ou **spr_cano** para modificar a aparência dos elementos correspondentes.
7. Mova `obj_dica` na sala para reposicionar o botão **DICA**. Sua área de clique acompanhará a nova posição.
8. Execute o projeto com **F5** e teste cada uma das três modalidades. As coordenadas do cenário são lógicas (1280 × 720) e permanecem escaladas proporcionalmente com a janela.

## Comportamento da bandeira

A posição X do alvo depende da distância gerada pela Física. Por isso, o código posiciona a bandeira de acordo com a distância calculada e utiliza a instância `obj_bandeira` como referência de ajuste visual.

Os valores iniciais da instância são **X=600 e Y=550**. Alterá-los introduz um deslocamento visual em relação ao alvo físico, sem mudar o cálculo. Não remova a referência ao alvo calculado.

## Dicas pedagógicas

- Clique no botão visual **DICA** ou pressione **H** antes de testar.
- Se o estudante errar, a tela de resultado explica o efeito observado; ao voltar à tentativa, a dica reaparece.
- **Oblíquo:** destaca que o alcance depende de seno de duas vezes o ângulo, evitando sugerir incorretamente que aumentar o ângulo sempre aumenta o alcance.
- **Horizontal:** explica se a velocidade horizontal precisa aumentar ou diminuir.
- **MRUV:** explica a relação inversa entre desaceleração e distância de parada.
- A dica não revela a resposta numérica do desafio.

## O que permanece no código e por quê

- Simulação e parâmetros físicos, pois devem responder dinamicamente aos dados.
- Texto do alvo e HUD, que mudam conforme a missão.
- Menus, régua e cartões de resultado, que ainda usam `Draw GUI`.

**Próximo passo arquitetural:** migrar botões, painéis e texto para recursos de UI do GameMaker e reduzir a dependência de coordenadas fixas. Essa migração exige revisar e testar especialmente os eventos do mouse, a ordem de camadas e a responsividade; não deve ser declarada concluída apenas porque o cenário já está no editor.

## Checklist rápido

- [ ] A sala abre com 6 instâncias, incluindo os 5 objetos visuais.
- [ ] Os 6 sprites aparecem no Asset Browser e podem ser editados.
- [ ] O chão aparece na altura da instância e cobre a largura da sala.
- [ ] A bandeira usa o sprite e não mostra mais o texto `Margem: ±2 m`.
- [ ] O carro e o canhão usam seus novos sprites.
- [ ] O cano gira corretamente ao alterar o ângulo.
- [ ] O botão DICA responde após movê-lo no Room Editor.
- [ ] Dicas corretas aparecem em MRUV e lançamento horizontal.
- [ ] A tolerância de 2 metros ainda funciona em acertos e erros.
- [ ] Menu, controles, seis fases e F11 continuam funcionando.

**Observação:** testes automatizados não substituem abrir o projeto no GameMaker, compilar e executar no Windows.
