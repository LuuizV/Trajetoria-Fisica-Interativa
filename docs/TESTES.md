# Testes de aceitação — Marco 0 v0.0.1

## Passos no GameMaker (Windows)

1. Usar a branch `main` no GitHub Desktop e executar `Fetch origin → Pull origin`.
2. Abrir `projeto-software-educativo/projeto-software-educativo.yyp` no GameMaker.
3. Conferir no Asset Browser a sala `rm_main` e o objeto `obj_app`.
4. Abrir `rm_main` e conferir que existe **uma única instância** de `obj_app`.
5. Pressionar **F5** e verificar se abre a tela **TRAJETORIA**.
6. Clicar em **INICIAR** e verificar que mostra **ESTRUTURA PRONTA**.
7. Clicar em **VOLTAR AO MENU** e verificar retorno à tela anterior.
8. Pressionar **ENTER** para iniciar e **ESC** para voltar.
9. Fechar o jogo e reabri-lo. Não deve haver erros nem travamentos.

**Esperado:** somente 2 telas estáticas. Não há exercício de Física nesta versão. Nada deve ser confundido com funcionalidade futura.

## Validações automatizadas

- `python tools/check_gamemaker.py` confere metadados e referências.
- GitHub Actions executa o mesmo script na branch e em PRs.
- A verificação automatizada **não compila** o projeto GameMaker nem certifica a sua execução.

## Registro de falhas

Em caso de erro, registrar:

- versão do GameMaker/IDE e runtime;
- qual etapa do teste falhou;
- erro completo e seu número de linha;
- screenshot opcional.

Integração: fazer merge de toda atualização concluída após revisão e verificações automatizadas. Não integrar com falhas críticas já conhecidas. O teste F5 deve ocorrer depois do merge, com eventual correção imediata e registro explícito do resultado.
