#!/bin/sh
set -eu

binary=${1:?Uso: sh tests/smoke.sh caminho/do/executavel}
expected='mini-redis: ambiente de desenvolvimento pronto.'

if ! actual=$("$binary"); then
    printf 'ERRO: o executavel nao terminou com sucesso.\n' >&2
    exit 1
fi

if [ "$actual" != "$expected" ]; then
    printf 'ERRO: saida inesperada: %s\n' "$actual" >&2
    exit 1
fi

printf 'OK: inicializacao do executavel.\n'
