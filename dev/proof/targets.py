CONFIGS = ('base', 'sse42', 'avx2', 'avx2_jcc', 'evex', 'evex_jcc', 'evex512')
TRUFFLE = ('avx2', 'avx2_jcc', 'evex', 'evex_jcc', 'evex512')


def entries(slot, sse42='sse2', avx2='avx2', evex='evex512', evex512='evex512'):
    """Public entries are specialized per bundle, including the padded twins."""
    tiers = dict(base='sse2', sse42=sse42, avx2=avx2, evex=evex, evex512=evex512)
    out = {}
    for config in CONFIGS:
        arch = config.removesuffix('_jcc')
        suffix = '_jcc' if config != arch else ''
        out[config] = f'{config}.{slot}_{tiers[arch]}{suffix}'
    return out


def kernels(name, evex='evex512', evex512='evex512'):
    """Shared kernels use jcc.* symbols for the padded copies."""
    tiers = ('sse2', 'sse2', 'avx2', 'avx2', evex, evex, evex512)
    return {c: ('jcc.' if c.endswith('_jcc') else '') + name + '_' + t for c, t in zip(CONFIGS, tiers)}


FUNCS = {
    'strlen': entries('strlen'),
    'memchr': entries('memchr'),
    'strnlen': entries('strnlen'),
    'memset': entries('memset', evex='evex'),
    'memcpy': entries('memcpy', avx2='sse2', evex='evex'),
    'memmove': entries('memmove', evex='evex'),
    'memcmp': entries('memcmp'),
    'strcmp': entries('strcmp'),
    'strcpy': entries('strcpy', evex='evex'),
    'strcat': entries('strcat'),
    'strspn': entries('strspn', sse42='sse42', avx2='sse42', evex='sse42', evex512='sse42'),
    'strcspn': entries('strcspn', sse42='sse42', evex='avx2', evex512='avx2'),
    'strlen_tail': kernels('strlen_tail'),
    'strnlen_large': kernels('strnlen_large'),
    'strcmp_tail': kernels('strcmp_tail'),
    'strcpy_long': kernels('strcpy_long'),
    # Representative loops. The runtime table also selects other kernels by size.
    'copy_no': kernels('copy_no_loop', evex='avx2', evex512='avx2'),
    'fill_large': kernels('fill_loop', evex='evex', evex512='evex'),
    'memcmp_large': kernels('cmp_loop'),
    'memchr_large': kernels('chr_loop'),
}
for spec in ('strspn', 'strcspn'):
    FUNCS[spec + '_long'] = dict(FUNCS[spec])
for spec in ('truffle_scan', 'truffle_scan32'):
    FUNCS[spec] = {c: f'{c}.{spec}' + ('_jcc' if c.endswith('_jcc') else '') for c in TRUFFLE}

SPLIT = {
    **{(s, c): 16 for s in ('strspn', 'strcspn') for c in ('sse42', *TRUFFLE)},
}

KERNEL_LO = {
    'copy_no_loop_sse2': 7,
    'copy_no_loop_avx2': 8,
}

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
    'strcat': ('strlen', 'strlen_tail', 'strcpy', 'strcpy_long'),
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
    ('strlen_avx2', 'avx2.strlen_avx2', 'strlen', ('--induct', '--classes', '1')),
    ('strlen_evex512', 'evex512.strlen_evex512', 'strlen', ('--induct', '--classes', '1')),
    ('strlen_tail_avx2', 'strlen_tail_avx2', 'strlen_tail', ('--induct', '--align', '0')),
    # The longest and shortest prefixes passed by the four-vector path.
    ('strcpy_evex512', 'evex512.strcpy_evex512', 'strcpy', ('--induct', '--classes', '64', '--align', '0,63')),
    ('memcpy_sse2', 'base.memcpy_sse2', 'memcpy', ('--induct', '--classes', '1')),
    ('memcpy_avx2', 'avx2.memcpy_sse2', 'memcpy', ('--induct', '--classes', '1')),
    ('memcpy_evex_jcc', 'evex_jcc.memcpy_evex_jcc', 'memcpy', ('--induct', '--classes', '1')),
    ('memcpy_evex512', 'evex512.memcpy_evex512', 'memcpy', ('--induct', '--classes', '1')),
    ('memmove_avx2', 'avx2.memmove_avx2', 'memmove', ('--induct', '--classes', '1')),
    ('memset_sse2', 'base.memset_sse2', 'memset', ('--induct', '--classes', '1')),
    ('memset_avx2', 'avx2.memset_avx2', 'memset', ('--induct', '--classes', '1')),
    ('memset_evex_jcc', 'evex_jcc.memset_evex_jcc', 'memset', ('--induct', '--classes', '1')),
    ('memset_evex512', 'evex512.memset_evex512', 'memset', ('--induct', '--classes', '1')),
    ('memcmp_avx2', 'avx2.memcmp_avx2', 'memcmp', ('--induct', '--classes', '1')),
    ('memchr_avx2', 'avx2.memchr_avx2', 'memchr', ('--induct', '--classes', '1')),
    ('copy_no_128_avx2', 'copy_no_128_avx2', 'copy_no', ('--class-lo', '6', '--class-hi', '6', '--align', '0')),
    ('copy_no_loop_avx2', 'copy_no_loop_avx2', 'copy_no', ('--induct', '--class-lo', '8', '--align', '0')),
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
