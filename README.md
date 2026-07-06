# Designing a Matrix-Multiplication Hardware Accelerator with VHDL

Parametric **N×N output-stationary systolic array** that computes 'C = A·B' for signed fixed-point matrices, compared against a linear row engine (N MACs) and a sequential single-MAC baseline. A tiling controller runs M×M matrices on the fixed N×N array, and a byte-serial wrapper takes the cores through real place-and-route timing. Everything operates in-simulation.

Course: **Advanced Logic Design**

## What this demonstrates
- **Datapath and Control**: a grid of MAC processing elements and an FSM controller.
- **Parallelism & Pipelining**: systolic array covering pipelining, retiming, and structural parallelism.
- **Three-point area/speed trade-off**: systolic (`~3N` cycles, `N²` multipliers) vs. linear (`~N²` cycles, `N` multipliers) vs. naive (`~N³` cycles, 1 multiplier).
- **Tiled operation**: blocked matmul of any `M = k·N` on the fixed array, accumulating output tiles in place (how real matrix engines scale).
- **Verification methodology**: self-checking testbenches against a C golden model (directed corner cases + random), exact per-test latency asserts, cycle watchdogs, and PSL control-protocol assertions checked live by GHDL.
- **Real timing**: yosys + nextpnr-ice40 + icetime give closed Fmax for all three cores behind an identical streaming harness.

