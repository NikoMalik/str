#include <stdio.h>
#include "str_abi.h"

extern const unsigned char str_bundles[][BUNDLE_SIZE];
unsigned str_pick_bundle(const struct str_facts *);
void str_build_table(struct str_table *, const struct str_facts *, const void *);

int main(void) {
    struct str_facts f;
    uintptr_t anchor = (uintptr_t)str_memcpy;
    fwrite(&anchor, sizeof(anchor), 1, stdout);

    while (fread(&f, sizeof(f), 1, stdin) == 1) {
        unsigned idx = str_pick_bundle(&f);

        if (idx >= BUNDLE_COUNT) {
            return 1;
        }

        struct str_table table = {0};
        str_build_table(&table, &f, str_bundles[idx]);
        fwrite(&idx, sizeof(idx), 1, stdout);
        fwrite(&table, sizeof(table), 1, stdout);
    }

    return ferror(stdin) || ferror(stdout);
}
