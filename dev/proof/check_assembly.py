import subprocess
import sys
import tempfile
from itertools import groupby
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
import elf
import x86

PICKERS = ('pick_copy_no', 'pick_copy_of', 'pick_copy_ob', 'pick_fill', 'pick_chr')
EXTRA = {'pick_walk', 'copy_no_loop_evex512', 'init_copy_no', 'init_copy_of'}
DIVERGED = ('mempcpy_large', 'str_memcpy', 'str_memmove', 'str_mempcpy', 'str_bcopy', 'str_dispatch') + tuple(
    f'{isa}.{fn}_{kernel}' for fn in ('memcpy', 'memmove') for isa, kernel in (
        ('base', 'sse2'), ('sse42', 'sse2'), ('avx2', 'avx2'), ('avx2_jcc', 'avx2_jcc'),
        ('evex', 'evex'), ('evex_jcc', 'evex_jcc'), ('evex512', 'evex512')))


def image(path):
    obj = elf.read(path, executable=True)
    sections = {s.name: s for s in obj.sections if s.flags & 2}
    symbols = {s.name: s for s in obj.symbols if s.type in ('STT_FUNC', 'STT_OBJECT')}
    return sections, symbols


def tail_first_stores(ops):
    for stores, run in groupby(ops, lambda op: op['mnemonic'] == 'vmovdqu64'):
        if not stores:
            yield from run
            continue
        block = list(run)
        assert len(block) in (2, 4, 8)
        offset = block[0]['offset']
        mid = len(block) // 2
        for op in block[mid:] + block[:mid]:
            yield {**op, 'offset': offset}
            offset += op['len']


def fill_prefix(reference):
    code = bytearray.fromhex(''.join(raw for _, raw, _ in reference))
    ops = x86.decode(code)
    test, = (op for op in ops if op['mnemonic'] == 'test')
    zero, = (op['ops'][0]['branch'] for op in ops if op['mnemonic'] == 'je')
    fill32 = bytes.fromhex('85d2 740c 62e27d287ac6 62e1fe287f07')
    assert test['gas'] == 'testq %rdx,%rdx' and test['len'] == 3
    code[test['offset']:test['offset'] + 3] = bytes.fromhex('f6c25f')
    for op in ops:
        if op['mnemonic'] == 'ja' and op['offset'] < zero < op['ops'][0]['branch']:
            assert op['len'] == 2
            code[op['offset'] + 1] += len(fill32)
    code[zero:zero] = fill32
    return [(op['offset'], op['bytes'], None) for op in x86.decode(code)]


