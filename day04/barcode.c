#include "barcode.h"

#include <stdbool.h>
#include <stdlib.h>

// seen[k] holds the color fixed so far for cycle position k, or '?'.
static bool fits_period(const char* barcode, size_t len, size_t p, char* seen) {
    for (size_t k = 0; k < p; k++) {
        seen[k] = '?';
    }
    for (size_t i = 0; i < len; i++) {
        char c = barcode[i];
        if (c == '?') {
            continue;
        }
        size_t k = i % p;
        if (seen[k] == '?') {
            seen[k] = c;
        } else if (seen[k] != c) {
            return false;
        }
    }
    return true;
}

size_t min_instructions(const char* barcode, size_t len) {
    char* seen = malloc(len > 0 ? len : 1);
    if (!seen) {
        abort();
    }
    size_t p = 1;
    while (p < len && !fits_period(barcode, len, p, seen)) {
        p++;
    }
    free(seen);
    return p;
}

size_t remove_newlines(char* text) {
    size_t out = 0;
    for (size_t i = 0; text[i] != '\0'; i++) {
        if (text[i] != '\n' && text[i] != '\r') {
            text[out++] = text[i];
        }
    }
    text[out] = '\0';
    return out;
}
