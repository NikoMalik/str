#include <stdio.h>
#include "../lab/str_abi.h"

typedef uintptr_t picker(const struct str_facts *, unsigned);
extern picker pick_copy_no, pick_copy_of, pick_copy_ob, pick_fill, pick_chr;
extern picker ref_pick_copy_no, ref_pick_copy_of, ref_pick_copy_ob, ref_pick_fill, ref_pick_chr;
extern struct str_table ref_str_table;
extern void *ref_str_memcpy(void *, const void *, size_t);

static const struct {
    const char *name;
    picker *actual;
    picker *reference;
} families[] = {

    {"copy_no", pick_copy_no, ref_pick_copy_no},
    {"copy_of", pick_copy_of, ref_pick_copy_of},
    {"copy_ob", pick_copy_ob, ref_pick_copy_ob},
    {"fill", pick_fill, ref_pick_fill},
    {"chr", pick_chr, ref_pick_chr},
};

static unsigned long checks;

#define XLAT_BIAS (1l << 20)
static intptr_t xlat[2 * XLAT_BIAS];

static uintptr_t to_ref(uintptr_t off) {
    intptr_t i = (intptr_t)off + XLAT_BIAS;
    return i >= 0 && i < 2 * XLAT_BIAS ? (uintptr_t)xlat[i] : off;
}

static int check(const struct str_facts *f) {
    for (unsigned k = 0; k < 64; k++) {
        for (size_t i = 0; i < sizeof families / sizeof families[0]; i++) {
            uintptr_t got = to_ref(families[i].actual(f, k) - (uintptr_t)str_memcpy);
            uintptr_t want = families[i].reference(f, k) - (uintptr_t)ref_str_memcpy;

            if (got != want) {
                fprintf(stderr, "%s bits=%#x caches=%u,%u,%u,%u k=%u got=%#lx want=%#lx\n",
                        families[i].name, f->bits, f->l1_log2, f->l2_log2, f->l3_log2, f->l3_share_log2, k, got, want);
                return 1;
            }

            checks++;
        }
    }

    return 0;
}

static int check_table(void) {
    for (size_t off = 0; off < sizeof str_table; off += sizeof(uintptr_t)) {
        uintptr_t got, want;
        __builtin_memcpy(&got, (const u8 *)&str_table + off, sizeof got);
        __builtin_memcpy(&want, (const u8 *)&ref_str_table + off, sizeof want);

        if (off < offsetof(struct str_table, copy_no_cut)) {
            got = to_ref(got - (uintptr_t)str_memcpy);
            want -= (uintptr_t)ref_str_memcpy;
        }

        if (got != want) {
            fprintf(stderr, "str_table offset=%zu got=%#lx want=%#lx\n", off, got, want);
            return 1;
        }
    }

    return 0;
}

int main(int argc, char **argv) {
    if (argc != 2) {
        return 2;
    }

    for (long i = 0; i < 2 * XLAT_BIAS; i++) {
        xlat[i] = -1;
    }

    FILE *map = fopen(argv[1], "r");
    long a, r;

    if (!map) {
        return 2;
    }

    while (fscanf(map, "%ld %ld", &a, &r) == 2) {
        if (a + XLAT_BIAS < 0 || a + XLAT_BIAS >= 2 * XLAT_BIAS) {
            return 2;
        }

        xlat[a + XLAT_BIAS] = r;
    }

    fclose(map);

    if (check_table()) {
        return 1;
    }

    struct str_facts f;

    for (unsigned flags = 0; flags < 2048; flags += 16) {
        for (unsigned isa = 0; isa <= 15; isa = 2 * isa + 1) {
            f.bits = flags | isa;

            for (f.l1_log2 = 13; f.l1_log2 <= 17; f.l1_log2++) {
                for (f.l2_log2 = 16; f.l2_log2 <= 22; f.l2_log2++) {
                    for (f.l3_log2 = 21; f.l3_log2 <= 28; f.l3_log2++) {
                        for (f.l3_share_log2 = 17; f.l3_share_log2 <= 28; f.l3_share_log2++) {
                            if (check(&f)) {
                                return 1;
                            }
                        }
                    }
                }
            }
        }
    }

    printf("checked %lu kernel selections against the reference tree\n", checks);
    return 0;
}
