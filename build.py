import os
import sys

import build

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "dev"))
from lab import arch as lab_arch
from proof import targets as proof_targets

FLEET = [*build.glob("$(S)/dev/lab/fleet/*")]

RULES_SOURCES = [
    "$(S)/dev/kernels.json", "$(S)/dev/rules.py", "$(S)/dev/lab/objective.py", "$(S)/dev/lab/bench.c", "$(S)/dev/lab/run.py",
    *FLEET,
]

ASM_SOURCES = ["$(S)/str.S", *build.glob("$(S)/asm/*.S")]

libstr = command(
    name="libstr",
    inputs=ASM_SOURCES,
    outputs=["$(B)/libstr.a", "$(B)/libstr.o"],
    cmd=["sh", "-c", 'cc -DSTR_PREFIX_ONLY -c "$0" -o "$1" && ar rcs "$2" "$1"', "$(S)/str.S", "$(B)/libstr.o", "$(B)/libstr.a"],
    ldflags=["$(B)/libstr.a"],
    descr="AS",
    color="cyan",
)
install(libstr)

arch_pkgs = {
    name: command(
        name=f"arch_pkg_{name.replace('+', 'x').replace('-', '_')}",
        local=True,
        inputs=["$(S)/dev/lab/arch.py"],
        outputs=[f"$(B)/lab/pkgs/{filename}"],
        cmd=["python3", "$(S)/dev/lab/arch.py", "fetch", name, f"$(B)/lab/pkgs/{filename}"],
        descr="FE",
        color="blue",
    )
    for name, (_repo, filename, _sha256) in lab_arch.PACKAGES.items()
}
group("lab_pkgs", *arch_pkgs.values())

lab_sysroot = command(
    name="lab_sysroot",
    deps=[arch_pkgs[k] for k in lab_arch.SYSROOT_ORDER],
    inputs=["$(S)/dev/lab/arch.py", *(arch_pkgs[k].outputs[0] for k in lab_arch.SYSROOT_ORDER)],
    outputs=["$(B)/lab/sysroot"],
    cmd=["python3", "$(S)/dev/lab/arch.py", "sysroot", "--out", "$(B)/lab/sysroot",
         *(arch_pkgs[k].outputs[0] for k in lab_arch.SYSROOT_ORDER)],
    descr="AR",
    color="yellow",
)

LAB_SOURCES = [
    *ASM_SOURCES, "$(S)/dev/lab/bench.S",
    "$(S)/dev/lab/str_abi.h", "$(S)/dev/lab/bench.c", "$(S)/dev/lab/stubs.c",
    "$(S)/dev/lab/lab.py", "$(S)/dev/lab/workload.py", "$(S)/dev/lab/emu.py", "$(S)/dev/lab/real_calls.bin.xz",
]

lab = command(
    name="lab",
    inputs=LAB_SOURCES,
    outputs=["$(B)/lab/bench", "$(B)/lab/workload.bin"],
    cmd=["python3", "$(S)/dev/lab/lab.py", "build", "--out", "$(B)/lab"],
    descr="LB",
    color="magenta",
)

lab_portable = command(
    name="lab_portable",
    deps=[lab_sysroot],
    inputs=[*LAB_SOURCES, "$(B)/lab/sysroot"],
    outputs=["$(B)/lab/portable/bench", "$(B)/lab/portable/workload.bin"],
    cmd=["python3", "$(S)/dev/lab/lab.py", "build", "--sysroot", "$(B)/lab/sysroot", "--out", "$(B)/lab/portable"],
    descr="LB",
    color="magenta",
)

lab_probe = command(
    name="lab_probe",
    deps=[lab_portable],
    inputs=[*lab_portable.outputs, "$(S)/dev/lab/run-fleet", "$(S)/LICENSE"],
    outputs=["$(B)/lab/str-probe.tar.xz"],
    cmd=["tar", "-chf", "$(B)/lab/str-probe.tar.xz", "-I", "xz -3", "--owner=0", "--group=0", "--numeric-owner",
         "--transform=s,^,str-probe/,",
         "-C", "$(B)/lab/portable", "bench", "workload.bin", "-C", "$(S)", "LICENSE", "-C", "dev/lab", "run-fleet"],
    descr="TX",
    color="magenta",
)

