CONFIGS = ('base', 'avx2', 'evex_jcc', 'evex512')

PREFIX = {
    'base': 'base',
    'avx2': 'sse42_avx2_erms',
    'evex_jcc': 'sse42_avx2_avx512_erms_jcc',
    'evex512': 'sse42_avx2_avx512_zmm_erms_amd',
}

FUNCS = {
    'strlen': {
        'base': 'base.strlen_sse2',
        'avx2': 'sse42_avx2_erms.strlen_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.strlen_evex512_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.strlen_evex512',
    },
    'memchr': {
        'base': 'base.memchr_sse2',
        'avx2': 'sse42_avx2_erms.memchr_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.memchr_evex512_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.memchr_evex512',
    },
    'strnlen': {
        'base': 'base.strnlen_sse2',
        'avx2': 'sse42_avx2_erms.strnlen_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.strnlen_evex512_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.strnlen_evex512',
    },
    'memset': {
        'base': 'base.memset_sse2',
        'avx2': 'sse42_avx2_erms.memset_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.memset_evex_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.memset_evex512',
    },
    'memcpy': {
        'base': 'base.memcpy_sse2',
        'avx2': 'sse42_avx2_erms.memcpy_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.memcpy_evex_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.memcpy_evex512',
    },
    'memmove': {
        'base': 'base.memmove_sse2',
        'avx2': 'sse42_avx2_erms.memmove_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.memmove_evex_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.memmove_evex512',
    },
    'memcmp': {
        'base': 'base.memcmp_sse2',
        'avx2': 'sse42_avx2_erms.memcmp_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.memcmp_evex512_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.memcmp_evex512',
    },
    'strcmp': {
        'base': 'base.strcmp_sse2',
        'avx2': 'sse42_avx2_erms.strcmp_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.strcmp_evex_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.strcmp_evex512',
    },
    'strcpy': {
        'base': 'base.strcpy_sse2',
        'avx2': 'sse42_avx2_erms.strcpy_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.strcpy_evex_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.strcpy_evex512',
    },
    'strcat': {
        'base': 'base.strcat_sse2',
        'avx2': 'sse42_avx2_erms.strcat_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.strcat_evex512_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.strcat_evex512',
    },
    'strspn': {
        'base': 'base.strspn_sse2',
        'avx2': 'sse42_avx2_erms.strspn_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.strspn_avx2_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.strspn_avx2',
    },
    'strcspn': {
        'base': 'base.strcspn_sse2',
        'avx2': 'sse42_avx2_erms.strcspn_avx2',
        'evex_jcc': 'sse42_avx2_avx512_erms_jcc.strcspn_avx2_jcc',
        'evex512': 'sse42_avx2_avx512_zmm_erms_amd.strcspn_avx2_flags',
    },
    'strlen_tail': {
        'base': 'strlen_tail_sse2',
        'avx2': 'strlen_tail_avx2',
        'evex_jcc': 'jcc.strlen_tail_evex512',
        'evex512': 'strlen_tail_evex512',
    },
    'strnlen_large': {
        'base': 'strnlen_large_sse2',
        'avx2': 'strnlen_large_avx2',
        'evex_jcc': 'jcc.strnlen_large_evex512',
        'evex512': 'strnlen_large_evex512',
    },
    'strcmp_tail': {
        'base': 'strcmp_tail_sse2',
        'avx2': 'strcmp_tail_avx2',
        'evex_jcc': 'jcc.strcmp_tail_evex512',
        'evex512': 'strcmp_tail_evex512',
    },
    'strcpy_long': {
        'base': 'strcpy_long_sse2',
        'avx2': 'strcpy_long_avx2',
        'evex_jcc': 'jcc.strcpy_long_evex512',
        'evex512': 'strcpy_long_evex512',
    },
    'copy_no': {
        'base': 'copy_no_loop_sse2',
        'avx2': 'copy_no_loop_avx2',
        'evex_jcc': 'jcc.copy_no_loop_evex',
        'evex512': 'copy_no_loop_evex512',
    },
    'fill_large': {
        'base': 'fill_loop_sse2',
        'avx2': 'fill_loop_avx2',
        'evex_jcc': 'jcc.fill_loop_evex',
        'evex512': 'fill_loop_evex512',
    },
    'memcmp_large': {
        'base': 'cmp_loop_sse2',
        'avx2': 'cmp_loop_avx2',
        'evex_jcc': 'jcc.cmp_loop_evex',
        'evex512': 'cmp_loop_evex512',
    },
    'memchr_large': {
        'base': 'chr_loop_sse2',
        'avx2': 'chr_loop_avx2',
        'evex_jcc': 'jcc.chr_loop_evex',
        'evex512': 'chr_loop_evex512',
    },
}
FUNCS['strspn_long'] = dict(FUNCS['strspn'])
FUNCS['strcspn_long'] = dict(FUNCS['strcspn'])

