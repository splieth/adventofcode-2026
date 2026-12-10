#include <stdio.h>
#include <string.h>

#include "barcode.h"

static int failures = 0;

static void expect_min_instructions(const char* barcode, size_t want) {
    // given
    size_t len = strlen(barcode);

    // when
    size_t got = min_instructions(barcode, len);

    // then
    if (got != want) {
        printf("FAIL min_instructions(\"%s\") = %zu, want %zu\n", barcode, got, want);
        failures++;
    }
}

static void test_examples(void) {
    expect_min_instructions("rgbrgbrgbr", 3);
    expect_min_instructions("?rv", 2);
    expect_min_instructions("o??v???y", 5);
    expect_min_instructions("??bg?v??", 4);
    expect_min_instructions("??b?????", 1);
    expect_min_instructions("???", 1);
}

static void test_without_repetition(void) {
    expect_min_instructions("roygbv", 6);
}

static void test_example_total(void) {
    // given
    const char* barcodes[] = {"rgbrgbrgbr", "?rv", "o??v???y", "??bg?v??", "??b?????", "???"};
    size_t count = sizeof barcodes / sizeof barcodes[0];

    // when
    size_t total = 0;
    for (size_t i = 0; i < count; i++) {
        total += min_instructions(barcodes[i], strlen(barcodes[i]));
    }

    // then
    if (total != 16) {
        printf("FAIL example total = %zu, want 16\n", total);
        failures++;
    }
}

static void test_remove_newlines(void) {
    // given
    char text[] = "rro??\n?g\r\n?g???\n";

    // when
    size_t len = remove_newlines(text);

    // then
    if (len != 12 || strcmp(text, "rro???g?g???") != 0) {
        printf("FAIL remove_newlines = \"%s\" (%zu), want \"rro???g?g???\" (12)\n", text, len);
        failures++;
    }
}

static void test_part2_example(void) {
    // given
    char document[] =
        "rro??\n?g\n?g???\n??r?????\n??g?\n??\nyy?v?o\n???v\n"
        "b?g??\n?y??v?or\n????r?o\n??\n?????\n?r??v?r\n";
    size_t len = remove_newlines(document);

    // when
    size_t got = min_instructions(document, len);

    // then
    if (strcmp(document, "rro???g?g?????r???????g???yy?v?o???vb?g???y??v?or????r?o????????r??v?r") != 0) {
        printf("FAIL joined barcode = \"%s\"\n", document);
        failures++;
    }
    if (got != 16) {
        printf("FAIL part 2 example = %zu, want 16\n", got);
        failures++;
    }
}

int main(void) {
    test_examples();
    test_without_repetition();
    test_example_total();
    test_remove_newlines();
    test_part2_example();
    if (failures == 0) {
        printf("ok\n");
    }
    return failures == 0 ? 0 : 1;
}
