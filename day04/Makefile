CFLAGS = -std=c17 -Wall -Wextra -Wpedantic -O2

all: day04 test

day04: main.c barcode.c barcode.h
	$(CC) $(CFLAGS) -o $@ main.c barcode.c

test_runner: test.c barcode.c barcode.h
	$(CC) $(CFLAGS) -o $@ test.c barcode.c

test: test_runner
	./test_runner

run: day04
	./day04 input.txt

clean:
	rm -f day04 test_runner

.PHONY: all test run clean
