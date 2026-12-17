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
    assert(ftruncate(fd, 3 * block) == 0);

    for (size_t i = 0; i < size; i += block) {
        off_t offset = i == 0 ? 0 : i == size - block ? 2 * block : block;
        assert(mmap(p + i, block, PROT_READ | PROT_WRITE, MAP_FIXED | MAP_SHARED, fd, offset) == p + i);
    }

    assert(close(fd) == 0);
    return p;
}

static void check_edges(u8 *end) {
    for (size_t n = 0; n <= 129; n++) {
        u8 *d = end - n;
        d[-1] = 17;
        assert(str_memset(d, 0x100 + (int)n, n) == d);
        assert(d[-1] == 17);

        for (size_t i = 0; i < n; i++) {
            assert(d[i] == n);
        }
    }

    for (size_t n = 1025; n <= 1088; n++) {
        u8 *d = end - n;

        for (size_t delta = 1; delta <= 65; delta++) {
            u8 *s = d - delta;

            for (size_t i = 0; i < n + delta; i++) {
                s[i] = (u8)i;
            }

            assert(str_memmove(d, s, n) == d);
            assert(d[-1] == delta - 1);

            for (size_t i = 0; i < n; i++) {
                assert(d[i] == (u8)i);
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
    d[0] = 42;
    assert(str_memmove(d + 1, d, size - 1) == d + 1);
    assert(d[1] == 42 && d[size - 1] == 0);
    assert(str_memmove(d, d + 1, size - 1) == d);
    assert(d[0] == 42 && d[1] == 0);
    check_edges(d + size);
    return 0;
}
