CC ?= cc
CFLAGS ?= -O2 -Wall -Wextra

.PHONY: all test clean

all: shell

shell: shell.c
	$(CC) $(CFLAGS) shell.c -o shell

test: shell
	sh tests/run.sh

clean:
	rm -f shell
