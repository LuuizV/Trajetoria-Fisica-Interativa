# PLANO MESTRE v1.0 — Trajetória

**Projeto:** Trajetória — Laboratório Interativo de Física
**Repositório:** `LuuizV/projeto-software-educativo`
**Plataforma inicial:** Windows / GameMaker 2024.14.x
**Linguagem:** GML
**Público-alvo:** estudantes do Ensino Médio
**Situação:** execução incremental, iniciando no Marco 0 (v0.0.1)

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
