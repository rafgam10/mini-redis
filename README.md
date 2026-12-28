# mini-redis

Projeto de estudos para construir um mini-Redis em C, em Linux.

Por enquanto, este repositório contém apenas o ambiente de desenvolvimento.
O executável imprime uma mensagem e encerra: **ainda não há servidor, protocolo
RESP ou comandos Redis implementados**.

## Requisitos

- GCC ou Clang com suporte a C17;
- GNU Make;
- GDB para depuração;
- Valgrind para verificar memória;
- clang-format para padronizar o código.

Essas ferramentas já estão disponíveis no ambiente atual. Em outra instalação
Ubuntu/Debian, podem ser instaladas com:

```sh
sudo apt update
sudo apt install build-essential clang gdb valgrind clang-format
```

`redis-cli` e `nc` também estão disponíveis neste ambiente e poderão ser usados
quando o servidor existir. Em outra máquina, os pacotes correspondentes são
`redis-tools` e `netcat-openbsd`; não é necessário instalar um servidor Redis.

## Compilar e executar

```sh
make
make run
```

O build padrão usa GCC, C17, `-Wall -Wextra -Wpedantic`, `-O0` e `-g3`.
O executável fica em `build/debug/mini-redis`.

Para usar Clang, limpe os artefatos antes de trocar de compilador:

```sh
make clean
make CC=clang
```

As variáveis `CPPFLAGS`, `CFLAGS`, `LDFLAGS` e `LDLIBS` aceitam opções adicionais.
A macro `_POSIX_C_SOURCE=200809L` habilita as interfaces POSIX que serão úteis
para sockets e outras funcionalidades do servidor.

## Testar e verificar memória

```sh
make test
make sanitize
make memcheck
```

- `make test`: verifica se o executável inicia, termina com sucesso e imprime
  a mensagem esperada. É apenas um teste da estrutura inicial, não do Redis;
  adapte `tests/smoke.sh` quando o programa passar a funcionar como servidor.
- `make sanitize`: compila e executa esse teste com AddressSanitizer e
  UndefinedBehaviorSanitizer. Os arquivos ficam em `build/sanitize/`, separados
  do debug, e erros detectados interrompem a execução.
- `make memcheck`: executa o build debug no Valgrind. Erros de memória e
  vazamentos fazem o comando falhar.

Não execute o binário com sanitizers dentro do Valgrind. Para usar o build
sanitizado diretamente:

```sh
make MODE=sanitize run
```

## Depurar e formatar

```sh
make
gdb --args build/debug/mini-redis
```

No GDB, use `break main`, `run`, `next` e `quit` para começar.

```sh
make format        # aplica o estilo definido em .clang-format
make format-check  # verifica o estilo sem modificar arquivos
make clean         # remove apenas build/
make help          # lista os comandos disponíveis
```

## Estrutura

```text
src/            Código-fonte; main.c contém apenas o ponto de entrada
include/        Headers públicos do projeto
tests/          Teste inicial de execução
build/          Objetos, dependências e executáveis (ignorado pelo Git)
Makefile        Compilação e ferramentas de desenvolvimento
.clang-format   Estilo de formatação
```

O Makefile inclui automaticamente os arquivos `src/*.c` e acompanha as
dependências de headers para recompilar os objetos afetados.
