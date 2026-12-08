<div align="center">

<img src="projeto-software-educativo/sprites/spr_logo_trajetoria/85168961-8683-56c7-9c6a-283409957002.png" alt="Logotipo do Trajetória — Física Interativa" width="420">

# Trajetória — Física Interativa

**Aprenda Cinemática resolvendo desafios em simulações interativas.**

[![Versão](https://img.shields.io/github/v/release/LuuizV/Trajetoria-Fisica-Interativa?style=flat-square&label=vers%C3%A3o&color=25865b)](https://github.com/LuuizV/Trajetoria-Fisica-Interativa/releases/latest)
![Windows](https://img.shields.io/badge/Windows-0078D4?style=flat-square)
![GameMaker](https://img.shields.io/badge/GameMaker-000000?style=flat-square&logo=gamemaker&logoColor=white)
![GML](https://img.shields.io/badge/GML-269D60?style=flat-square)
[![Licença](https://img.shields.io/badge/licen%C3%A7a-uso%20educacional%20gratuito-4B5563?style=flat-square)](LICENSE)
![Offline](https://img.shields.io/badge/offline-sem%20internet-64748B?style=flat-square)

[![Baixar jogo para Windows](https://img.shields.io/badge/BAIXAR%20JOGO-Windows-25865b?style=for-the-badge)](https://github.com/LuuizV/Trajetoria-Fisica-Interativa/releases/latest)

[Funcionalidades](#funcionalidades) · [Instalação](#instalação-e-uso) · [Histórico](#histórico-de-desenvolvimento) · [Equipe](#equipe) · [Licença](#licença-e-créditos)

**Universidade Estadual do Sudoeste da Bahia — UESB**

</div>

---

Software educativo desenvolvido no Curso de Ciência da Computação da Universidade Estadual do Sudoeste da Bahia (UESB), para a disciplina Software Educativo.

O Trajetória oferece atividades interativas de Cinemática destinadas a estudantes do Ensino Médio e de cursos preparatórios. A proposta combina resolução dirigida de exercícios, simulação física, feedback e acompanhamento do desempenho, como recurso complementar ao ensino de Física.

## Funcionalidades

- Três modalidades: lançamento oblíquo com estilingue, lançamento horizontal e frenagem (MRUV).
- 18 fases individuais, distribuídas entre três níveis de dificuldade, além de uma expedição com seis desafios.
- Simulações analíticas, três tentativas por exercício, feedback e resoluções matemáticas.
- Guia de Física com orientações, grandezas e equações.
- Progresso por sessão, classificação por estrelas e histórico de tentativas.
- Recuperação local de sessões interrompidas e exportação de relatório individual em PDF.
- Navegação por mouse e teclado, janela redimensionável e modo tela cheia.

## Tecnologia

O jogo utiliza GameMaker e GML, com execução local no Windows, sem necessidade de conexão à internet. A interface utiliza coordenadas lógicas de 1280 × 720 e janela mínima de 960 × 540. Os dados de aprendizagem são armazenados em checkpoints JSON locais.

## Instalação e uso

1. Baixe o instalador executável na [release mais recente](https://github.com/LuuizV/Trajetoria-Fisica-Interativa/releases/latest).
2. Execute o arquivo e siga as instruções do instalador.
3. Abra o Trajetória e selecione **Jogar** para escolher uma modalidade e fase.
4. Utilize os controles para ajustar os parâmetros e **Testar** para executar a simulação.
5. Consulte **Meu desempenho** para acompanhar a sessão ou exportar o relatório em PDF.

Não é necessário instalar o GameMaker para utilizar o jogo compilado.

### Controles

| Controle | Ação |
|---|---|
| Mouse, setas e Tab | Navegar ou ajustar valores |
| Enter / Espaço | Confirmar ou testar |
| H | Abrir ou fechar o guia |
| Esc | Voltar ou abrir o menu |
| F11 | Alternar tela cheia |
| Shift durante a simulação | Acelerar a animação |

## Histórico de desenvolvimento

O projeto foi desenvolvido inicialmente em ambiente local durante aproximadamente um mês, antes de sua incorporação ao GitHub. O histórico de versões disponível neste repositório representa a continuidade do desenvolvimento a partir da adoção do controle de versionamento.

## Desenvolvimento e validação

- Versão atual do código: **0.4.8**.
- Branch principal: `main`.
- Branch de desenvolvimento: `desenvolvimento-seguro`.

A v0.4.8 introduz correções de reinício, tentativas, registros de desempenho e apresentação das fórmulas matemáticas. O instalador da v0.4.8 está disponível na seção [Releases](https://github.com/LuuizV/Trajetoria-Fisica-Interativa/releases/latest). A homologação manual no Windows ainda está pendente.

Para abrir o código-fonte, utilize o arquivo `projeto-software-educativo/projeto-software-educativo.yyp` no GameMaker 2024.14.x. Os verificadores de estrutura e regressão podem ser executados com:

```bash
python tools/check_gamemaker.py
python tools/check_menu_simulator.py
```

Esses verificadores não substituem a compilação e os testes manuais no GameMaker.

Documentação: [Histórico de versões](CHANGELOG.md), [Testes de aceitação](docs/TESTES.md) e [Manual de edição visual](docs/EDICAO_VISUAL_GAMEMAKER.md).

## Privacidade e uso pedagógico

O jogo funciona offline e não mantém contas de usuário nem envia automaticamente registros a servidores. O nome do estudante é solicitado para a exportação do PDF, cujo destino é selecionado pelo próprio usuário. O compartilhamento com o docente ocorre fora do jogo. A equipe recomenda que os resultados sejam utilizados como apoio à orientação pedagógica, e não como prova isolada de aprendizagem.

## Equipe

- Luiz Vicente Gomes Jirardi
- Isis Caroline Lima Viana
- Raimundo José Santiago Netto
- Marcus Vinicius Magalhães França Filho
- Kauan Rocha Barbosa
- Raí Baleeiro Alves Silva
- Jader Levi Nascimento A. Azevedo

**Professor:** Gidevaldo Novais dos Santos.

## Licença e créditos

O Trajetória adota uma [licença proprietária de uso educacional gratuito](LICENSE). A modificação, redistribuição e comercialização das partes originais dependem de autorização dos respectivos titulares.

Recursos de terceiros preservam suas licenças originais. Os elementos gráficos de Kenney utilizados no projeto são disponibilizados sob [CC0](https://creativecommons.org/publicdomain/zero/1.0/). As fontes Segoe UI e Arial são carregadas do sistema Windows, sem redistribuição de arquivos de fonte.
