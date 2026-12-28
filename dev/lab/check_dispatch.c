#include <stdio.h>
#include <string.h>
#include "str_abi.h"

extern struct str_config chosen_cfg;
extern uintptr_t copy_no_slot_3, copy_of_slot_3, copy_of_slot_4, fill_slot_3;
extern size_t copy_no_cut_2, copy_of_cut_2, copy_of_cut_3, fill_cut_2;
void dispatch_facts(const struct str_facts *);

_Static_assert(offsetof(struct str_config, masked_copy_width) == 12, "masked copy width offset");
_Static_assert(offsetof(struct str_config, table) == 16, "dispatch table offset");
_Static_assert(sizeof(struct str_table) == 51 * sizeof(uintptr_t), "dispatch_facts copies 51 words");

int main(void) {
    struct str_facts f;
    uintptr_t anchor = (uintptr_t)str_memcpy;
    fwrite(&anchor, sizeof(anchor), 1, stdout);

    while (fread(&f, sizeof(f), 1, stdin) == 1) {
        char name[32] = {0};
        dispatch_facts(&f);

        if (memcmp(&str_table, &chosen_cfg.table, sizeof(str_table)) != 0) {
            fprintf(stderr, "published table mismatch for %s\n", chosen_cfg.name);
            return 1;
        }

        if ((chosen_cfg.needs ^ f.bits) & STR_AVX512) {
            fprintf(stderr, "AVX512 mismatch for %s, needs=%#x bits=%#x\n", chosen_cfg.name, chosen_cfg.needs, f.bits);
            return 1;
        }

        unsigned width = (f.bits & STR_AVX512) ? ((f.bits & STR_ZMM) ? 64 : 32) : 0;

        if (chosen_cfg.masked_copy_width != width) {
            fprintf(stderr, "masked copy width mismatch for %s, got %u expected %u\n", chosen_cfg.name,
                    chosen_cfg.masked_copy_width, width);
            return 1;
        }

        strncpy(name, chosen_cfg.name, sizeof(name) - 1);
        fwrite(name, sizeof(name), 1, stdout);
        fwrite(&chosen_cfg.table, sizeof(chosen_cfg.table), 1, stdout);
        const uintptr_t extra[] = {
            copy_no_cut_2, copy_no_slot_3,
            copy_of_cut_2, copy_of_slot_3,
            copy_of_cut_3, copy_of_slot_4,
            fill_cut_2, fill_slot_3,
        };
        fwrite(extra, sizeof(extra), 1, stdout);
    }

    return ferror(stdin) || ferror(stdout);
}