lab_arch_root = command(
    name="lab_arch",
    deps=[arch_pkgs[k] for k in lab_arch.CHROOT_ORDER],
    inputs=["$(S)/dev/lab/arch.py", *(arch_pkgs[k].outputs[0] for k in lab_arch.CHROOT_ORDER)],
    outputs=["$(B)/lab/arch"],
    cmd=["python3", "$(S)/dev/lab/arch.py", "chroot", "--out", "$(B)/lab/arch",
         *(arch_pkgs[k].outputs[0] for k in lab_arch.CHROOT_ORDER)],
    descr="AR",
    color="yellow",
)

lab_arch_exec = command(
    name="lab_arch_exec",
    deps=[lab_sysroot],
    inputs=["$(S)/dev/lab/arch.py", "$(S)/dev/lab/lab.py", "$(S)/dev/lab/arch_exec.c", "$(S)/dev/lab/stubs.c", "$(B)/lab/sysroot"],
    outputs=["$(B)/lab/arch_exec"],
    cmd=["python3", "$(S)/dev/lab/arch.py", "build-exec", "--sysroot", "$(B)/lab/sysroot", "--out", "$(B)/lab/arch_exec"],
    descr="CC",
    color="cyan",
)

lab_preload = command(
    name="lab_preload",
    local=True,
    deps=[libstr, lab_sysroot],
    inputs=[
        *RULES_SOURCES, "$(B)/libstr.a", "$(B)/lab/sysroot",
        "$(S)/dev/lab/preload.c", "$(S)/dev/lab/choose.c", "$(S)/dev/lab/stubs.c", "$(S)/dev/lab/str_abi.h",
        "$(S)/dev/lab/real_bench.py", "$(S)/dev/lab/lab.py",
    ],
    outputs=["$(B)/lab/libstr.so", "$(B)/lab/libstr_direct.so"],
    cmd=[
        "python3", "$(S)/dev/lab/real_bench.py", "--build-preload",
        "--archive", "$(B)/libstr.a", "--sysroot", "$(B)/lab/sysroot",
        "--out", "$(B)/lab/libstr.so", "--out-direct", "$(B)/lab/libstr_direct.so",
    ],
    descr="LD",
    color="cyan",
)

lab_record_so = command(
    name="lab_record_so",
    deps=[lab_sysroot],
    inputs=["$(B)/lab/sysroot", "$(S)/dev/lab/record.c", "$(S)/dev/lab/pack_real.py", "$(S)/dev/lab/lab.py"],
    outputs=["$(B)/lab/record.so"],
    cmd=["python3", "$(S)/dev/lab/pack_real.py", "--build-record-so", "--sysroot", "$(B)/lab/sysroot", "--out", "$(B)/lab/record.so"],
    descr="LD",
    color="cyan",
)

lab_real_data = command(
    name="lab_real_data",
    deps=[lab_arch_root, lab_arch_exec],
    inputs=["$(B)/lab/arch", "$(B)/lab/arch_exec", "$(S)/dev/lab/real_bench.py", "$(S)/dev/lab/lab.py"],
    outputs=["$(B)/lab/real_data"],
    cmd=[
        "python3", "$(S)/dev/lab/real_bench.py", "--build-corpora",
        "--chroot", "$(B)/lab/arch", "--exec", "$(B)/lab/arch_exec", "--out", "$(B)/lab/real_data",
    ],
    descr="GN",
    color="yellow",
)

