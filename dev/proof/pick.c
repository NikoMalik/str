#include <stdio.h>
#include <string.h>
#include "../lab/str_abi.h"

typedef uintptr_t picker(const struct str_facts *, unsigned);
typedef const char *reference(const struct str_facts *, unsigned);
extern picker pick_copy_no, pick_copy_of, pick_copy_ob, pick_fill, pick_chr;
extern reference ref_pick_copy_no, ref_pick_copy_of, ref_pick_copy_ob, ref_pick_fill, ref_pick_chr;
extern void init_copy_no(const struct str_facts *);
extern void init_copy_of(const struct str_facts *);
extern void init_copy_ob(const struct str_facts *);
extern void init_fill(const struct str_facts *);
extern void init_chr(const struct str_facts *);
extern struct str_config chosen_cfg;
extern uintptr_t copy_no_slot_3, copy_of_slot_3, copy_of_slot_4, fill_slot_3;
extern size_t copy_no_cut_2, copy_of_cut_2, copy_of_cut_3, fill_cut_2;

static const struct {
    const char *name;
    picker *actual;
    reference *reference;
} families[] = {

    {"copy_no", pick_copy_no, ref_pick_copy_no},
    {"copy_of", pick_copy_of, ref_pick_copy_of},
    {"copy_ob", pick_copy_ob, ref_pick_copy_ob},
    {"fill", pick_fill, ref_pick_fill},
    {"chr", pick_chr, ref_pick_chr},
};

static unsigned long checks;

enum { NAMES_MAX = 4096 };

static struct {
    long offset;
    char name[96];
} names[NAMES_MAX];

static size_t nnames;

static struct {
    const char *want;
    long offset;
} cache[1024];

static long offset_of(const char *want) {
    size_t at = ((uintptr_t)want >> 3) % (sizeof cache / sizeof cache[0]);

    while (cache[at].want && cache[at].want != want) {
        at = (at + 1) % (sizeof cache / sizeof cache[0]);
    }

    if (!cache[at].want) {
        cache[at].want = want;
        cache[at].offset = -1;

        for (size_t i = 0; i < nnames; i++) {
            if (!strcmp(names[i].name, want)) {
                cache[at].offset = names[i].offset;
            }
        }
    }

    return cache[at].offset;
}

static int named(uintptr_t kernel, const char *want) {
    return (long)(kernel - (uintptr_t)str_memcpy) == offset_of(want);
}

static const char *name_of(uintptr_t kernel) {
    long offset = (long)(kernel - (uintptr_t)str_memcpy);

    for (size_t i = 0; i < nnames; i++) {
        if (names[i].offset == offset) {
            return names[i].name;
        }
    }

    return "?";
}

static uintptr_t range_kernel(picker *pick, size_t n) {
    const struct str_table *t = &chosen_cfg.table;

    if (pick == pick_chr) {
        return (uintptr_t)t->chr[(n > t->chr_cut[0]) + (n > t->chr_cut[1])];
    }

    if (pick == pick_fill) {
        return n > fill_cut_2 ? fill_slot_3 : (uintptr_t)t->fill[(n > t->fill_cut[0]) + (n > t->fill_cut[1])];
    }

    if (pick == pick_copy_ob) {
        return (uintptr_t)t->copy_ob[(n > t->copy_ob_cut[0]) + (n > t->copy_ob_cut[1])];
    }

    int forward = pick == pick_copy_of;
    const size_t *cuts = forward ? t->copy_of_cut : t->copy_no_cut;
    void *(*const *slots)(u8 *, const u8 *, size_t) = forward ? t->copy_of : t->copy_no;

    if (n <= cuts[0]) {
        return (uintptr_t)slots[0];
    }

    if (n <= cuts[1]) {
        return (uintptr_t)slots[1];
    }

    if (n <= (forward ? copy_of_cut_2 : copy_no_cut_2)) {
        return (uintptr_t)slots[2];
    }

    if (!forward) {
        return copy_no_slot_3;
    }

    return n <= copy_of_cut_3 ? copy_of_slot_3 : copy_of_slot_4;
}

static int check(const struct str_facts *f) {
    init_copy_no(f);
    init_copy_of(f);
    init_copy_ob(f);
    init_fill(f);
    init_chr(f);

    uintptr_t fill = 0;
    unsigned fill_ranges = 0;

    for (unsigned k = 0; k < 64; k++) {
        for (size_t i = 0; i < sizeof families / sizeof families[0]; i++) {
            uintptr_t kernel = families[i].actual(f, k);
            const char *want = families[i].reference(f, k);

            if (k >= (families[i].actual == pick_chr ? 4u : 9u)) {
                size_t lo = ((size_t)1 << k) + 1;
                size_t hi = k == 63 ? SIZE_MAX : (size_t)2 << k;

                uintptr_t expected = kernel;

                /* Without FSRM dispatch retains the first three fill ranges. */
                if (families[i].actual == pick_fill && !(f->bits & STR_FSRM)) {
                    if (kernel != fill && fill_ranges < STR_REGIMES) {
                        fill = kernel;
                        fill_ranges++;
                    }

                    expected = fill;
                }

                if (range_kernel(families[i].actual, lo) != expected || range_kernel(families[i].actual, hi) != expected) {
                    fprintf(stderr, "%s slots bits=%#x l2=%u share=%u k=%u\n", families[i].name, f->bits, f->l2_log2, f->l3_share_log2, k);
                    return 1;
                }
            }

            if (!named(kernel, want)) {
                fprintf(stderr, "%s bits=%#x caches=%u,%u,%u,%u k=%u got=%s want=%s\n",
                        families[i].name, f->bits, f->l1_log2, f->l2_log2, f->l3_log2, f->l3_share_log2, k, name_of(kernel), want);
                return 1;
            }

            checks++;
        }
    }

    return 0;
}

int main(int argc, char **argv) {
    if (argc != 2) {
        return 2;
    }

    FILE *map = fopen(argv[1], "r");

    if (!map) {
        return 2;
    }

    while (nnames < NAMES_MAX && fscanf(map, "%ld %95s", &names[nnames].offset, names[nnames].name) == 2) {
        nnames++;
    }

    fclose(map);

    struct str_facts f;

    for (unsigned flags = 0; flags < 4096; flags += 16) {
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

    printf("checked %lu kernel selections against the model\n", checks);
    return 0;
}