TRUFFLE = ('avx2', 'evex_jcc', 'evex512')
FUNCS['truffle_scan'] = {
    'avx2': 'sse42_avx2_erms.truffle_scan',
    'evex_jcc': 'sse42_avx2_avx512_erms_jcc.truffle_scan_jcc',
    'evex512': 'sse42_avx2_avx512_zmm_erms_amd.truffle_scan',
}
FUNCS['truffle_scan32'] = {
    'avx2': 'sse42_avx2_erms.truffle_scan32',
    'evex_jcc': 'sse42_avx2_avx512_erms_jcc.truffle_scan32_jcc',
    'evex512': 'sse42_avx2_avx512_zmm_erms_amd.truffle_scan32',
}

SPLIT = {
    **{(s, c): 16 for s in ('strspn', 'strcspn') for c in TRUFFLE},
}

SAME = {}

SETMAX = {
    (s, 'base'): 1
    for s in ('strspn', 'strcspn', 'strspn_long', 'strcspn_long')
}

DERIVED = {
    s: 'str_' + s
    for s in (
        'bcmp', 'bcopy', 'bzero', 'explicit_bzero', 'mempcpy',
        'strncat', 'strlcpy', 'strlcat', 'strpbrk', 'strsep',
        'strtok_r', 'strtok',
    )
}
DERIVED_DEPS = {
    'bcmp': ('memcmp',),
    'bcopy': ('memmove',),
    'bzero': ('memset',),
    'explicit_bzero': ('memset',),
    'mempcpy': ('memcpy',),
    'strncat': ('strlen', 'strnlen', 'memcpy'),
    'strlcpy': ('strlen', 'memcpy'),
    'strlcat': ('strnlen', 'strlen', 'memcpy'),
    'strpbrk': ('strcspn', 'strcspn_long'),
    'strsep': ('strcspn', 'strcspn_long'),
    'strtok_r': ('strspn', 'strspn_long', 'strcspn', 'strcspn_long'),
    'strtok': ('strspn', 'strspn_long', 'strcspn', 'strcspn_long'),
}
DERIVED_CASES = {'strtok_r': 2, 'strtok': 2}
SLOT_SPECS = {
    'strspn': ('strspn', 'strspn_long'),
    'strcspn': ('strcspn', 'strcspn_long'),
}

DEPS = {
    'strcat': ('strlen', 'strcpy', 'strcpy_long'),
    'strcmp': ('strcmp_tail',),
    'strcpy': ('strcpy_long',),
    'truffle_scan32': ('truffle_scan',),
    'strlen': ('strlen_tail',),
    'memchr': ('memchr_large',),
    'strnlen': ('strnlen_large',),
    'memset': ('fill_large',),
    'memcpy': ('copy_no',),
    'memmove': ('copy_no',),
    'memcmp': ('memcmp_large',),
}
TRUFFLE_DEPS = {
    'strspn': ('truffle_scan32',),
    'strcspn': ('truffle_scan32', 'strlen'),
}

SLOW = (
    'strspn', 'strcspn', 'strcpy_long', 'strcmp_tail', 'strcmp', 'strcpy',
    'memchr', 'strnlen', 'memcmp', 'strspn_long', 'strcspn_long', 'strcat',
    'memmove', 'memcpy', 'memset', 'strlen', 'truffle_scan', 'truffle_scan32',
    'memchr_large', 'strnlen_large', 'memcmp_large', 'copy_no',
    'strlen_tail', 'fill_large',
)

