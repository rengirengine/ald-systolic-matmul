# ald-systolic-matmul

Matrix multiplication hardware in VHDL-2008, written for the Advanced Logic Design course. The main design is a parametric N x N output-stationary systolic array that computes C = A·B for signed integer matrices. Two simpler cores, a row of N multipliers and a single multiplier, serve as reference points for the area/speed comparison. A tiling controller runs M x M products on the fixed N x N array, and a byte-serial wrapper puts each core behind a narrow interface so that place-and-route can report a realistic maximum clock frequency.

All designs are checked in GHDL against a C reference model and synthesised for a Lattice iCE40 HX8K with open-source tools (Yosys, nextpnr, icetime); no board is needed.

## Designs

| Core | Multipliers | Latency in cycles | Cycles at N = 4 | Fmax at N = 4 |
|---|---|---|---|---|
| `systolic_array` | N² | 3N + 1 | 13 | 51.8 MHz |
| `linear_mm` | N | N² + 2 | 18 | 47.0 MHz |
| `naive_mm` | 1 | N³ + 2 | 66 | 46.0 MHz |

The frequencies were measured with each core inside the same streaming wrapper, `mm_stream`. `tiled_mm` computes an M x M product, M a multiple of N, in (M/N)³ · (3N + 2) + (M/N)² + 2 cycles.

### Systolic array

Each processing element multiplies its two operands, adds the product to its accumulator and passes the operands on, A to the right and B downwards, with one register per hop. Row i of A enters at the left edge and column j of B at the top. The controller delays row i and column i by i cycles, so `A[i][k]` and `B[k][j]` meet in PE (i, j) in the same cycle. After 3N + 1 cycles every accumulator holds its element of C.

### Tiling

`tiled_mm` keeps one output tile (ti, tj) in the accumulators of the array while the tiles of A and B along k pass through it. An `accum` input on the array suppresses the clearing of the accumulators at the start of a pass, which allows the partial products to accumulate across tiles. After the last k tile, the controller copies the finished tile out and starts the next one.

## Verification

Every design has a self-checking testbench. `model/golden.c` writes the test vectors and the expected results: five directed corner cases (zeros, identity, all largest positive values, all largest negative values, and largest positive times largest negative) followed by T random cases, all from a given seed. On every test the testbench compares C element by element and also asserts that the measured latency equals the closed-form value from the table above, so a broken schedule fails even when the numbers are right. A cycle watchdog catches a `done` signal that never arrives, and PSL assertions on the control FSMs are evaluated by GHDL during simulation.

The 32-bit accumulator cannot overflow for 8-bit inputs at any array size used here, which keeps the text-file exchange between model and testbench exact.

## Running the simulations

Requirements: [GHDL](https://github.com/ghdl/ghdl) with VHDL-2008 support, a C compiler and, for waveforms, [GTKWave](https://gtkwave.sourceforge.net/). The [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) contains GHDL, GTKWave and the synthesis tools in one package. On macOS, `brew install ghdl gtkwave` works as well.

```sh
make sim                 # vectors from the C model, then all five testbenches
make sim N=8 W=8 T=50    # larger array, more random tests
make sim-tiled M=16 N=4  # 16x16 matrices on the 4x4 array
make wave-systolic       # open the systolic waveform in GTKWave
make clean
```

A passing run prints one line per design:

```
systolic N=4 errors=0 cycles=13
naive    N=4 errors=0 cycles=66
linear   N=4 errors=0 cycles=18
tiled    N=4 M=8 errors=0 cycles=118
stream   N=4 errors=0
```

`DATA_W` (8) and `ACC_W` (32) are constants in `src/mm_pkg.vhd`; `N` and `M` are generics and can be set on the command line. `make sim SEED=2` gives a new, independent set of random vectors, and `VCD=0` turns off waveform dumping for long runs.

The Homebrew build of GHDL ships an unsigned `libgcc_s.1.1.dylib`, which macOS refuses to load. Signing the binaries ad hoc once, and again after every upgrade, solves it:

```sh
B=$(dirname "$(readlink -f /opt/homebrew/bin/ghdl)")
for f in "$B"/*; do codesign --force --sign - "$f"; done
ghdl --version
```

## Synthesis and timing

GHDL's synthesis backend writes Verilog that Yosys reads directly, and nextpnr with icetime gives the timing after place-and-route.

```sh
brew install yosys icestorm nextpnr-ice40
make area N=8      # LUT4, flip-flop and carry counts of the three cores
make timing N=4    # Fmax of each core inside mm_stream
make versions      # tool versions, for the record
```

## Runs on the UniTN cluster

Long campaigns ran on the University of Trento's hpc3 cluster (PBS Pro). The cluster has no EDA modules, so `hpc/setup_oss_cad.sh` installs a pinned OSS CAD Suite release into the home directory and records its URL in `~/oss-cad-suite/INSTALLED_FROM`. Access details are on the [UniTN HPC service page](https://servicedesk.unitn.it/go/en?s=S00111); off campus the VPN is required.

```sh
# from the laptop: copy the project
make clean
rsync -av --exclude .git ./ <user>@hpc3-login.unitn.it:adv-logic-design-project/

# on the login node: install the toolchain once (about 1.5 GB), then check it
cd adv-logic-design-project
OSS_CAD_TAG=2026-07-03 bash hpc/setup_oss_cad.sh
source ~/oss-cad-suite/environment
make sim VCD=0 && make clean

# submit the four campaigns
qsub hpc/job_soak.pbs    # random soak, 32 seeds as a job array
qsub hpc/job_sweep.pbs   # full suite up to N=64
qsub hpc/job_tiled.pbs   # tiled products up to 256x256
qsub hpc/job_synth.pbs   # area up to N=16, place-and-route timing
qstat -u $USER
```

Each job copies `src`, `tb`, `model` and the Makefile into its own scratch directory, so the array jobs never share a GHDL work library or vector files. Because the scripts run with `set -e`, a job writes its marker file in `hpc/results/` only if every assertion passed; a missing marker points to the failed job or seed, which can be resubmitted alone with `qsub -J <s>-<s> hpc/job_soak.pbs`. If the queue name `shortGPUQ` has changed, `qstat -Q` lists the current queues.

The campaign of 3 July 2026 passed completely. The soak run covered 32 seeds with 12,010 vectors each on all five designs, 1.92 million matrix products without a mismatch. The sweep was clean up to N = 64, the tiled run reached 256 x 256 operands on a 16 x 16 array in 205,058 cycles, exactly as the latency formula predicts, and the timing results on the cluster were within 1 MHz of those from the laptop toolchain. `hpc/results/` contains the markers of the soak seeds and of the synthesis job.

## Files

```
src/mm_pkg.vhd          shared types and widths
src/pe.vhd              processing element: multiply-accumulate and operand registers
src/systolic_array.vhd  N x N array, skewed input feed, FSM, accumulate mode
src/linear_mm.vhd       row engine with N multipliers, one output row per N cycles
src/naive_mm.vhd        single-multiplier baseline
src/tiled_mm.vhd        M x M product tiled onto the N x N array
src/mm_stream.vhd       byte-serial wrapper, core selected by a generic
tb/tb_*.vhd             self-checking testbench for each design
model/golden.c          reference model and test vector generator
hpc/                    toolchain setup, PBS job scripts and result markers
```
