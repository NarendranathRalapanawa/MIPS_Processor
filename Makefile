#===============================================================================
# Makefile for Simple MIPS Processor
#===============================================================================

# Verilog source files
SRCS = program_counter.v \
       control_unit.v \
       register_file.v \
       alu.v \
       instruction_memory.v \
       data_memory.v \
       mips_top.v

# Testbench
TB = mips_tb.v

# Simulator (using Icarus Verilog)
IVERILOG = iverilog
VVP = vvp
GTKWAVE = gtkwave

# Output files
SIM_OUT = mips_sim
VCD_FILE = mips_tb.vcd

#-------------------------------------------------------------------------------
# Targets
#-------------------------------------------------------------------------------

.PHONY: all sim wave clean help

# Default target
all: sim

# Compile and run simulation
sim: $(SRCS) $(TB)
	@echo "=========================================="
	@echo "Compiling MIPS Processor..."
	@echo "=========================================="
	$(IVERILOG) -o $(SIM_OUT) $(TB) $(SRCS)
	@echo ""
	@echo "=========================================="
	@echo "Running Simulation..."
	@echo "=========================================="
	$(VVP) $(SIM_OUT)

# View waveforms
wave: $(VCD_FILE)
	$(GTKWAVE) $(VCD_FILE) &

# Clean build artifacts
clean:
	rm -f $(SIM_OUT) $(VCD_FILE)
	@echo "Cleaned build artifacts"

# Help
help:
	@echo "MIPS Processor Makefile"
	@echo ""
	@echo "Targets:"
	@echo "  make sim   - Compile and run simulation (default)"
	@echo "  make wave  - Open waveform viewer (requires GTKWave)"
	@echo "  make clean - Remove build artifacts"
	@echo "  make help  - Show this help message"
	@echo ""
	@echo "Supported Instructions:"
	@echo "  R-type: ADD, SUB, AND, OR, SLT"
	@echo "  I-type: ADDI, LW, SW, BEQ"
	@echo "  J-type: J"
