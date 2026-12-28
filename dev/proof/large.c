#define _GNU_SOURCE
#undef NDEBUG
#include <assert.h>
#include <sys/mman.h>
#include <unistd.h>
#include "../lab/str_abi.h"

static const size_t size = (size_t)UINT32_MAX + 1;
static const size_t block = 2 * 1024 * 1024;

static u8 *buffer(void) {
    u8 *base = mmap(NULL, size + 2 * block, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    assert(base != MAP_FAILED);
    u8 *p = base + block;
    int fd = memfd_create("str", MFD_CLOEXEC);
    assert(fd >= 0);
    assert(size >= 5 * block);
    assert(ftruncate(fd, 5 * block) == 0);

    for (size_t i = 0; i < size; i += block) {
        off_t offset = i == 0 ? 0 : i >= size - 3 * block ? i - (size - 5 * block) : block;
        assert(mmap(p + i, block, PROT_READ | PROT_WRITE, MAP_FIXED | MAP_SHARED, fd, offset) == p + i);
    }

    assert(close(fd) == 0);
    return p;
}

static void check_chr_edges(u8 *end) {
    assert(block >= 4096);
    assert(str_memchr(end, 0, 0) == NULL);
    assert(str_memchr(end + 4095, 0, 0) == NULL);
    assert(str_memmem(end, 0, end, 0) == end);
    assert(str_memmem(end, 0, "x", 1) == NULL);
    str_memset(end - 1025, 0, 1025);
    end[-1] = 255;

    for (size_t n = 1; n <= 1025; n++) {
        u8 *s = end - n;
        assert(str_memchr(s, 1, n) == NULL);
        assert(str_memchr(s, -1, SIZE_MAX) == end - 1);
        assert(str_memmem(s, n, end - 1, 1) == end - 1);
        assert(str_memmem(s, n - 1, end - 1, 1) == NULL);

        if (n <= 64) {
            assert(str_memchr(s, 255, 64) == end - 1);
        }

        for (size_t i = 0; i < n; i++) {
            s[i] = 255;
            assert(str_memchr(s, 0x1ff, i) == NULL);
            assert(str_memchr(s, -1, n) == s + i);
            s[i] = 0;
        }

        end[-1] = 255;
    }

    str_memset(end - 1025, 'a', 1023);
    end[-2] = 'b';
    end[-1] = 0;
    assert(str_strstr((char *)end - 1025, "aaaaab") == (char *)end - 7);
    assert(str_strstr((char *)end - 1025, "aaaaac") == NULL);
}

static void check_edges(u8 *end) {
    /* Check every page offset for short fills, including both sides
       of the half-page window switch and the guarded page boundary. */
    const size_t limit = 4097 + 256;
    assert(block > limit + PAGE_SIZE);

    for (size_t n = 0; n <= limit; n++) {
        size_t padding = n <= 64 ? PAGE_SIZE - 1 : n > 512 ? 64 : 0;

        for (size_t gap = 0; gap <= padding; gap++) {
            u8 *d = end - n - gap;
            u8 value = (u8)(n + gap);
            d[-1] = (u8)~value;

            if (gap) {
                d[n] = (u8)~value;
            }

            assert(str_memset(d, 0x100 + value, n) == d);
            assert(d[-1] == (u8)~value);
            assert(!gap || d[n] == (u8)~value);

            for (size_t i = 0; i < n; i++) {
                assert(d[i] == value);
            }
        }
    }

    assert(block > 1088 + 65);

    for (size_t n = 512; n <= 1088; n++) {
        u8 *d = end - n;

        for (size_t delta = 1; delta <= 65; delta++) {
            u8 *s = d - delta;

            for (size_t i = 0; i < n + delta; i++) {
                s[i] = (u8)(i + (i >> 8));
            }

            assert(str_memmove(d, s, n) == d);
            assert(d[-1] == delta - 1);

            for (size_t i = 0; i < n; i++) {
                assert(d[i] == (u8)(i + (i >> 8)));
            }

            assert(str_memmove(s, d, n) == s);

            for (size_t i = 0; i < n; i++) {
                assert(s[i] == (u8)(i + (i >> 8)));
            }
        }
    }
}

static void check_zero_edges(u8 *end, void (*zero)(void *, size_t)) {
    assert(block > 4097);

    for (size_t n = 0; n <= 4097; n++) {
        u8 *d = end - n;
        d[-1] = 17;

        for (size_t i = 0; i < n; i++) {
            d[i] = 255;
        }

        zero(d, n);
        assert(d[-1] == 17);

        for (size_t i = 0; i < n; i++) {
            assert(d[i] == 0);
        }
    }
}

static void check_copy(u8 *d, u8 *s, size_t n) {
    for (size_t i = 0; i < n; i++) {
        s[i] = (u8)(i + n + (i >> 8) + (i >> 16));
        d[i] = (u8)~s[i];
    }

    d[-1] = 17;
    assert(str_memcpy(d, s, n) == d);
    assert(d[-1] == 17);

    for (size_t i = 0; i < n; i++) {
        assert(d[i] == s[i]);
        d[i] = (u8)~s[i];
    }

    assert(str_mempcpy(d, s, n) == d + n);
    assert(d[-1] == 17);

    for (size_t i = 0; i < n; i++) {
        assert(d[i] == s[i]);
        d[i] = (u8)~s[i];
    }

    assert(str_memmove(d, s, n) == d);
    assert(d[-1] == 17);

    for (size_t i = 0; i < n; i++) {
        assert(d[i] == (u8)(i + n + (i >> 8) + (i >> 16)));
    }
}

static void check_copy_gap(void) {
    const size_t room = 65536;
    const size_t gap[] = {0, 1, 63, 64, 65, 127, 128, 255, 256, 257};
    u8 *p = mmap(NULL, size + room + PAGE_SIZE, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    assert(p != MAP_FAILED);
    assert(mprotect(p, room, PROT_READ | PROT_WRITE) == 0);
    assert(mprotect(p + size, room, PROT_READ | PROT_WRITE) == 0);

    for (size_t n = 16384; n <= 16447; n++) {
        for (size_t i = 0; i < sizeof gap / sizeof *gap; i++) {
            assert(n + gap[i] < room);
            u8 *d = p + size + room - n;
            u8 *s = p + room - n - gap[i];
            check_copy(d, s, n);
        }
    }

    assert(munmap(p, size + room + PAGE_SIZE) == 0);
}

static void check_fill_ranges(void) {
    const size_t cuts[] = {8192, 16384, 2 * block, 4 * block, 8 * block};
    const size_t room = 8 * block + PAGE_SIZE;
    u8 *p = mmap(NULL, room + PAGE_SIZE, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    assert(p != MAP_FAILED);
    assert(mprotect(p, room, PROT_READ | PROT_WRITE) == 0);

    for (size_t c = 0; c < sizeof cuts / sizeof *cuts; c++) {
        for (size_t n = cuts[c] - 1; n <= cuts[c] + 1; n++) {
            u8 *d = p + room - n;
            u8 value = (u8)(n + 42);
            d[-1] = 17;
            assert(str_memset(d, 0x100 + value, n) == d);
            assert(d[-1] == 17);

            for (size_t i = 0; i < n; i++) {
                assert(d[i] == value);
            }
        }
    }

    assert(munmap(p, room + PAGE_SIZE) == 0);
}

static void check_move_ranges(void) {
    const size_t cuts[] = {4096, 8192, 16384, 65536, 1 << 20, 2 * block, 4 * block};
    const size_t gaps[] = {1, 63, 64, 65, 127, 255, 256, 257, 4095};
    const size_t room = 4 * block + 2 * PAGE_SIZE;
    u8 *p = mmap(NULL, room + PAGE_SIZE, PROT_NONE, MAP_PRIVATE | MAP_ANONYMOUS, -1, 0);
    assert(p != MAP_FAILED);
    assert(mprotect(p, room, PROT_READ | PROT_WRITE) == 0);

    for (size_t c = 0; c < sizeof cuts / sizeof *cuts; c++) {
        for (size_t n = cuts[c] - 1; n <= cuts[c] + 1; n++) {
            for (size_t g = 0; g < sizeof gaps / sizeof *gaps; g++) {
                size_t gap = gaps[g];
                assert(n + gap < room);
                u8 *d = p + room - n - gap;

                for (size_t i = 0; i < n + gap; i++) {
                    d[i] = (u8)(i + (i >> 8));
                }

                d[-1] = 17;
                assert(str_memmove(d, d + gap, n) == d);
                assert(d[-1] == 17);

                for (size_t i = 0; i < n + gap; i++) {
                    size_t j = i < n ? i + gap : i;
                    assert(d[i] == (u8)(j + (j >> 8)));
                }

                assert(str_memmove(d + gap, d, n) == d + gap);
                assert(d[-1] == 17);

                for (size_t i = 0; i < n + gap; i++) {
                    size_t j = i < gap ? i + gap : i;
                    assert(d[i] == (u8)(j + (j >> 8)));
                }
            }
        }
    }

    assert(munmap(p, room + PAGE_SIZE) == 0);
}

static void check_cmp_size(u8 *a_end, u8 *b_end, size_t n) {
    assert(n > 0 && n + 63 < block);
    u8 *b = b_end - n;
    str_memset(b, 127, n);

    for (size_t gap = 0; gap < 64; gap++) {
        u8 *a = a_end - n - gap;
        str_memset(a, 127, n);
        assert(str_memcmp(a, b, n) == 0);
        assert(str_memcmp(b, a, n) == 0);
        a[n - 1] = 0;

        for (size_t i = 0; i < n; i++) {
            a[i] = 128;
            assert(str_memcmp(a, b, n) > 0);
            assert(str_memcmp(b, a, n) < 0);
            a[i] = 127;
        }
    }
}

static void check_cmp_edges(u8 *a_end, u8 *b_end) {
    const size_t sizes[] = {255, 256, 257, 511, 512, 513, 1024, 1025};
    assert(str_memcmp(a_end, b_end, 0) == 0);

    for (size_t n = 1; n <= 129; n++) {
        check_cmp_size(a_end, b_end, n);
    }

    for (size_t j = 0; j < sizeof sizes / sizeof *sizes; j++) {
        check_cmp_size(a_end, b_end, sizes[j]);
    }
}

static void check_copy_edges(u8 *src_end, u8 *dst_end) {
    const size_t cuts[] = {4096, 8192, 9216, 16384, 65536, 98304, 262144, 524288, 1 << 20, 2 << 20, 4 << 20};

    for (size_t c = 0; c < sizeof cuts / sizeof *cuts; c++) {
        for (size_t n = cuts[c] - 1; n <= cuts[c] + 1; n++) {
            assert(n + 64 < 3 * block);
            check_copy(dst_end - n, src_end - n, n);
            check_copy(dst_end - n - 63, src_end - n, n);
            check_copy(dst_end - n, src_end - n - 1, n);
        }
    }

    /* Check the AVX2 and EVEX512 block boundaries and page offsets.
     * Keep the last destination byte beside the guard. */
    const size_t gaps[] = {0, 1, 31, 32, 63, 64, 65, 255, 256, 511, 512, 513, 4095};
    const size_t lengths[] = {8192, 8193, 8223, 8224, 8225, 8255, 8256, 8257,
                              8447, 8448, 8449, 8703, 8704, 8705, 65535, 65536,
                              524289, 1 << 20, 2 << 20};

    for (size_t i = 0; i < sizeof lengths / sizeof *lengths; i++) {
        size_t n = lengths[i];

        for (size_t j = 0; j < sizeof gaps / sizeof *gaps; j++) {
            check_copy(dst_end - n, src_end - n - gaps[j], n);
        }
    }

    /* Keep matching page offsets while varying the end of the last
     * cache line. Check the bytes between the copy and the guard. */
    const size_t tails[] = {8192, 65535, 98304, 98305, 524288};

    for (size_t i = 0; i < sizeof tails / sizeof *tails; i++) {
        size_t n = tails[i];

        for (size_t pad = 1; pad < 64; pad++) {
            u8 *s = src_end - pad;
            u8 *d = dst_end - pad;

            for (size_t j = 0; j < pad; j++) {
                s[j] = 42;
                d[j] = 17;
            }

            check_copy(d - n, s - n, n);

            for (size_t j = 0; j < pad; j++) {
                assert(d[j] == 17);
            }
        }
    }

    assert(block > 1025 + 2 * 64);

    for (size_t n = 0; n <= 1025; n++) {
        u8 *s = src_end - n;
        u8 *d = dst_end - n;

        check_copy(d, s, n);

        if (n <= 64) {
            check_copy(d, src_end - size, n);
        }

        if (n <= 65 || (127 <= n && n <= 129) || (255 <= n && n <= 257) || n >= 511) {
            for (size_t gap = 1; gap < 64; gap++) {
                check_copy(d - gap, s - (64 - gap), n);
                check_copy(d - 2 * gap, s, n);
                assert(str_memmove(d - gap, d - 2 * gap, n) == d - gap);

                for (size_t i = 0; i < n; i++) {
                    assert((d - gap)[i] == s[i]);
                }

                assert(str_memmove(d - 2 * gap, d - gap, n) == d - 2 * gap);

                for (size_t i = 0; i < n; i++) {
                    assert((d - 2 * gap)[i] == s[i]);
                }
            }
        }

        for (size_t delta = 0; delta <= 65; delta++) {
            u8 *p = d - delta;

            for (size_t i = 0; i < n + delta; i++) {
                p[i] = (u8)i;
            }

            str_bcopy(p, d, n);

            for (size_t i = 0; i < n + delta; i++) {
                assert(p[i] == (u8)(i < delta ? i : i - delta));
                p[i] = (u8)i;
            }

            str_bcopy(d, p, n);

            for (size_t i = 0; i < n + delta; i++) {
                assert(p[i] == (u8)(i < n ? i + delta : i));
            }
        }
    }
}

static void check_strcspn_edges(u8 *src_end, u8 *reject_end) {
    /* Vary both alignments with each terminator next to a guard page. */
    for (size_t len = 0; len <= 33; len++) {
        char *reject = (char *)reject_end - len - 1;

        for (size_t i = 0; i < len; i++) {
            reject[i] = (char)(i + 1);
        }

        reject[len] = 0;

        for (size_t n = 0; n <= 129; n++) {
            char *s = (char *)src_end - n - 1;
            str_memset(s, 'x', n);
            s[n] = 0;
            assert(str_strcspn(s, reject) == n);
            assert(str_strpbrk(s, reject) == NULL);
            char *cursor = s;
            assert(str_strsep(&cursor, reject) == s);
            assert(cursor == NULL);
            assert(str_strsep(&cursor, reject) == NULL);

            if (len) {
                for (size_t i = 0; i < n; i++) {
                    s[i] = reject[len - 1];
                    assert(str_strcspn(s, reject) == i);
                    assert(str_strpbrk(s, reject) == s + i);
                    cursor = s;
                    assert(str_strsep(&cursor, reject) == s);
                    assert(cursor == s + i + 1);
                    assert(s[i] == 0 && s[n] == 0);
                    s[i] = 'x';
                }
            }
        }
    }

    /* A third byte after the delimiter and its NUL is not in the set.
       Exercise the wide scan in both its first and subsequent blocks. */
    char *s = (char *)src_end - 258;
    char *reject = (char *)reject_end - 16;
    reject[0] = ',';
    reject[1] = 0;
    reject[2] = 'x';
    str_memset(s, 'x', 257);
    s[257] = 0;

    for (size_t i = 16; i <= 256; i += 16) {
        s[i] = ',';
        assert(str_strcspn(s, reject) == i);
        s[i] = 'x';
    }
}

static void check_token_edges(u8 *src_end, u8 *set_end) {
    char *set = (char *)set_end - 3;
    set[0] = ',';
    set[1] = ':';
    set[2] = 0;

    for (size_t n = 0; n <= 129; n++) {
        char *s = (char *)src_end - n - 5;
        char *last = NULL;

        for (int reentrant = 0; reentrant <= 1; reentrant++) {
            str_memset(s, ',', n);
            s[n] = 'a';
            s[n + 1] = ':';
            s[n + 2] = ',';
            s[n + 3] = 'b';
            s[n + 4] = 0;
            assert((reentrant ? str_strtok_r(s, set, &last) : str_strtok(s, set)) == s + n);
            assert(s[n] == 'a' && s[n + 1] == 0);
            assert((reentrant ? str_strtok_r(NULL, set, &last) : str_strtok(NULL, set)) == s + n + 3);
            assert(s[n + 3] == 'b' && s[n + 4] == 0);
            assert((reentrant ? str_strtok_r(NULL, set, &last) : str_strtok(NULL, set)) == NULL);
        }
    }

    /* A resume call can supply a new set of delimiters. */
    char *s = (char *)src_end - 260;

    for (int reentrant = 0; reentrant <= 1; reentrant++) {
        char *last = NULL;
        str_memset(s, 'a', 259);
        s[128] = ',';
        s[257] = ':';
        s[259] = 0;
        assert((reentrant ? str_strtok_r(s, ",", &last) : str_strtok(s, ",")) == s);
        assert(s[128] == 0 && s[257] == ':');
        assert((reentrant ? str_strtok_r(NULL, ":", &last) : str_strtok(NULL, ":")) == s + 129);
        assert(s[257] == 0 && s[258] == 'a');
        assert((reentrant ? str_strtok_r(NULL, "", &last) : str_strtok(NULL, "")) == s + 258);
        assert((reentrant ? str_strtok_r(NULL, "", &last) : str_strtok(NULL, "")) == NULL);
    }
}

static void check_strncat_edge(u8 *dst_end, const char *s, size_t limit, size_t copied) {
    char *d = (char *)dst_end - copied - 2;
    d[-1] = 'x';
    d[0] = 'z';
    d[1] = 0;
    str_memset(d + 2, 'y', copied);
    assert(str_strncat(d, s, limit) == d);
    assert(d[-1] == 'x' && d[0] == 'z');
    assert(str_memcmp(d + 1, s, copied) == 0 && !d[copied + 1]);
}

static void check_bounded_edges(u8 *src_end, u8 *dst_end) {
    /* A zero limit must work even when the pointer is in the guard page. */
    assert(str_strnlen((char *)src_end, 0) == 0);

    for (size_t n = 0; n <= 321; n++) {
        char *s = (char *)src_end - n - 1;
        s[-1] = 0;
        str_memset(s, 'q', n);
        s[n] = 0;
        assert(str_strnlen(s, SIZE_MAX) == n);
        assert(str_strnlen(s, n) == n);
        assert(str_strnlen(s, n / 2) == n / 2);
        check_strncat_edge(dst_end, s, n / 2, n / 2);
        check_strncat_edge(dst_end, s, n, n);
        check_strncat_edge(dst_end, s, SIZE_MAX, n);

        /* Put the end of the writable space at the page boundary.
           With one byte already in d, size 1 leaves no room for a NUL. */

        for (size_t cap = 0; cap <= n + 3; cap++) {
            char *d = (char *)dst_end - cap;
            d[-1] = 'x';
            str_memset(d, 'y', cap);
            assert(str_strlcpy(d, s, cap) == n);
            assert(d[-1] == 'x');

            if (cap) {
                size_t used = n < cap ? n : cap - 1;
                assert(str_memcmp(d, s, used) == 0 && !d[used]);
                assert(used + 1 == cap || d[used + 1] == 'y');
                d[0] = 'z';
            }

            if (cap > 1) {
                d[1] = 0;
            }

            assert(str_strlcat(d, s, cap) == n + (cap != 0));
            assert(d[-1] == 'x' && (!cap || d[0] == 'z'));

            if (cap > 1) {
                size_t used = n < cap - 1 ? n : cap - 2;
                assert(str_memcmp(d + 1, s, used) == 0 && !d[used + 1]);
                assert(used + 2 == cap || d[used + 2] == 'y');
            }
        }

        s[n] = 'q';
        assert(str_strnlen(s, n + 1) == n + 1);
        /* Exactly n readable bytes and no terminator, including n == 0. */
        check_strncat_edge(dst_end, s + 1, n, n);
    }
}

static void check_string_edges(u8 *src_end, u8 *dst_end) {
    check_bounded_edges(src_end, dst_end);

    /* Put the NUL at the guard while varying the start across the
       paired EVEX probes, the individual lines and the tail entry. */

    for (size_t n = 129; n < 576; n++) {
        char *s = (char *)src_end - n - 1;
        s[-1] = 0;
        str_memset(s, 'q', n);
        s[n] = 0;
        assert(str_strlen(s) == n);
    }

    for (size_t n = 0; n <= 128; n++) {
        for (size_t gap = 0; gap <= 64; gap++) {
            char *s = (char *)src_end - n - 1 - gap;

            for (size_t i = 0; i < n; i++) {
                s[i] = (char)(1 + i);
            }

            s[n] = 0;
            assert(str_strlen(s) == n);

            for (size_t pad = 0; pad <= 64; pad += 64) {
                char *d = (char *)dst_end - n - 1 - pad;
                d[-2] = 'x';

                if (pad) {
                    d[n + 1] = 'y';
                }

                for (int append = 0; append <= 1; append++) {
                    d[-1] = 'a';

                    for (size_t i = 0; i <= n; i++) {
                        d[i] = 'z';
                    }

                    if (append) {
                        d[0] = 0;
                        assert(str_strcat(d - 1, s) == d - 1);
                    } else {
                        assert(str_strcpy(d, s) == d);
                    }

                    assert(d[-2] == 'x' && d[-1] == 'a' && d[n] == 0);
                    assert(!pad || d[n + 1] == 'y');

                    for (size_t i = 0; i < n; i++) {
                        assert(d[i] == (char)(1 + i));
                    }

                    assert(str_strcmp(s, d) == 0);

                    if (n) {
                        d[n - 1] = 0;
                        assert(str_strcmp(s, d) > 0);
                        assert(str_strcmp(d, s) < 0);
                    }
                }
            }
        }
    }
}

static size_t test_strlen(const char *s) {
    return (unsigned char)s[0];
}

static size_t test_strnlen(const char *s, size_t n) {
    return (unsigned char)s[0] + n;
}

static int test_strcmp(const char *a, const char *b) {
    return a[0] + b[0];
}

static void *test_memchr(const void *p, int c, size_t n) {
    assert(c == 'x' && n == 3);
    return (u8 *)p + 1;
}

/* The EVEX fall-through entries must follow a replaced public slot. */
static void check_slot_overrides(void) {
    struct str_table saved = str_table;
    const char *s = "abc";
    str_table.strlen = test_strlen;
    str_table.strnlen = test_strnlen;
    str_table.strcmp = test_strcmp;
    str_table.memchr = test_memchr;
    assert(str_strlen(s) == 'a');
    assert(str_strnlen(s, 2) == 'a' + 2);
    assert(str_strcmp(s, s + 1) == 'a' + 'b');
    assert(str_memchr(s, 'x', 3) == s + 1);
    str_table = saved;
}

/* Check both directions of every short overlap, including a move onto
 * itself. The initial byte values give the expected result directly. */
static void check_short_moves(void) {
    enum { limit = 65, src = limit + 1 };
    u8 buf[3 * limit + 2];

    for (size_t n = 0; n <= limit; n++) {
        for (size_t dst = 1; dst <= src + limit; dst++) {
            for (size_t i = 0; i < sizeof buf; i++) {
                buf[i] = (u8)i;
            }

            assert(str_memmove(buf + dst, buf + src, n) == buf + dst);

            for (size_t i = 0; i < sizeof buf; i++) {
                size_t j = i >= dst && i < dst + n ? src + i - dst : i;
                assert(buf[i] == (u8)j);
            }
        }
    }
}

/* Exercise the initial SSE2 slots even on machines that select EVEX512. */
static void check_entries(void) {
    check_slot_overrides();
    check_short_moves();
    u8 src[65], buf[68];

    for (size_t n = 0; n <= sizeof src; n++) {
        buf[n + 2] = 19;
        check_copy(buf + 1, src, n);
        assert(str_memmove(buf + 2, buf + 1, n) == buf + 2);
        assert(str_memcmp(buf + 2, src, n) == 0);
        str_bcopy(buf + 2, buf + 1, n);
        assert(str_memcmp(buf + 1, src, n) == 0);
        assert(buf[0] == 17 && buf[n + 2] == 19);
    }

    /* Vary alignment and the MOVSQ remainder independently while
     * keeping both buffers at the same offset within their pages. */
    _Alignas(4096) static u8 source[262144 + PAGE_SIZE + 32], target[262144 + 32];

    for (size_t pad = 1; pad <= 8; pad++) {
        for (size_t n = 65535; n <= 65543; n++) {
            target[pad + n] = 19;
            check_copy(target + pad, source + pad, n);
            assert(target[pad + n] == 19);

            u8 *p = source + pad;
            assert(str_memmove(p + PAGE_SIZE, p, n) == p + PAGE_SIZE);
            assert(str_memcmp(p + PAGE_SIZE, target + pad, n) == 0);
            assert(str_memmove(p, p + PAGE_SIZE, n) == p);
            assert(str_memcmp(p, target + pad, n) == 0);
        }

        for (size_t n = 262136; n <= 262144; n++) {
            target[pad + n] = 19;
            check_copy(target + pad, source + pad, n);
            assert(target[pad + n] == 19);
        }
    }

    const char *s = "abc";
    assert(str_strlen(s) == 3);
    assert(str_strcmp(s, "abd") < 0);
    char dst[132];
    char copy[2 * 128 + 1];

    for (size_t n = 0; n <= 128; n++) {
        dst[n] = 0;
        assert(str_strlen(dst) == n);
        /* These wrappers keep their arguments live across internal strlen calls. */
        assert(str_strlcpy(copy, dst, sizeof(copy)) == n);
        assert(str_strlcat(copy, dst, sizeof(copy)) == 2 * n);
        assert(str_memcmp(copy, dst, n) == 0);
        assert(str_memcmp(copy + n, dst, n + 1) == 0);
        copy[n] = 0;
        size_t limit = n / 2;
        assert(str_strncat(copy, dst, limit) == copy);
        assert(str_memcmp(copy, dst, n) == 0);
        assert(str_memcmp(copy + n, dst, limit) == 0);
        assert(copy[n + limit] == 0);
        assert(str_strcat(dst, s) == dst);
        assert(str_strcmp(dst + n, s) == 0);
        dst[n] = 'x';
    }
}

__attribute__((section(".preinit_array"), used))
static void (*const check_before_dispatch)(void) = check_entries;

int main(void) {
    check_entries();
    u8 *s = buffer();
    u8 *d = buffer();
    assert(size > block && block >= 2);
    s[size - 1] = 255;
    assert(str_memchr(s, 255, size - 1) == NULL);
    assert(str_memchr(s, 255, size) == s + size - 1);
    assert(str_memmem(s, size, "\xff", 1) == s + size - 1);
    assert(str_memcmp(d, s, size - 1) == 0);
    assert(str_memcmp(d, s, size) < 0);
    assert(str_memmem(s, size, "\0\xff", 2) == s + size - 2);
    assert(str_memset(d, 1, size) == d);
    assert(str_strnlen((char *)d, size) == size);
    s[0] = 17;
    assert(str_memcpy(d, s, size) == d);
    assert(d[0] == 17 && d[block] == 0 && d[size - 1] == 255);
    d[size - 1] = 0;
    assert(str_memmove(d, s, size) == d);
    assert(d[size - 1] == 255);
    d[0] = 0;
    assert(str_mempcpy(d, s, size) == d + size);
    assert(str_memcmp(d, s, size) == 0);
    d[0] = d[size - 1] = 0;
    str_bcopy(s, d, size);
    assert(d[0] == 17 && d[size - 1] == 255);
    d[0] = 42;
    assert(str_memmove(d + 1, d, size - 1) == d + 1);
    assert(d[1] == 42 && d[size - 1] == 0);
    assert(str_memmove(d, d + 1, size - 1) == d);
    assert(d[0] == 42 && d[1] == 0);
    d[size - 1] = 255;
    str_explicit_bzero(d, size);
    assert(d[0] == 0 && d[size - 1] == 0);
    check_chr_edges(s + size);
    check_edges(d + size);
    check_zero_edges(d + size, str_bzero);
    check_zero_edges(d + size, str_explicit_bzero);
    check_cmp_edges(s + size, d + size);
    check_copy_edges(s + size, d + size);
    check_copy_gap();
    check_move_ranges();
    check_fill_ranges();
    check_string_edges(s + size, d + size);
    check_strcspn_edges(s + size, d + size);
    check_token_edges(s + size, d + size);
    return 0;
}
