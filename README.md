# ald-systolic-matmul

This repository contains VHDL designs for matrix multiplication of square matrices with signed integer values. These designs are an **output-stationary systolic array** and two other simpler cores for the comparison of area and speed, one featuring a row of N multipliers and other a single multiplier. The tiling controller computes M-by-M matrix products on the fixed N-by-N array by dividing the matrices into N-by-N tiles. The byte-serial wrapper `mm_stream` connects the selected core to an 8-bit data interface; hence, timing analysis yields a realistic estimate of the maximum clock frequency (Fmax).

The designs are synthesized for the Lattice iCE40 HX8K FPGA board. The project utilizes Yosys for synthesis, nextpnr for placement and routing, and icetime for timing analysis. 

## Designs

| Core             | Multipliers | Latency in cycles | Cycles at N = 4 | Fmax at N = 4 |
| ---------------- | ----------- | ----------------- | --------------- | ------------- |
| `systolic_array` | N²          | 3N + 1            | 13              | 51.8 MHz      |
| `linear_mm`      | N           | N² + 2            | 18              | 47.0 MHz      |
| `naive_mm`       | 1           | N³ + 2            | 66              | 46.0 MHz      |

For an M-by-M product, where M is a multiple of N, `tiled_mm` runs for `(M/N)^3 x (3N + 2) + (M/N)^2 + 2` cycles.

### Systolic array

Each processing element multiplies its two operands and adds the product to its accumulator. Through a pipeline register, it forwards the A operand to its right neighbor and the B operand to the neighbor below. Row i of A enters the array at the left edge, while column j of B enters at the top. Because the controller delays row i of A by i cycles and column j of B by j cycles, the operands `A[i][k]` and `B[k][j]` reach PE (i, j) in the same cycle. After 3N + 1 cycles, the accumulator of PE (i, j) holds element (i, j) of the product matrix C.

### Tiling

The tiling controller `tiled_mm` keeps one output tile (ti, tj) in the accumulators while the array processes successive pairs of input tiles (ti, k) of A and (k, tj) of B. The array has an `accum` input that prevents the accumulators from being cleared at the start of a tile multiplication. With `accum` asserted, the products of successive tile pairs are summed in the same accumulators. The controller reads the completed tile from the accumulators after the last tile multiplication and then begins the next output tile.

## Verification

All five designs have self-checking testbenches. For a given seed, the reference model in `model/golden.c` generates the test vectors together with the expected results. The vectors begin with five directed corner cases, which use zero matrices, the identity matrix, matrices filled with the largest signed 8-bit value (127), matrices filled with the smallest signed 8-bit value (−128), and the product of a matrix filled with 127 and one filled with −128. After the corner cases come `T` randomly generated test cases.

The testbenches compare C with the expected result element by element. They also assert that the measured latency equals the cycle count given by the corresponding latency formula above. With this latency check, designs with a faulty schedule fail even when their results are correct. The testbenches include a watchdog timer that reports a failure if the `done` signal does not arrive within a specified number of clock cycles. During simulation, GHDL evaluates Property Specification Language (PSL) assertions on the control finite-state machines (FSMs) as well.

The integer values that the model and the testbenches exchange through text files are exact, because the 32-bit accumulator cannot overflow with 8-bit inputs at any array size used in this project.

## Running the simulations