# Fast parallel machine-code inductive proof suite for local `./build -j8 prove`
# (finishes in ~1-2 minutes across 8 cores, covering every ISA tier, indirect
# str_table[64] size-class jump contracts, loop induction, and derived wrappers).
SMOKE = (
    ('strlen_sse2', 'base.strlen_sse2', 'strlen', ('--induct', '--classes', '1')),
    ('strlen_avx2', 'sse42_avx2_erms.strlen_avx2', 'strlen', ('--induct', '--classes', '1')),
    ('strlen_evex512', 'sse42_avx2_avx512_zmm_erms_amd.strlen_evex512', 'strlen', ('--induct', '--classes', '1')),
    ('strlen_tail_avx2', 'strlen_tail_avx2', 'strlen_tail', ('--induct', '--align', '0')),
    ('memcpy_sse2', 'base.memcpy_sse2', 'memcpy', ('--induct', '--classes', '1')),
    ('memcpy_avx2', 'sse42_avx2_erms.memcpy_avx2', 'memcpy', ('--induct', '--classes', '1')),
    ('memcpy_evex_jcc', 'sse42_avx2_avx512_erms_jcc.memcpy_evex_jcc', 'memcpy', ('--induct', '--classes', '1')),
    ('memcpy_evex512', 'sse42_avx2_avx512_zmm_erms_amd.memcpy_evex512', 'memcpy', ('--induct', '--classes', '1')),
    ('memmove_avx2', 'sse42_avx2_erms.memmove_avx2', 'memmove', ('--induct', '--classes', '1')),
    ('memset_sse2', 'base.memset_sse2', 'memset', ('--induct', '--classes', '1')),
    ('memset_avx2', 'sse42_avx2_erms.memset_avx2', 'memset', ('--induct', '--classes', '1')),
    ('memset_evex_jcc', 'sse42_avx2_avx512_erms_jcc.memset_evex_jcc', 'memset', ('--induct', '--classes', '1')),
    ('memset_evex512', 'sse42_avx2_avx512_zmm_erms_amd.memset_evex512', 'memset', ('--induct', '--classes', '1')),
    ('memcmp_avx2', 'sse42_avx2_erms.memcmp_avx2', 'memcmp', ('--induct', '--classes', '1')),
    ('memchr_avx2', 'sse42_avx2_erms.memchr_avx2', 'memchr', ('--induct', '--align', '0,19')),
    ('copy_no_128_avx2', 'copy_no_128_avx2', 'copy_no', ('--class-lo', '6', '--class-hi', '6', '--align', '0')),
    ('copy_no_loop_evex', 'copy_no_loop_evex', 'copy_no', ('--induct', '--class-lo', '8', '--align', '0')),
    ('copy_ob_loop_evex', 'copy_ob_loop_evex', 'copy_ob', ('--max', '384', '--class-lo', '8', '--align', '0')),
    ('fill_loop_evex', 'fill_loop_evex', 'fill_large', ('--induct', '--class-lo', '7', '--align', '0')),
    ('derived_bcmp', 'str_bcmp', 'bcmp', ('--induct', '--classes', '1')),
    ('derived_mempcpy', 'str_mempcpy', 'mempcpy', ('--induct', '--classes', '1')),
    ('derived_strlcpy', 'str_strlcpy', 'strlcpy', ('--induct', '--classes', '1')),
    ('derived_bzero', 'str_bzero', 'bzero', ('--induct', '--classes', '1')),
)


def deps(spec, config):
    if config in TRUFFLE and spec in TRUFFLE_DEPS:
        return TRUFFLE_DEPS[spec]
    return DEPS.get(spec, ())


def order():
    out, todo = [], list(FUNCS)
    while todo:
        spec = next(x for x in todo if all(d in out for c in configs(x) for d in deps(x, c)))
        out.append(spec)
        todo.remove(spec)
    return out


def configs(spec):
    return [c for c in CONFIGS if c in FUNCS[spec]]


def priority(spec, config):
    return 10 * (len(SLOW) - SLOW.index(spec)) + CONFIGS.index(config)


def name(spec, config, k=None):
    return '%s_%s' % (spec, config) if k is None else '%s_%s_%d' % (spec, config, k)
