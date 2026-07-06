N    ?= 4
M    ?= $(shell expr 2 \* $(N))
W    ?= 8
T    ?= 20
SEED ?= 1

GHDL   ?= ghdl
STD    := --std=08 -fpsl

# waveforms on by default, VCD=0 for long campaigns (soak, cluster jobs)
VCD ?= 1
vcd  = $(if $(filter 1,$(VCD)),--vcd=$(1).vcd)

# icetime bundled with oss-cad-suite finds its own chipdb, homebrew's does not
CHIPDB    ?= /opt/homebrew/share/icestorm/chipdb/chipdb-8k.txt
CHIPDBFLAG = $(if $(wildcard $(CHIPDB)),-C $(CHIPDB))

SRC := src/mm_pkg.vhd src/pe.vhd src/systolic_array.vhd src/naive_mm.vhd src/linear_mm.vhd src/tiled_mm.vhd src/mm_stream.vhd
TB  := tb/tb_systolic.vhd tb/tb_naive.vhd tb/tb_linear.vhd tb/tb_tiled.vhd tb/tb_stream.vhd

.PHONY: all sim sim-systolic sim-naive sim-linear sim-tiled sim-stream soak versions golden golden-tiled analyze area timing figs report slides wave-systolic wave-naive clean

all: sim

golden:
	cc -O2 -std=c99 -o golden model/golden.c
	./golden $(N) $(W) $(T) $(SEED)

golden-tiled:
	cc -O2 -std=c99 -o golden model/golden.c
	./golden $(M) $(W) $(T) $(SEED) tiled_

analyze:
	$(GHDL) -a $(STD) $(SRC) $(TB)

sim-systolic: golden analyze
	$(GHDL) -e $(STD) tb_systolic
	$(GHDL) -r $(STD) tb_systolic -gN=$(N) $(call vcd,systolic)

sim-naive: golden analyze
	$(GHDL) -e $(STD) tb_naive
	$(GHDL) -r $(STD) tb_naive -gN=$(N) $(call vcd,naive)

sim-linear: golden analyze
	$(GHDL) -e $(STD) tb_linear
	$(GHDL) -r $(STD) tb_linear -gN=$(N) $(call vcd,linear)

sim-tiled: golden-tiled analyze
	$(GHDL) -e $(STD) tb_tiled
	$(GHDL) -r $(STD) tb_tiled -gN=$(N) -gM=$(M) $(call vcd,tiled)

sim-stream: golden analyze
	$(GHDL) -e $(STD) tb_stream
	$(GHDL) -r $(STD) tb_stream -gN=$(N) $(call vcd,stream)

sim: sim-systolic sim-naive sim-linear sim-tiled sim-stream

# long random campaign, waveforms off; sweep SEED for independent vectors
soak:
	$(MAKE) sim VCD=0 N=$(N) M=$(M) T=$(T) SEED=$(SEED)

# record the exact tool versions behind any set of numbers
versions:
	@$(GHDL) --version | head -1
	@yosys -V 2>/dev/null || true
	@nextpnr-ice40 --version 2>&1 | head -1 || true
	@cc --version | head -1

# area numbers via the board-free GHDL->Yosys flow (needs yosys)
area: analyze
	@mkdir -p syn
	@for top in systolic_array naive_mm linear_mm; do \
	  $(GHDL) synth $(STD) --no-formal --out=verilog -gN=$(N) $$top > syn/$$top.v 2>/dev/null; \
	  printf "== %s  N=%s ==\n" $$top $(N); \
	  yosys -p "read_verilog syn/$$top.v; synth_ice40; stat" 2>/dev/null \
	    | grep -E "SB_LUT4|SB_DFFE|SB_DFFESR|SB_CARRY" | tail -4; \
	done

# real place-and-route timing on an iCE40 hx8k (needs nextpnr-ice40 + icetime)
timing: analyze
	@mkdir -p syn
	@for core in systolic naive linear; do \
	  $(GHDL) synth $(STD) --no-formal --out=verilog -gN=$(N) -gCORE=$$core mm_stream > syn/stream_$$core.v 2>/dev/null; \
	  yosys -q -p "read_verilog syn/stream_$$core.v; synth_ice40 -json syn/stream_$$core.json" 2>/dev/null; \
	  nextpnr-ice40 -q --hx8k --package ct256 --json syn/stream_$$core.json --asc syn/stream_$$core.asc --pcf-allow-unconstrained; \
	  printf "== mm_stream CORE=%s N=%s ==\n" $$core $(N); \
	  icetime $(CHIPDBFLAG) -d hx8k syn/stream_$$core.asc 2>/dev/null | grep "Timing estimate"; \
	done

figs:
	python3 docs/make_figs.py
	python3 docs/make_diagrams.py

report:
	cd docs && tectonic report.tex

slides:
	cd docs && tectonic slides.tex

wave-systolic:
	gtkwave systolic.vcd

wave-naive:
	gtkwave naive.vcd

clean:
	-$(GHDL) --remove $(STD) 2>/dev/null
	rm -f golden input.txt expected.txt tiled_input.txt tiled_expected.txt
	rm -f *.vcd *.o e~*.o tb_systolic tb_naive tb_linear tb_tiled tb_stream
	rm -f docs/*.aux docs/*.log docs/*.out docs/*.toc
	rm -rf syn