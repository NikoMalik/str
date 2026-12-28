import subprocess
import sys
import tempfile
from pathlib import Path

PICKERS = ('pick_copy_no', 'pick_copy_of', 'pick_copy_ob', 'pick_fill', 'pick_chr')
SLOTS = ('chosen_cfg', 'init_copy_no', 'copy_no_slot_3', 'copy_no_cut_2', 'init_copy_ob',
         'init_copy_of', 'copy_of_slot_3', 'copy_of_cut_2', 'copy_of_slot_4', 'copy_of_cut_3',
         'init_fill', 'fill_slot_3', 'fill_cut_2', 'init_chr')
HERE = Path(__file__).resolve().parent


def canonical(name):
    return name[4:] + '_jcc' if name.startswith('jcc.') else name


def check_pickers(obj, model, tmp):
    flags = ['--globalize-symbol=' + name for name in PICKERS + SLOTS]
    subprocess.run(['objcopy', *flags, obj, tmp / 'actual.o'], check=True)
    probe = tmp / 'pick'
    subprocess.run(['cc', '-O2', '-I', HERE.parent / 'lab', HERE / 'pick.c', model, tmp / 'actual.o', '-o', probe], check=True)
    nm = subprocess.run(['nm', '--defined-only', probe], check=True, capture_output=True, text=True).stdout
    funcs = {name: int(addr, 16) for addr, kind, name in (line.split() for line in nm.splitlines()) if kind in 'tT'}
    base = funcs['str_memcpy']
    (tmp / 'map.txt').write_text(''.join(f'{addr - base} {canonical(name)}\n' for name, addr in sorted(funcs.items())))
    subprocess.run([probe, tmp / 'map.txt'], check=True)


if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as directory:
        check_pickers(Path(sys.argv[1]), Path(sys.argv[2]), Path(directory))
