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

## Canhão articulado e origem da bolinha (v0.1.7)

A implementação usa duas peças com arquivos de imagem e origens próprias:

| Componente | Recurso | Tamanho | Origem personalizada |
| --- | --- | --- | --- |
| Base e roda (fixa) | `spr_roda` | 100×98 | (50, 31) |
| Cano e suporte móvel | `spr_cano` | 124×113 | (57, 64) |

Ambas são desenhadas no **mesmo pivô de mundo** em `obj_app`. A base encosta no `GROUND_Y`; a posição X do pivô segue `obj_canhao`, que pode ser movido pela sala `rm_main`.

A boca da peça móvel fica aproximadamente no ponto local **(114, 34)**. Relativamente à origem `(57,64)`, isso corresponde a `(+57, −30)` pixels. A orientação natural da arte é **27,7585°**. O código rotaciona o cano por `angulo − 27,7585°` e calcula a posição de saída aplicando a mesma rotação ao vetor da boca.

**Física:** em vez de projetar uma bolinha a partir da roda, o lançamento usa o ponto real da boca para definir posição inicial. Sua altura acima do solo entra no cálculo do tempo de voo, a distância gerada para o alvo e a verificação de acerto. Assim, a bola permanece na boca em `t=0` e pousa no chão conforme o modelo de lançamento a partir de altura positiva.

Para editar no GameMaker:

1. Abra `spr_roda` para modificar somente a base; não inclua nela o cano.
2. Abra `spr_cano` para modificar somente a peça que gira; não inclua a roda fixa.
3. Use a ferramenta de origem personalizada para manter o encaixe do cano na base.
4. Se mudar a posição da abertura ou a origem de `spr_cano`, atualize **`CANNON_MUZZLE_DX`**, **`CANNON_MUZZLE_DY`** e **`CANNON_ART_ANGLE`** em `Create_0.gml`.
5. Se mudar o ponto de encaixe da base, ajuste sua origem no Sprite Editor.
6. Ao alterar a escala na sala, prefira **X e Y iguais** para preservar a orientação visual e física do cano.

A instância do canhão funciona como controlador de posição e escala; seu desenho automático é ocultado em execução para evitar uma segunda base. O desenho final dos dois sprites ocorre na camada GUI.

As outras artes permanecem: `spr_carro` é o carro vermelho; `spr_alvo` é a bandeira amarela. Solo e botão DICA continuam editáveis.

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
