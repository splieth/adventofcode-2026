#define _POSIX_C_SOURCE 200809L

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "barcode.h"

static char* read_file(const char* path) {
    FILE* f = fopen(path, "rb");
    if (!f) {
        perror(path);
        return NULL;
    }
    fseek(f, 0, SEEK_END);
    long size = ftell(f);
    rewind(f);
    char* text = malloc((size_t)size + 1);
    if (!text) {
        fclose(f);
        return NULL;
    }
    size_t read = fread(text, 1, (size_t)size, f);
    text[read] = '\0';
    fclose(f);
    return text;
}

static unsigned long long part1(const char* text) {
    unsigned long long total = 0;
    const char* line = text;
    while (*line != '\0') {
        size_t len = strcspn(line, "\r\n");
        if (len > 0) {
            total += min_instructions(line, len);
        }
        line += len;
        line += strspn(line, "\r\n");
    }
    return total;
}

static size_t part2(char* text) {
    size_t len = remove_newlines(text);
    return min_instructions(text, len);
}

int main(int argc, char** argv) {
    const char* path = argc > 1 ? argv[1] : "day04/input.txt";
    char* text = read_file(path);
    if (!text) {
        return 1;
    }
    printf("Part 1: %llu\n", part1(text));
    printf("Part 2: %zu\n", part2(text));
    free(text);
    return 0;
}
