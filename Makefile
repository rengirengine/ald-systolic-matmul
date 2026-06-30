N    ?= 4
W    ?= 8
T    ?= 20
SEED ?= 1

GHDL ?= ghdl
STD  := --std=08

SRC := src/mm_pkg.vhd src/pe.vhd src/systolic_array.vhd src/naive_mm.vhd
TB  := tb/tb_systolic.vhd tb/tb_naive.vhd

.PHONY: all sim sim-systolic sim-naive golden analyze area figs report wave-systolic wave-naive clean

all: sim

golden:
	cc -O2 -std=c99 -o golden model/golden.c
	./golden $(N) $(W) $(T) $(SEED)

analyze:
	$(GHDL) -a $(STD) $(SRC) $(TB)

sim-systolic: golden analyze
	$(GHDL) -e $(STD) tb_systolic
	$(GHDL) -r $(STD) tb_systolic -gN=$(N) --vcd=systolic.vcd

sim-naive: golden analyze
	$(GHDL) -e $(STD) tb_naive
	$(GHDL) -r $(STD) tb_naive -gN=$(N) --vcd=naive.vcd

sim: sim-systolic sim-naive

# area numbers via the board-free GHDL->Yosys flow (needs yosys)
area: analyze
	@mkdir -p syn
	@for top in systolic_array naive_mm; do \
	  $(GHDL) synth $(STD) --out=verilog -gN=$(N) $$top > syn/$$top.v 2>/dev/null; \
	  printf "== %s  N=%s ==\n" $$top $(N); \
	  yosys -p "read_verilog syn/$$top.v; synth_ice40; stat" 2>/dev/null \
	    | grep -E "SB_LUT4|SB_DFFE|SB_DFFESR|SB_CARRY" | tail -4; \
	done

figs:
	python3 docs/make_figs.py
	python3 docs/make_diagrams.py

wave-systolic:
	gtkwave systolic.vcd

wave-naive:
	gtkwave naive.vcd

clean:
	-$(GHDL) --remove $(STD) 2>/dev/null
	rm -f golden input.txt expected.txt *.vcd *.o e~*.o tb_systolic tb_naive
	rm -f docs/*.aux docs/*.log docs/*.out docs/*.toc
	rm -rf syn