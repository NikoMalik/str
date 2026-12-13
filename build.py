import os
import sys

import build

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "dev"))
from lab import arch as lab_arch

FLEET = [*build.glob("$(S)/dev/lab/fleet/*.txt.xz"),
         *build.glob("$(S)/dev/lab/fleet/*.txt.gz"),
         *build.glob("$(S)/dev/lab/fleet/*.txt")]

RULES_SOURCES = [
    "$(S)/dispatch_types.sk", "$(S)/common.sk",
    "$(S)/sse2.sk", "$(S)/sse42.sk", "$(S)/avx2.sk", "$(S)/evex.sk", "$(S)/evex512.sk",
    "$(S)/dev/rules.py", "$(S)/dev/lab/objective.py", *FLEET,
]

SOURCES = [*build.glob("$(S)/*.sk"), "$(S)/dev/phases.json", "$(S)/dev/profiles.json", "$(S)/dev/strcc.py",
           "$(S)/dev/encode.py", "$(S)/dev/x86.py", *build.glob("$(S)/dev/opt/*.py")]

configs = command(
    name="configs",
    inputs=RULES_SOURCES,
    outputs=["$(B)/configs.sk"],
    cmd=["python3", "$(S)/dev/rules.py", "$(B)/configs.sk"],
    descr="GN",
    color="yellow",
)

libstr = command(
    name="libstr",
    deps=[configs],
    inputs=[*SOURCES, "$(B)/configs.sk"],
    outputs=["$(B)/libstr.a", "$(B)/post/report.txt"],
    cmd=["python3", "$(S)/dev/strcc.py", "$(S)", "-I", "$(B)/configs.sk", "-o", "$(B)/libstr.a", "--out", "$(B)/post"],
    ldflags=["$(B)/libstr.a"],
    descr="CC",
    color="cyan",
)
install(libstr)

libstr_wasm2o = command(
    name="libstr_wasm2o",
    deps=[configs],
    inputs=[*SOURCES, "$(B)/configs.sk"],
    outputs=["$(B)/wasm2o/libstr.a", "$(B)/wasm2o/libstr.o", "$(B)/wasm2o/report.txt"],
    cmd=["python3", "$(S)/dev/strcc.py", "$(S)", "-I", "$(B)/configs.sk", "--abi", "wasm2o", "-o", "$(B)/wasm2o/libstr.a", "--out", "$(B)/wasm2o"],
    descr="CC",
    color="cyan",
)

# The bench and Arch chroot lab are not part of either library and CI does not
# build them: they need a C compiler, which the library does not, and pinned
# Arch Linux packages for glibc 2.43 + real dynamically-linked applications.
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

lab = command(
    name="lab",
    deps=[configs, lab_sysroot],
    inputs=[
        *SOURCES, "$(B)/configs.sk", "$(B)/lab/sysroot",
        "$(S)/dev/lab/str_abi.h", "$(S)/dev/lab/bench.c", "$(S)/dev/lab/stubs.c",
        "$(S)/dev/lab/lab.py", "$(S)/dev/lab/workload.py", "$(S)/dev/lab/real_calls.bin.xz",
    ],
    outputs=["$(B)/lab/bench", "$(B)/lab/workload.bin"],
    cmd=["python3", "$(S)/dev/lab/lab.py", "build", "--sysroot", "$(B)/lab/sysroot", "-I", "$(B)/configs.sk", "--out", "$(B)/lab"],
    descr="LB",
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
    deps=[configs, libstr, lab_sysroot],
    inputs=[
        *SOURCES, "$(B)/configs.sk", "$(B)/libstr.a", "$(B)/lab/sysroot",
        "$(S)/dev/lab/preload.c", "$(S)/dev/lab/str_abi.h", "$(S)/dev/lab/real_bench.py", "$(S)/dev/lab/lab.py",
    ],
    outputs=["$(B)/lab/libstr.so", "$(B)/lab/libstr_direct.so"],
    cmd=[
        "python3", "$(S)/dev/lab/real_bench.py", "--build-preload",
        "--archive", "$(B)/libstr.a", "--configs", "$(B)/configs.sk", "--sysroot", "$(B)/lab/sysroot",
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
