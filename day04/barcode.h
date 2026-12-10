#ifndef BARCODE_H
#define BARCODE_H

#include <stddef.h>

size_t min_instructions(const char* barcode, size_t len);
size_t remove_newlines(char* text);

#endif