lab_real_check = command(
    name="lab_real_check",
    local=True,
    deps=[lab_arch_root, lab_arch_exec, lab_preload, lab_real_data],
    inputs=[
        "$(B)/lab/arch", "$(B)/lab/arch_exec", "$(B)/lab/libstr.so", "$(B)/lab/libstr_direct.so",
        "$(B)/lab/real_data", "$(S)/dev/lab/real_bench.py", "$(S)/dev/lab/lab.py",
    ],
    outputs=["$(B)/lab/real_check.txt"],
    cmd=[
        "python3", "$(S)/dev/lab/real_bench.py", "--smoke-check",
        "--chroot", "$(B)/lab/arch", "--exec", "$(B)/lab/arch_exec", "--corpora", "$(B)/lab/real_data",
        "--so", "$(B)/lab/libstr.so", "--direct-so", "$(B)/lab/libstr_direct.so", "--out", "$(B)/lab/real_check.txt",
    ],
    descr="CK",
    color="light-green",
)

lab_traces = command(
    name="lab_traces",
    local=True,
    deps=[lab_arch_root, lab_arch_exec, lab_record_so],
    inputs=["$(B)/lab/arch", "$(B)/lab/arch_exec", "$(B)/lab/record.so", "$(S)/dev/lab/pack_real.py", "$(S)/dev/lab/lab.py"],
    outputs=["$(B)/lab/traces", "$(B)/lab/real_calls.bin.xz"],
    cmd=[
        "python3", "$(S)/dev/lab/pack_real.py", "--record",
        "--chroot", "$(B)/lab/arch", "--exec", "$(B)/lab/arch_exec",
        "--record-so", "$(B)/lab/record.so", "--traces", "$(B)/lab/traces", "--out", "$(B)/lab/real_calls.bin.xz",
    ],
    descr="GN",
    color="magenta",
)

group("lab_real", lab_arch_root, lab_arch_exec, lab_preload, lab_real_data, lab_real_check)
group("lab_all", lab, lab_arch_root, lab_arch_exec, lab_preload, lab_record_so, lab_real_data, lab_real_check, lab_traces)

# Formal SMT verification (`./build -j8 prove`): symbolic execution + Houdini
# loop induction directly on the linked x86-64 machine code
# (`$(B)/proof/libstr.elf`) + hardware oracle replay.
proof_elf = command(
    name="proof_elf",
    deps=[libstr],
    inputs=["$(B)/libstr.a", "$(S)/dev/proof/oracle.py", "$(S)/dev/lab/lab.py"],
    outputs=["$(B)/proof/libstr.elf"],
    cmd=["python3", "$(S)/dev/proof/oracle.py", "--link-elf", "--libstr", "$(B)/libstr.a", "--out", "$(B)/proof/libstr.elf"],
    descr="LD",
    color="cyan",
)

configs = command(
    name="configs",
    inputs=[*RULES_SOURCES, "$(S)/asm/pick_rules.S"],
    outputs=["$(B)/pick_rules.S"],
    cmd=["sh", "-c", 'python3 "$0" --asm "$1" && cmp "$1" "$2"', "$(S)/dev/rules.py",
         "$(B)/pick_rules.S", "$(S)/asm/pick_rules.S"],
    descr="CK",
    color="light-green",
)

proof_model = command(
    name="proof_model",
    inputs=RULES_SOURCES,
    outputs=["$(B)/proof/model.c"],
    cmd=["python3", "$(S)/dev/rules.py", "$(B)/proof/model.c"],
    descr="GN",
    color="yellow",
)

proof_check_assembly = command(
    name="proof_check_assembly",
    deps=[libstr, proof_model],
    inputs=["$(B)/libstr.o", "$(B)/proof/model.c", "$(S)/dev/proof/check_assembly.py",
            "$(S)/dev/proof/pick.c", "$(S)/dev/lab/str_abi.h"],
    outputs=["$(B)/proof/assembly.txt"],
    cmd=["sh", "-c", 'python3 "$0" "$1" "$2" > "$3"', "$(S)/dev/proof/check_assembly.py",
         "$(B)/libstr.o", "$(B)/proof/model.c", "$(B)/proof/assembly.txt"],
    descr="CK",
    color="light-green",
)