## Requirements
- [GHDL](https://github.com/ghdl/ghdl) (VHDL-2008): `brew install ghdl`
- A C compiler (`cc`/`clang`, ships with Xcode CLT)
- [GTKWave](https://gtkwave.sourceforge.net/) for waveforms (optional):
  `brew install gtkwave`

> The [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)
> bundles ghdl + gtkwave + yosys if you'd rather not use brew.

### macOS
The Homebrew ghdl cask ships an unsigned `libgcc_s.1.1.dylib` that macOS blocks. (might be deprecated in future)
Ad hoc re-sign the binaries once (re-run after any reinstall/upgrade):
```sh
B=$(dirname "$(readlink -f /opt/homebrew/bin/ghdl)")
for f in "$B"/*; do codesign --force --sign - "$f"; done
ghdl --version    # should now print the version
```

## Quick start
```sh
make sim                 # generate vectors, run all five testbenches (self-checking)
make sim N=8 W=8 T=50    # bigger array / more random tests
make sim-tiled M=16 N=4  # 16x16 matrices tiled onto the 4x4 array
make wave-systolic       # inspect the dataflow in GTKWave
make clean
```
A passing run prints, for each design:
```
systolic N=4 errors=0 cycles=13
naive    N=4 errors=0 cycles=66
linear   N=4 errors=0 cycles=18
tiled    N=4 M=8 errors=0 cycles=118
stream   N=4 errors=0
```
Use those cycle counts (sweep `N`) for the speed comparison of the report.
Every bench also asserts its exact latency model (`3N+1`, `N²+2`, `N³+2`,
tiled formula) on every single test, so a broken schedule fails loudly.

## Files
```
src/mm_pkg.vhd          shared types
src/pe.vhd              processing element (MAC + pass-through registers)
src/systolic_array.vhd  NxN array, skewed feeding, FSM, accumulate mode, PSL
src/naive_mm.vhd        sequential single-MAC baseline, PSL
src/linear_mm.vhd       row engine, N MACs, one output row per N cycles, PSL
src/tiled_mm.vhd        MxM matmul tiled onto the NxN array, PSL
src/mm_stream.vhd       byte-serial wrapper (pin-realistic, core selectable)
tb/tb_*.vhd             self-checking testbenches, one per design
model/golden.c          reference model, directed + random vector generator
docs/make_figs.py       regenerates the measurement plots
docs/make_diagrams.py   regenerates the block/FSM/tiling diagrams
docs/fig_*.png          report figures
docs/report.tex         the report (make report)
docs/slides.tex         the presentation (make slides)
hpc/                    UniTN cluster: toolchain setup + PBS job scripts
```

## Parameters
| Name     | Where                                       | Default |
|----------|---------------------------------------------|---------|
| `N`      | generic on the top entities (array size)    | 4       |
| `DATA_W` | constant in `src/mm_pkg.vhd` (input width)  | 8       |
| `ACC_W`  | constant in `src/mm_pkg.vhd` (accumulator)  | 32      |

Sweep the size with `make sim N=8`. `DATA_W`/`ACC_W` are fixed in the package. A 32-bit accumulator can't overflow with `DATA_W=8` for any
possible `N`, so the text-file exchange with the testbench remains exact.

## How it works
Row `i` of `A` enters the left edge, while column `j` of `B` enters the top edge. Each PE multiplies its operands and forwards them (1 register per hop) to its right and down neighbors. To ensure that `A[i][k]` and `B[k][j]` intersect at PE `(i,j)` on the same cycle, the controller skews the edge inputs by indexing the stored matrices with `cnt-i`. After `~3N` cycles, each accumulator reaches its final `C[i][j]`.

## Synthesis and timing
No need for a board or even Vivado. GHDL's synth backend emits Verilog that plain Yosys
reads, and nextpnr + icetime close real timing on an iCE40 hx8k.
```sh
brew install yosys icestorm nextpnr-ice40
make area N=8      # LUT4 / FF / CARRY for the three cores at N
make timing N=4    # place-and-route Fmax for each core behind mm_stream
make figs          # regenerate report figures (needs python3 + matplotlib)
```
The numbers and plots in [docs/report.tex](docs/report.tex) were produced accordingly.
At N=4 the wrapped systolic core closes at 51.8 MHz, the linear engine at 47.0,
the naive baseline at 46.0.

## Reproducibility
Every number in the report traces back to one seeded, self-checking flow:

- **Vectors are deterministic**: `model/golden.c` takes `N W T SEED`, so
  `make sim SEED=1` regenerates the exact vectors behind the report. Different
  seeds give independent campaigns.
- **Latency claims are asserted, not observed**: each testbench fails if the
  measured cycle count deviates from its closed-form model on *any* test.
- **Tool versions are recorded**: `make versions` prints ghdl/yosys/nextpnr/cc
  versions; the HPC jobs log them at the top of every run, and
  `hpc/setup_oss_cad.sh` writes the exact toolchain release URL to
  `~/oss-cad-suite/INSTALLED_FROM`.
- **Waveform-free long runs**: `make soak N=4 T=10000 SEED=3` runs the full
  five-bench suite without VCDs (add `VCD=0` to any sim target for the same).
- **One command per artifact**: `make sim` (correctness), `make area`
  (cells), `make timing` (Fmax), `make figs` (plots), `make report` and
  `make slides` (the documents, via tectonic).

## Running on the UniTN HPC cluster
The cluster (PBS Pro, `qsub`/`qstat`; queue `shortGPUQ` worked in July 2026,
`qstat -Q` lists the current ones) has no EDA modules, so the jobs use the
self-contained [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)
— ghdl, yosys, nextpnr-ice40 and icetime in one tarball, no root needed.
Account details and the current login host are on the
[UniTN HPC service card](https://servicedesk.unitn.it/go/en?s=S00111)
(use the UniTN VPN when off campus).

```sh
# 1. copy the folder over (from the laptop; re-run to push changes)
make clean
rsync -av --exclude .git ./ <user>@hpc3-login.unitn.it:adv-logic-design-project/

# 2. install the toolchain once (~1.5 GB in $HOME, release URL recorded in
#    ~/oss-cad-suite/INSTALLED_FROM; OSS_CAD_PREFIX=/path relocates it, then
#    adjust the source line in hpc/job_*.pbs to match)
ssh <user>@hpc3-login.unitn.it
cd adv-logic-design-project
OSS_CAD_TAG=2026-07-03 bash hpc/setup_oss_cad.sh

# 3. sanity check on the login node (~1 min, all five must say errors=0)
source ~/oss-cad-suite/environment
make sim VCD=0 && make clean

# 4. submit the campaigns (from the repo root)
qsub hpc/job_soak.pbs    # 32-seed random soak, job array
qsub hpc/job_sweep.pbs   # full suite to N=64
qsub hpc/job_tiled.pbs   # tiled scaling to 256x256 operands
qsub hpc/job_synth.pbs   # area to N=16, P&R timing

# 5. watch (job stdout lands in the repo root as mm_*.o<id> when done)
qstat -u $USER           # all jobs
qstat -t <jobid>         # per-seed view of the soak array

# 6. check success: one marker per campaign, plus one per soak seed
ls hpc/results/          # soak_ok_1..32 / sweep_ok / tiled_ok / synth_ok

# 7. extract the numbers into one paste-able file
{ echo "== soak ==";  ls hpc/results/soak_ok_* | wc -l; cat hpc/results/*.txt;
  echo "== sweep =="; grep -h "report note" mm_sweep.o* mm_tiled.o* | sed 's/.*note): //';
  echo "== synth =="; grep -hE "^== |SB_LUT4|SB_CARRY|Timing estimate" mm_synth.o*;
  echo "== tools =="; grep -hE "GHDL|Yosys|nextpnr" mm_sweep.o* | sort -u; cat ~/oss-cad-suite/INSTALLED_FROM;
} > hpc_summary.txt

# 8. bring the evidence home (from the laptop), then tidy up on the cluster
scp <user>@hpc3-login.unitn.it:adv-logic-design-project/hpc_summary.txt .
rm -f mm_*.o* mm_*.e* && rm -rf ~/scratch_mm   # scratch is only left by failed jobs
```

Each job copies `src tb model Makefile` into a private scratch directory, so
parallel array jobs never share a GHDL work library or vector files, and a
job writes its `*_ok` marker only if every assertion passed (`set -e`). A
missing marker means that job or seed failed: read the log tail
(`tail -40 mm_soak.o*.<seed>`) and resubmit — a single soak seed reruns
alone with `qsub -J <s>-<s> hpc/job_soak.pbs`. If the queue name is
rejected, patch it with `sed -i 's/shortGPUQ/<actual>/' hpc/job_*.pbs`.

The 2026-07-03 campaign on `hpc3` passed in full ([hpc_summary.txt](hpc_summary.txt)):
32 soak seeds x 12010 vectors x five designs = 1.92M matrix products with
zero mismatches, the size sweep clean to N=64, tiled scaling to 256x256
operands (205058 cycles, matching the latency model exactly), synthesis to
N=16 and P&R within 1 MHz of the laptop toolchain.

by Burak Can Arikan
