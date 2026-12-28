CC = gcc
CLANG_FORMAT ?= clang-format
MODE ?= debug

CPPFLAGS ?=
CFLAGS ?=
LDFLAGS ?=
LDLIBS ?=

BASE_CPPFLAGS := -Iinclude -D_POSIX_C_SOURCE=200809L
BASE_CFLAGS := -std=c17 -Wall -Wextra -Wpedantic

ifeq ($(MODE),debug)
MODE_CFLAGS := -O0 -g3
else ifeq ($(MODE),sanitize)
MODE_CFLAGS := -O1 -g3 -fsanitize=address,undefined -fno-omit-frame-pointer \
	-fno-sanitize-recover=all
MODE_LDFLAGS := -fsanitize=address,undefined
else
$(error MODE invalido: use debug ou sanitize)
endif

BUILD_DIR := build/$(MODE)
TARGET := $(BUILD_DIR)/mini-redis
SOURCES := $(wildcard src/*.c)
OBJECTS := $(patsubst src/%.c,$(BUILD_DIR)/%.o,$(SOURCES))
DEPS := $(OBJECTS:.o=.d)
FORMAT_FILES := $(wildcard src/*.c include/*.h tests/*.c tests/*.h)

.DEFAULT_GOAL := all
.PHONY: all run test sanitize memcheck format format-check clean help

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(CC) $(LDFLAGS) $(MODE_LDFLAGS) $^ $(LDLIBS) -o $@

$(BUILD_DIR)/%.o: src/%.c
	mkdir -p $(@D)
	$(CC) $(BASE_CPPFLAGS) $(CPPFLAGS) $(BASE_CFLAGS) $(CFLAGS) $(MODE_CFLAGS) -MMD -MP -c $< -o $@

run: $(TARGET)
	./$(TARGET)

test: $(TARGET)
	sh tests/smoke.sh "./$(TARGET)"

sanitize:
	$(MAKE) MODE=sanitize test

memcheck:
	$(MAKE) MODE=debug all
	valgrind --leak-check=full --show-leak-kinds=all --track-origins=yes \
		--errors-for-leak-kinds=all --error-exitcode=1 ./build/debug/mini-redis

format:
	$(CLANG_FORMAT) -i $(FORMAT_FILES)

format-check:
	$(CLANG_FORMAT) --dry-run --Werror $(FORMAT_FILES)

clean:
	$(RM) -r build

help:
	@printf '%s\n' \
		'make              Compila em modo debug' \
		'make run          Executa o programa' \
		'make test         Executa o teste de inicializacao' \
		'make sanitize     Compila e testa com ASan e UBSan' \
		'make memcheck     Executa o build debug no Valgrind' \
		'make format       Formata arquivos C e headers' \
		'make format-check Verifica a formatacao sem alterar arquivos' \
		'make clean        Remove os arquivos gerados em build/'

-include $(DEPS)