proof_large = command(
    name="proof_large",
    deps=[libstr],
    inputs=["$(B)/libstr.a", "$(S)/dev/proof/large.c", "$(S)/dev/lab/str_abi.h"],
    outputs=["$(B)/proof/large"],
    cmd=["sh", "-c", 'cc -O2 "$0" "$1" -o "$2" && "$2"', "$(S)/dev/proof/large.c", "$(B)/libstr.a", "$(B)/proof/large"],
    descr="CK",
    color="light-green",
)

proof_oracle = command(
    name="proof_oracle",
    deps=[libstr],
    inputs=[
        "$(B)/libstr.a", "$(S)/dev/proof/oracle.c",
        "$(S)/dev/proof/oracle.py", "$(S)/dev/lab/lab.py",
    ],
    outputs=["$(B)/proof/oracle"],
    cmd=["python3", "$(S)/dev/proof/oracle.py", "--libstr", "$(B)/libstr.a", "--out", "$(B)/proof/oracle"],
    descr="LD",
    color="cyan",
)

PROOF_INPUTS = [
    "$(S)/dev/proof/prove.py", "$(S)/dev/proof/machine.py", "$(S)/dev/proof/smt.py",
    "$(S)/dev/proof/targets.py", "$(S)/dev/proof/node.py", "$(S)/dev/x86.py", "$(S)/dev/elf.py", "$(S)/dev/layout.py",
]

proof_check_targets = command(
    name="proof_check_targets",
    deps=[proof_elf],
    inputs=["$(B)/proof/libstr.elf", "$(S)/dev/proof/check_targets.py", *PROOF_INPUTS],
    outputs=["$(B)/proof/targets.txt"],
    cmd=["sh", "-c", 'python3 "$0" "$1" > "$2"', "$(S)/dev/proof/check_targets.py", "$(B)/proof/libstr.elf", "$(B)/proof/targets.txt"],
    descr="CK",
    color="light-green",
)

proof_check_smt = command(
    name="proof_check_smt",
    inputs=["$(S)/dev/proof/check_smt.py", "$(S)/dev/proof/smt.py"],
    outputs=["$(B)/proof/check_smt.txt"],
    cmd=["sh", "-c", 'python3 "$0" --n 3000 > "$1"', "$(S)/dev/proof/check_smt.py", "$(B)/proof/check_smt.txt"],
    descr="PR",
    color="light-magenta",
)

replay_commands = []
for replay_spec, bundles in (
    ("strlen", ("avx2", "evex512")),
    ("memset", ("evex512",)),
    ("memcmp", ("evex512",)),
    ("memchr", ("avx2", "avx2_jcc", "evex512")),
    ("strnlen", ("evex512",)),
    ("strcat", ("avx2", "evex", "evex512")),
    ("strcspn", ("avx2_jcc",)),
    ("strspn", ("base", "avx2", "evex512")),
    ("memmem", ()),
    ("strstr", ()),
):
    funcs = ",".join(proof_targets.FUNCS[replay_spec][c] for c in bundles) if bundles else ",".join(
        f"{replay_spec}_scan_{isa}" for isa in ("sse2", "avx2", "evex", "evex512"))
    replay_commands.append(f'python3 "$0" --elf "$1" --oracle "$2" --func {funcs} --spec {replay_spec} --n 200')

proof_replay = command(
    name="proof_replay",
    deps=[proof_elf, proof_oracle],
    inputs=["$(B)/proof/libstr.elf", "$(B)/proof/oracle", "$(S)/dev/proof/replay.py", *PROOF_INPUTS],
    outputs=["$(B)/proof/replay.txt"],
    cmd=[
        "sh", "-c", "(" + " && ".join(replay_commands) + ') > "$3"',
        "$(S)/dev/proof/replay.py", "$(B)/proof/libstr.elf", "$(B)/proof/oracle", "$(B)/proof/replay.txt",
    ],
    descr="PR",
    color="light-magenta",
)

