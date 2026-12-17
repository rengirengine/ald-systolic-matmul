# ald-systolic-matmul

This repository contains VHDL designs for  matrix multiplication og two square matrices with signed integer values. In the output-stationary systolic array version, or core, entries `C[i][j]` of the resulting matrix is computed with dedicated MAC units. Other versions serve as basis for the comparison of area and speed, one featuring a row of N multipliers and other only one multiplier. 

To accommodate larger matrices, the tiling controller `tiled_mm` divides the matrices into tiles. The wrapper, `mm_stream`, provides the cores with a byte-serial interface.

The designs are synthesized for the Lattice iCE40 HX8K FPGA. This project uses open source tools: Yosys for synthesis, nextpnr for placement and routing, and icetime for timing analysis.

## Designs

| Design/Core      | Multipliers | Latency in cycles | Time complexity | Latency when N = 4 | Fmax when N = 4 |
| ---------------- | ----------- | ----------------- | --------------- | ------------------ | --------------- |
| `systolic_array` | N²          | 3N + 1            | O(N)            | 13                 | 51.8 MHz        |
| `linear_mm`      | N           | N^2 + 2           | O(N^2)          | 18                 | 47.0 MHz        |
| `naive_mm`       | 1           | N^3 + 2           | O(N^3)          | 66                 | 46.0 MHz        |

### Input timing

Suppose we want to calculate `C[1][0]`, the entry in the second row and first column of the resulting matrix. The first product that `PE[1][0]`  computes is `A[1][0]-by-B[0][0]`. It takes one clock cycle for the value `B[0][0]` to be moved from `PE[0][0]` to `PE[1][0]`. The controller feeds `A[1][0]` into the array one cycle later than `B[0][0]`.

In general, the two inputs are moved to `PE[i][j]` as follows:

- Row `i` of `A` enters from the left after `i` cycles and travels `j` columns to the right.
- Column `j` of `B` enters from the top after `j` cycles and travels `i` rows downwards.

Thus, the first two inputs arrive after `i + j` cycles. For any `k`, the entries `A[i][k]` and `B[k][j]` arrive at the PE in the same clock cycle.

### Tiling

The tiling controller `tiled_mm` computes one output tile (ti, tj) in the accumulators while the array multiplies successive pairs of input tiles (ti, k) of A and (k, tj) of B. After the first pair, the controller sets the `accum` input to keep the array from clearing its accumulators at the start of each subsequent multiplication

The array clears its accumulators at the start of the first pass for each output tile. On subsequent passes, the controller asserts the `accum` input to prevent the accumulators from being cleared. The array then adds each new tile product to the partial sums already in the accumulators. After the last pass, the controller reads the completed output tile from the accumulators and begins the next tile.

For the product of two M-sized matrices, where M is a multiple of N, `tiled_mm` has to run for `(M/N)^3 x (3N + 2) + (M/N)^2 + 2` cycles. For example, M=8 gives `2³-by-14 + 2² + 2 = 118` clock cycles.

## Configuration

The array size `N` and the matrix size `M` are VHDL generics. You can set them on the command line. The input and accumulator widths are constants in `src/mm_pkg.vhd`.

| Setting  | Meaning                                                      |
| -------- | ------------------------------------------------------------ |
| `N`      | Number of rows and columns in the systolic array             |
| `M`      | Number of rows and columns in each matrix for tiled multiplication |
| `T`      | Number of random test cases                                  |
| `SEED`   | Seed used by the C golden model to generate random inputs    |
| `VCD`    | Set to `0` to disable waveform dumping for long simulations  |
| `DATA_W` | Width of an input element, 8 bits                            |
| `ACC_W`  | Width of a running sum, 32 bits                              |

For example, `make sim SEED=2` generates a different set of random inputs.

## Verification

All five designs have self-checking testbenches. For a given seed, the reference model in `model/golden.c` generates the input matrices and the expected products. The first five test cases cover the following inputs.

1. Zero matrices
2. The identity matrix
3. Matrices filled with 127, the largest signed 8-bit integer
4. Matrices filled with −128, the smallest signed 8-bit integer
5. A matrix filled with 127 multiplied by a matrix filled with −128

The testbenches check the measured latency against the formulas above. This check catches scheduling errors that change the latency even when the product is correct. A watchdog reports a failure if the `done` signal is not asserted within the allotted number of clock cycles. During simulation, GHDL also evaluates assertions written in the Property Specification Language (PSL) to check the behavior of the control finite-state machines.

The reference model and the testbenches exchange integer values through text files. With 8-bit inputs, the 32-bit accumulator can hold every partial sum and final result for all matrix sizes used in this project, so the comparisons are exact.

## Running the simulations

