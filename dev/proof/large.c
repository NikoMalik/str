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
    assert(block > 4097 + 64);

    for (size_t n = 0; n <= 4097; n++) {
        size_t padding = n > 512 ? 64 : 0;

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
    assert(block > 2049);

    for (size_t n = 0; n <= 2049; n++) {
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
        s[i] = (u8)(i + n + (i >> 8));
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
        assert(d[i] == (u8)(i + n + (i >> 8)));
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

static void check_move_ranges(void) {
    const size_t cuts[] = {4096, 65536, 2 * block, 4 * block};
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

static void check_cmp_edges(u8 *a_end, u8 *b_end) {
    const size_t sizes[] = {129, 255, 256, 257, 511, 512, 513, 1024, 1025};

    for (size_t j = 0; j < sizeof sizes / sizeof *sizes; j++) {
        size_t n = sizes[j];
        assert(n + 63 < block);
        u8 *b = b_end - n;
        str_memset(b, 127, n);

        for (size_t gap = 0; gap < 64; gap++) {
            u8 *a = a_end - n - gap;
            str_memset(a, 127, n);
            assert(str_memcmp(a, b, n) == 0);
            a[n - 1] = 0;

            for (size_t i = 0; i < n; i++) {
                a[i] = 128;
                assert(str_memcmp(a, b, n) > 0);
                assert(str_memcmp(b, a, n) < 0);
                a[i] = 127;
            }
        }
    }
}

static void check_copy_edges(u8 *src_end, u8 *dst_end) {
    const size_t cuts[] = {4096, 8192, 1 << 20, 2 << 20, 4 << 20};

    for (size_t c = 0; c < sizeof cuts / sizeof *cuts; c++) {
        for (size_t n = cuts[c] - 1; n <= cuts[c] + 1; n++) {
            assert(n + 64 < 3 * block);
            check_copy(dst_end - n, src_end - n, n);
            check_copy(dst_end - n - 63, src_end - n, n);
            check_copy(dst_end - n, src_end - n - 1, n);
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

        if (n <= 65 || n > 512) {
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

int main(void) {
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
    return 0;
}