prove_asm_nodes = [
    command(
        name=f"proof_asm_{pname}",
        deps=[proof_elf],
        inputs=["$(B)/proof/libstr.elf", *PROOF_INPUTS],
        outputs=[f"$(B)/proof/asm/{pname}.txt"],
        cmd=[
            "sh", "-c",
            f'PROVE_WORKERS=1 python3 "$0" --elf "$1" --func {pfunc} --spec {pspec} {" ".join(pextra)} > "$2"',
            "$(S)/dev/proof/prove.py", "$(B)/proof/libstr.elf", f"$(B)/proof/asm/{pname}.txt",
        ],
        descr="PR",
        color="light-magenta",
    )
    for pname, pfunc, pspec, pextra in proof_targets.SMOKE
]

# Symbolic execution does not require the target ISA or the lab sysroot.
asm_symbolic = [proof_elf, proof_check_targets, proof_check_smt, *prove_asm_nodes]
group("prove_symbolic", proof_check_assembly, *asm_symbolic)
asm_checks = [*asm_symbolic, proof_large, proof_oracle, proof_replay]
group("prove_asm", *asm_checks)
group("prove", proof_check_assembly, *asm_checks)


# The extended graph is opt-in. A caller only runs after the named contracts
# have been proved, including all bundle copies for a derived wrapper.
def proof_node(name, args, deps):
    out = f"$(B)/proof/{name}.txt"
    return command(
        name="proof_" + name,
        deps=[proof_elf, proof_check_targets, *deps],
        inputs=["$(B)/proof/libstr.elf", "$(S)/dev/proof/run.py", "$(S)/dev/proof/worker.py",
                *PROOF_INPUTS, *[d.outputs[0] for d in deps]],
        outputs=[out],
        cmd=["python3", "$(S)/dev/proof/node.py", "--elf", "$(B)/proof/libstr.elf", "--out", out, *args],
        descr="PR",
        color="light-magenta",
    )


shared_proofs = {}


def prove_cases(name, spec, func, callees, split=None, setmax=None):
    args = ["--spec", spec, "--func", func]
    if setmax:
        args += ["--setmax", str(setmax)]
    contract = ["--callee", *[d.outputs[0] for d in callees]] if callees else []
    if not split:
        # Several bundles point at exactly the same kernel in this ELF. Keep
        # one result per bundle but run each distinct proof command only once.
        key = (*args, *contract)
        if key not in shared_proofs:
            shared_proofs[key] = proof_node(name, key, callees)
            return shared_proofs[key]
        original = shared_proofs[key]
        out = f"$(B)/proof/{name}.txt"
        return command(
            name="proof_" + name,
            deps=[original],
            inputs=[original.outputs[0]],
            outputs=[out],
            cmd=["cp", original.outputs[0], out],
            descr="CP",
            color="cyan",
        )
    parts = [proof_node(f"{name}_{i}", [*args, "--classes", str(split), "--align", str(i), *contract], callees)
             for i in range(split)]
    return proof_node(name, [*args, "--of", *[p.outputs[0] for p in parts]], parts)


extended = {}
for spec in proof_targets.order():
    for config in proof_targets.configs(spec):
        key = (spec, config)
        callees = [extended[d, config] for d in proof_targets.deps(spec, config)]
        extended[key] = prove_cases(proof_targets.name(*key), spec, proof_targets.FUNCS[spec][config], callees,
                                    proof_targets.SPLIT.get(key), proof_targets.SETMAX.get(key))
for spec, func in proof_targets.DERIVED.items():
    callees = [extended[d, c] for d in proof_targets.DERIVED_DEPS[spec] for c in proof_targets.configs(d)]
    extended[spec, "all"] = prove_cases(spec, spec, func, callees, proof_targets.DERIVED_CASES.get(spec))
group("proof", *extended.values())
