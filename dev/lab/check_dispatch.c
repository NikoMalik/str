#include <stdio.h>
#include <string.h>
#include "str_abi.h"

extern struct str_config chosen_cfg;
void dispatch_facts(const struct str_facts *);

int main(void) {
    struct str_facts f;
    uintptr_t anchor = (uintptr_t)str_memcpy;
    fwrite(&anchor, sizeof(anchor), 1, stdout);

    while (fread(&f, sizeof(f), 1, stdin) == 1) {
        char name[32] = {0};
        dispatch_facts(&f);

        if ((chosen_cfg.needs ^ f.bits) & STR_AVX512) {
            fprintf(stderr, "AVX512 mismatch for %s, needs=%#x bits=%#x\n", chosen_cfg.name, chosen_cfg.needs, f.bits);
            return 1;
        }

        strncpy(name, chosen_cfg.name, sizeof(name) - 1);
        fwrite(name, sizeof(name), 1, stdout);
        fwrite(&chosen_cfg.table, sizeof(chosen_cfg.table), 1, stdout);
    }

    return ferror(stdin) || ferror(stdout);
}