def instructions(text, fn, symbols, *, tail_first=False):
    start = fn.value - text.addr
    assert 0 <= start < start + fn.size <= len(text.data)
    targets = {s.value: name for name, s in sorted(symbols.items())}
    objects = [s for s in symbols.values() if s.type == 'STT_OBJECT']
    ops = x86.decode(text.data[start:start + fn.size], fn.value)
    if tail_first:
        ops = tail_first_stores(ops)
    for op in ops:
        if op['mnemonic'] == 'nop':
            continue
        pos = op['offset'] - fn.value
        raw = op['bytes']
        target = None
        for arg in op['ops']:
            if arg['kind'] == 'NearBranch' and arg['branch'] in targets:
                target = targets[arg['branch']]
            elif arg.get('mem', {}).get('rip_rel'):
                addr = op['offset'] + op['len'] + arg['mem']['disp']
                target = next(((s.name, addr - s.value) for s in objects if s.value <= addr < s.value + s.size),
                              targets.get(addr, addr))
            else:
                continue
            field = arg['field_pos'] * 2
            raw = raw[:field] + raw[field + arg.get('size', 32) // 4:]
            break
        yield pos, op['gas'] if op['mnemonic'] == 'vmovq' else raw, target


def words(sec, symbols, start):
    names = {}
    for name, s in symbols.items():
        if s.type == 'STT_FUNC' and name not in EXTRA:
            names.setdefault(s.value, set()).add(name)
    data = sec.data[symbols[start].value - sec.addr:] if start else sec.data
    cut = len(data) - len(data) % 8
    return [frozenset(names.get(int.from_bytes(data[i:i + 8], 'little'), ())) or data[i:i + 8]
            for i in range(0, cut, 8)] + [data[cut:]]


def check(actual, reference):
    sections, symbols = image(actual)
    expected, exports = image(reference)
    aliases = {name for name in symbols if 'str_' + name in symbols and name not in exports}
    for name in aliases:
        alias, own = symbols[name], symbols['str_' + name]
        if (alias.value, alias.size, alias.type, alias.bind) != (own.value, own.size, own.type, own.bind):
            raise ValueError(f'{name} is not an alias of str_{name}')
    symbols = {name: s for name, s in symbols.items() if name not in aliases}
    if sections.keys() != expected.keys() or symbols.keys() != exports.keys() | EXTRA:
        raise ValueError('unexpected sections or symbols')
    for name, ref in expected.items():
        start = {'.data.rel.ro': 'str_bundles', '.data': 'str_table'}.get(name)
        ref_start = start if name == '.data' else None
        same = name in ('.text', '.relro_padding') or words(sections[name], symbols, start) == words(ref, exports, ref_start)
        if sections[name].flags != ref.flags or not same:
            raise ValueError(f'{name} differs from the reference')
    checked = set()
    for name, ref in exports.items():
        sym = symbols[name]
        if (sym.type, sym.bind, sym.shndx) != (ref.type, ref.bind, ref.shndx):
            raise ValueError(f'{name} changed type, binding or section')
        if name in PICKERS or name in DIVERGED:
            continue
        if name == 'evex512.memset_evex512':
            before = list(instructions(expected['.text'], ref, exports, tail_first=True))
            after = list(instructions(sections['.text'], sym, symbols))
            split = next(i for i, (_, _, target) in enumerate(before) if target is not None)
            prefix = fill_prefix(before[:split])
            dispatch = [(pos + sym.size - ref.size, raw, target) for pos, raw, target in before[split:]]
            if after[:len(prefix)] != prefix or after[-len(dispatch):] != dispatch:
                raise ValueError(f'{name} changed outside the unrolled fills')
            checked.add((sym.value, ref.value))
            continue
        if name in ('str_bzero', 'str_explicit_bzero'):
            before = list(instructions(expected['.text'], ref, exports))
            jump, = instructions(expected['.text'], exports['str_memset'], exports)
            if not before or before[-1] != (5, 'e9', 'str_memset') or sym.size != 5 + exports['str_memset'].size:
                raise ValueError(f'{name} changed its tail jump')
            if list(instructions(sections['.text'], sym, symbols)) != before[:-1] + [(5, *jump[1:])]:
                raise ValueError(f'{name} differs from the reference with the memset jump inlined')
            checked.add((sym.value, ref.value))
            continue
        if sym.size != ref.size:
            raise ValueError(f'{name} changed size')
        if sym.type == 'STT_OBJECT':
            section = next(key for key, sec in sections.items() if sec.index == sym.shndx)
            sec, old = sections[section], expected[section]
            if sec.addr + sec.size - sym.value != old.addr + old.size - ref.value:
                raise ValueError(f'{name} moved within {section}')
            continue
        if (sym.value, ref.value) in checked:
            continue
        if list(instructions(sections['.text'], sym, symbols)) != list(instructions(expected['.text'], ref, exports)):
            raise ValueError(f'{name} differs from the reference')
        checked.add((sym.value, ref.value))
    print(f'checked {len(checked)} function bodies, symbols and data against the linked reference')


def check_pickers(obj, reference, tmp):
    flags = ['--globalize-symbol=' + name for name in PICKERS]
    slots = ('chosen_cfg', 'init_copy_no', 'copy_no_slot_3', 'copy_no_cut_2', 'init_copy_of', 'copy_of_slot_3', 'copy_of_cut_2')
    subprocess.run(['objcopy', *flags, *('--globalize-symbol=' + name for name in slots), obj, tmp / 'actual.o'], check=True)
    subprocess.run(['objcopy', *flags, reference, tmp / 'original.a'], check=True)
    subprocess.run(['objcopy', '--prefix-symbols=ref_', tmp / 'original.a', tmp / 'ref.a'], check=True)
    probe = tmp / 'pick'
    subprocess.run(['cc', '-O2', Path(__file__).with_name('pick.c'), tmp / 'actual.o', tmp / 'ref.a', '-o', probe], check=True)
    nm = subprocess.run(['nm', '--defined-only', probe], check=True, capture_output=True, text=True).stdout
    funcs = {name: int(addr, 16) for addr, kind, name in (line.split() for line in nm.splitlines()) if kind in 'tT'}
    base, ref_base = funcs['str_memcpy'], funcs['ref_str_memcpy']
    pairs = {funcs[name] - base: funcs['ref_' + name] - ref_base for name in funcs if 'ref_' + name in funcs}
    for name in EXTRA:
        if name in funcs:
            pairs.setdefault(funcs[name] - base, -1)
    (tmp / 'map.txt').write_text(''.join(f'{a} {r}\n' for a, r in sorted(pairs.items())))
    subprocess.run([probe, tmp / 'map.txt'], check=True)


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as directory:
        tmp = Path(directory)
        obj, reference = sys.argv[1:]
        actual, ref = tmp / 'actual.elf', tmp / 'reference.elf'
        for src, dst in ((obj, actual), (reference, ref)):
            subprocess.run(['ld.lld', '--whole-archive', src, '-e', 'str_dispatch', '-o', dst], check=True)
        check(actual, ref)
        check_pickers(obj, reference, tmp)