The simulations require [GHDL](https://github.com/ghdl/ghdl) with VHDL-2008 support and a C compiler. To view waveforms, you need [GTKWave](https://gtkwave.sourceforge.net/). The [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) provides GHDL and GTKWave together with the synthesis tools in one package. On macOS, both programs can also be installed with `brew install ghdl gtkwave`.

```sh
make sim                 # vectors from the C model, then all five testbenches
make sim N=8 W=8 T=50    # larger array, more random tests
make sim-tiled M=16 N=4  # 16-by-16 matrices on the 4-by-4 array
make wave-systolic       # open the systolic waveform in GTKWave
make clean
```

On success, `make sim` prints one line per design.

```
systolic N=4 errors=0 cycles=13
naive    N=4 errors=0 cycles=66
linear   N=4 errors=0 cycles=18
tiled    N=4 M=8 errors=0 cycles=118
stream   N=4 errors=0
```

The data width `DATA_W` (8 bits) and the accumulator width `ACC_W` (32 bits) are constants in `src/mm_pkg.vhd`. The array size `N` and the matrix size `M` are VHDL generics that can be set on the command line. Changing the seed, as in `make sim SEED=2`, produces a new, independent set of random vectors. For long runs, setting `VCD=0` disables waveform dumping.

The Homebrew build of GHDL includes an unsigned copy of the `libgcc_s.1.1.dylib` library, which macOS does not load. To resolve the problem, sign the binaries ad hoc with the commands below, and repeat the signing whenever Homebrew upgrades GHDL.

```sh
B=$(dirname "$(readlink -f /opt/homebrew/bin/ghdl)")
for f in "$B"/*; do codesign --force --sign - "$f"; done
ghdl --version
```

## Synthesis and timing

The synthesis backend of GHDL produces Verilog that Yosys reads directly. After nextpnr has placed and routed the design, icetime reports the estimated critical path delay and maximum clock frequency.

```sh
brew install yosys icestorm nextpnr-ice40
make area N=8      # counts of 4-input lookup tables (LUT4s), flip-flops and carry cells per core
make timing N=4    # Fmax of each core inside mm_stream
make versions      # tool versions, for reproducibility
```

## Runs on the UniTN cluster

The long verification campaigns were run on hpc3, the University of Trento’s computing cluster, which uses the PBS Pro job scheduler. Because the cluster does not provide environment modules for electronic design automation (EDA) tools, the script `hpc/setup_oss_cad.sh` installs a pinned release of the OSS CAD Suite in the home directory and records its download URL in `~/oss-cad-suite/INSTALLED_FROM`. Instructions for obtaining access are on the [UniTN HPC service page](https://servicedesk.unitn.it/go/en?s=S00111). Access from outside the campus requires the university VPN.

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
qsub hpc/job_soak.pbs    # randomized soak test with 32 seeds, one per job in the array
qsub hpc/job_sweep.pbs   # full test suite for array sizes up to N=64
qsub hpc/job_tiled.pbs   # tiled products up to 256-by-256
qsub hpc/job_synth.pbs   # resource usage up to N=16, timing analysis after placement and routing
qstat -u $USER
```

The jobs of a PBS job array do not share a GHDL work library or vector files, because each job copies `src`, `tb`, `model` and the Makefile into its own scratch directory. With `set -e` in the scripts, the jobs write their success marker files to `hpc/results/` only if all of their assertions pass. If the success marker for a job or seed is missing after the campaign ends, that job or seed has failed and can be resubmitted on its own. To resubmit the soak test for seed `<s>`, run `qsub -J <s>-<s> hpc/job_soak.pbs`. The job scripts use the queue `shortGPUQ`. If its name has changed, `qstat -Q` lists the current queues.

In the randomized soak test, 32 seeds with 12,010 vectors per seed were applied to the five designs. The resulting 1.92 million matrix products matched the reference model without exception. The full test suite passed for array sizes up to N = 64. The tiled run reached 256-by-256 matrices on a 16-by-16 array. Its largest product took 205,058 cycles, exactly the value of the latency formula for these sizes. On the cluster, the Fmax estimates after the place-and-route stage differed by less than 1 MHz from those obtained with the laptop toolchain. The directory `hpc/results/` holds the success markers for the soak test seeds and the synthesis job.

## Files

```
src/mm_pkg.vhd          shared types and widths
src/pe.vhd              processing element: multiply-accumulate and operand registers
src/systolic_array.vhd  N x N array, staggered row and column inputs, control FSM, accumulate mode
src/linear_mm.vhd       row engine with N multipliers, one output row per N cycles
src/naive_mm.vhd        single-multiplier baseline
src/tiled_mm.vhd        M x M product tiled onto the N x N array
src/mm_stream.vhd       byte-serial wrapper, core selected by a VHDL generic
tb/tb_*.vhd             self-checking testbench for each design
model/golden.c          reference model and test vector generator
hpc/                    toolchain setup, PBS job scripts and success markers
```