The simulations require [GHDL](https://github.com/ghdl/ghdl) with VHDL-2008 support and a C compiler. To view waveforms, you need [GTKWave](https://gtkwave.sourceforge.net/). The [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build) provides GHDL and GTKWave together with the xsynthesis tools in one package. On macOS, both programs can also be installed with `brew install ghdl gtkwave`.

```sh
make sim                 # Generate test vectors with the C model and run all five testbenches
make simx N=8 W=8 T=50    # Run 50 random cases after the corner cases with N = 8
make sim-tiled M=16 N=4  # Multiply 16-by-16 matrices on the 4-by-4 array
make wave-systolic       # Open the systolic array waveform in GTKWave
make clean
```

On success, `make sim` prints one line per design.

```text
systolic N=4 errors=0 cycles=13
naive    N=4 errors=0 cycles=66
linear   N=4 errors=0 cycles=18
tiled    N=4 M=8 errors=0 cycles=118
stream   N=4 errors=0
```

Change the seed, as in `make sim SEED=2`, to produce a new set of random test vectors. Set `VCD=0` to disable the generation of waveform files.

### MacOS

If macOS blocks the unsigned `libgcc_s.1.1.dylib` included in the Homebrew build of GHDL, use the commands below to apply an ad hoc signature. If this does not work, check the path to the library. You need to sign it again after upgrading GHDL.

```sh
B=$(dirname "$(readlink -f /opt/homebrew/bin/ghdl)")
for f in "$B"/*; do codesign --force --sign - "$f"; done
ghdl --version
```

## Synthesis and timing

The synthesis backend of GHDL translates the VHDL design into Verilog. Yosys reads the Verilog and maps the design to the logic resources of the iCE40 HX8K. The area comparison uses the resulting counts of LUT4s, flip-flops and carry cells.

For the timing comparison, designs are synthesized inside `mm_stream`. During the placement stage, nextpnr assigns logic elements to a sites on the FPGA. Following the placement and routing steps, icetime estimates Fmax from the delay along the critical path of the design.

```sh
make area N=8    
make timing N=4  
make versions
```

## Runs on the UniTN cluster

The long verification runs happen on hpc3, the PBS Pro cluster of the University of Trento. The script `hpc/setup_oss_cad.sh` installs a specific release of the OSS CAD Suite in the user's home directory in the cluster. 

In the `rsync` command, replace `<user>` with your cluster username.

```sh
# Copy the project from the laptop to the cluster
make clean
rsync -av --exclude .git ./ <user>@hpc3-login.unitn.it:adv-logic-design-project/

# Install the toolchain (about 1.5 GB) and run the testbenches
cd adv-logic-design-project
OSS_CAD_TAG=2026-07-03 bash hpc/setup_oss_cad.sh
source ~/oss-cad-suite/environment
make sim VCD=0 && make clean

# Submit the four batch scripts and check the status of the jobs
qsub hpc/job_soak.pbs    # Run the soak test as a PBS job array
qsub hpc/job_sweep.pbs   # Run five testbenches for array sizes up to N = 64
qsub hpc/job_tiled.pbs   # Test tiled multiplication with matrices up to 256 by 256
qsub hpc/job_synth.pbs   # Compare area up to N = 16. Estimate Fmax.
qstat -u $USER
```

Jobs in the PBS array copy `src`, `tb`, `model` and the Makefile into their separate scratch directories.

Upon successful completion, each job writes a marker file to `hpc/results/`. Once all jobs have finished, missing markers indicate which jobs or seeds need to be resubmitted. To rerun the soak test for seed `<s>`, use `qsub -J <s>-<s> hpc/job_soak.pbs`. The scripts target the `shortGPUQ` queue. If the queue has been renamed, run `qstat -Q` to list the available queues.

The soak test exercised each of the five designs with 12,010 test vectors per seed across 32 seeds. All 1.92 million matrix products matched the reference model. The full test suite passed for array sizes up to and including `N = 64`.

In the largest tiled test, a 16-by-16 array multiplied two 256-by-256 matrices in 205,058 clock cycles, as predicted by the latency formula. For every core, the post-route Fmax estimates obtained with the cluster and laptop toolchains differed by less than 1 MHz. Completion markers for each soak test seed and the synthesis job are available in `hpc/results/`.

## Files

```text
src/mm_pkg.vhd          Shared types and data widths
src/pe.vhd              Processing element with a multiply-accumulate unit and operand registers
src/systolic_array.vhd  N-by-N array with input delays, a control state machine and an accum input
src/linear_mm.vhd       Row of N multipliers that computes one output row every N cycles
src/naive_mm.vhd        Matrix multiplication core with a single multiplier
src/tiled_mm.vhd        Controller for multiplying M-by-M matrices on the N-by-N array
src/mm_stream.vhd       Byte-serial wrapper with a VHDL generic to select the core
tb/tb_*.vhd             Self-checking testbench for each design
model/golden.c          Reference model and test vector generator
hpc/                    Toolchain setup script, PBS job scripts and result markers
```
