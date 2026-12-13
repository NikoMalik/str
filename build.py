import os
import sys

import build

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "dev"))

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

# The bench is not part of either library and CI does not build it: it needs a C
# compiler, which the library does not, and a glibc to be taken against.
lab = command(
    name="lab",
    deps=[configs],
    inputs=[*SOURCES, "$(B)/configs.sk", "$(S)/dev/lab/str_abi.h", "$(S)/dev/lab/bench.c", "$(S)/dev/lab/stubs.c", "$(S)/dev/lab/lab.py", "$(S)/dev/lab/workload.py"],
    outputs=["$(B)/lab/bench", "$(B)/lab/workload.bin"],
    cmd=["python3", "$(S)/dev/lab/lab.py", "build", "-I", "$(B)/configs.sk", "--out", "$(B)/lab"],
    descr="LB",
    color="magenta",
)
