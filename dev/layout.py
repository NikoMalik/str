SLOTS = ('memcpy', 'memmove', 'memset', 'memcmp', 'strlen', 'strcpy', 'strcat', 'strcmp', 'strspn', 'strcspn', 'memchr', 'strnlen',
         'strlen_tail', 'strcmp_tail', 'strcpy_long', 'strnlen_large', 'strspn_1', 'strspn_2', 'strcspn_1', 'strcspn_2')
FAMILIES = ('copy_no', 'copy_of', 'copy_ob', 'fill', 'cmp', 'chr')
REGIMES = 3
CUTS = 2


def _place(fields, at=0):
    out = []
    for name, size, count, function in fields:
        out.append((name, at, size * count, count, function))
        at += size * count
    return out, at


TABLE, TABLE_SIZE = _place([*((s, 8, 1, True) for s in SLOTS), *((f, 8, REGIMES, True) for f in FAMILIES),
                            *((f + '_cut', 8, CUTS, False) for f in FAMILIES), ('scan_tables', 8, 1, False)])
BUNDLE, BUNDLE_SIZE = _place([*((s, 8, 1, True) for s in SLOTS), ('scan_tables', 8, 1, False),
                              ('cmp_fixed', 8, 1, True), ('chr_fixed', 8, 1, True)], 16)
BUNDLE = [('name', 0, 8, 1, False), ('needs', 8, 4, 1, False), ('masked_copy_width', 12, 4, 1, False), *BUNDLE]
