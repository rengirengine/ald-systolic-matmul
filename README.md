# Designing a Matrix-Multiplication Hardware Accelerator with VHDL

Parametric **N×N output-stationary systolic array** that computes 'C = A·B' for signed fixed-point matrices, using a sequential single-MAC baseline for comparison. Everything operates in-simulation.

Course: **Advanced Logic Design**

## What this demonstrates
- **Datapath and Control**: a grid of MAC processing elements and an FSM controller.
- **Parallelism & Pipelining**: Systolic array, which covers pipelining, retiming, and structural parallelism).- **Trade-off between area and speed**: Systolic ('~3N' cycles, 'N²' multipliers) vs. Naive ('~N³' cycles, '1' multiplier).
- **Verification methodology**: self-checking testbench against a C golden model over several random cases..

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
make sim                 # generate vectors, run both testbenches (self-checking)
make sim N=8 W=8 T=50    # bigger array / more random tests
make wave-systolic       # inspect the dataflow in GTKWave
make clean
```
A passing run prints, for each design:
```
=== SYSTOLIC  N=4  tests=20  errors=0  cycles/matmul=...
=== NAIVE     N=4  tests=20  errors=0  cycles/matmul=...
```
Use those `cycles/matmul` numbers (sweep `N`) for the speed comparison of the
report.

## Files
```
src/mm_pkg.vhd          shared types and clog2
src/pe.vhd              processing element (MAC + pass-through registers)
src/systolic_array.vhd  NxN array, skewed feeding, FSM
src/naive_mm.vhd        sequential single-MAC baseline
tb/tb_systolic.vhd      self-checking testbench (systolic)
tb/tb_naive.vhd         self-checking testbench (baseline)
model/golden.c          reference model, random test-vector generator
docs/make_figs.py       regenerates the report figures
docs/fig_*.png          report figures
```

## Parameters
| Name     | Where                                       | Default |
|----------|---------------------------------------------|---------|
| `N`      | generic on the top entities (array size)    | 4       |
| `DATA_W` | constant in `src/mm_pkg.vhd` (input width)  | 8       |
| `ACC_W`  | constant in `src/mm_pkg.vhd` (accumulator)  | 32      |

Sweep the size with `make sim N=8`. `DATA_W`/`ACC_W` are fixed in the package. A 32-bit accumulator can't overflowswith `DATA_W=8` for any
possible `N`, so the text-file exchange with the testbench remains exact.

## How it works
Row `i` of `A` enters the left edge, while column `j` of `B` enters the top edge. Each PE multiplies its operands and forwards them (1 register per hop) to its right and down neighbors. To ensure that 'A[i][k]' and 'B[k][j]' intersect at PE `(i,j)`on the same cycle, the controller skews the edge inputs by indexing the stored matrices with `cnt-i`. After `~3N` cycles, each accumulator reach a final `C[i][j]`.

## Synthesis
No need for a board or even Vivado. GHDL's synth backend emits VHDL that plain Yosys
reads.
```sh
brew install yosys
make area          # LUT4 / FF / CARRY for both designs at N
make area N=8
make figs          # regenerate report figures (needs python3 + matplotlib)
```
`ghdl synth --out=verilog <top> | yosys -p "read_verilog; synth_ice40; stat"`.
The numbers and plots in [docs/report.tex](docs/report.tex) were produced accordingly.

by Burak Can Arikan
