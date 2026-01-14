# Simple Single-Cycle MIPS Processor

A simple 32-bit MIPS processor implemented in Verilog, suitable for educational purposes.

## Architecture Overview

This is a **single-cycle** processor where each instruction executes in exactly one clock cycle.

```
┌─────────────────────────────────────────────────────────────────────┐
│                         MIPS Processor                               │
│                                                                      │
│  ┌────────┐    ┌──────────────┐    ┌─────────────┐                 │
│  │   PC   │───►│  Instruction │───►│   Control   │                 │
│  │        │    │    Memory    │    │    Unit     │                 │
│  └────────┘    └──────────────┘    └─────────────┘                 │
│       │                │                   │                        │
│       │                ▼                   │                        │
│       │        ┌──────────────┐            │                        │
│       │        │   Register   │◄───────────┘                        │
│       │        │     File     │                                     │
│       │        └──────────────┘                                     │
│       │                │                                            │
│       │                ▼                                            │
│       │          ┌─────────┐                                        │
│       │          │   ALU   │                                        │
│       │          └─────────┘                                        │
│       │                │                                            │
│       │                ▼                                            │
│       │        ┌──────────────┐                                     │
│       │        │    Data      │                                     │
│       │        │   Memory     │                                     │
│       │        └──────────────┘                                     │
│       │                                                             │
│       └─────────────────────────────────────────────────────────────│
└─────────────────────────────────────────────────────────────────────┘
```

## Supported Instructions

| Type   | Instruction | Opcode   | Function | Description                    |
|--------|-------------|----------|----------|--------------------------------|
| R-type | ADD         | 000000   | 100000   | rd = rs + rt                   |
| R-type | SUB         | 000000   | 100010   | rd = rs - rt                   |
| R-type | AND         | 000000   | 100100   | rd = rs & rt                   |
| R-type | OR          | 000000   | 100101   | rd = rs \| rt                  |
| R-type | SLT         | 000000   | 101010   | rd = (rs < rt) ? 1 : 0         |
| I-type | ADDI        | 001000   | -        | rt = rs + sign_ext(imm)        |
| I-type | LW          | 100011   | -        | rt = mem[rs + sign_ext(imm)]   |
| I-type | SW          | 101011   | -        | mem[rs + sign_ext(imm)] = rt   |
| I-type | BEQ         | 000100   | -        | if (rs == rt) PC += offset     |
| J-type | J           | 000010   | -        | PC = jump_address              |

## File Structure

```
mips_processor/
├── mips_top.v           # Top-level module integrating all components
├── program_counter.v    # Program counter register
├── control_unit.v       # Instruction decoder and control signal generator
├── register_file.v      # 32 x 32-bit register file
├── alu.v                # Arithmetic Logic Unit
├── instruction_memory.v # ROM containing the program (with test program)
├── data_memory.v        # RAM for load/store operations
├── mips_tb.v            # Testbench with verification
├── Makefile             # Build automation
└── README.md            # This file
```

## Running the Simulation

### Using Icarus Verilog (recommended)

```bash
# Install Icarus Verilog (if not installed)
# Ubuntu/Debian: sudo apt install iverilog gtkwave
# macOS: brew install icarus-verilog gtkwave

# Compile and run simulation
make sim

# View waveforms (requires GTKWave)
make wave

# Clean build artifacts
make clean
```

### Manual compilation

```bash
# Compile
iverilog -o mips_sim mips_tb.v program_counter.v control_unit.v \
         register_file.v alu.v instruction_memory.v data_memory.v mips_top.v

# Run
vvp mips_sim

# View waveforms
gtkwave mips_tb.vcd
```

## Test Program

The instruction memory comes pre-loaded with a test program that exercises all supported instructions:

```asm
# Initialize registers
addi $1, $0, 10      # $1 = 10
addi $2, $0, 20      # $2 = 20

# Test arithmetic
add  $3, $1, $2      # $3 = 30 (10 + 20)
sub  $4, $2, $1      # $4 = 10 (20 - 10)

# Test logical
and  $5, $1, $2      # $5 = 0  (01010 & 10100)
or   $6, $1, $2      # $6 = 30 (01010 | 10100)
slt  $7, $1, $2      # $7 = 1  (10 < 20)

# Test memory
sw   $3, 0($0)       # mem[0] = 30
lw   $8, 0($0)       # $8 = mem[0] = 30

# Test branch
addi $9, $0, 30      # $9 = 30
beq  $8, $9, 2       # Branch if $8 == $9 (skip next 2 instructions)
addi $10, $0, 999    # Skipped
addi $10, $0, 888    # Skipped
addi $11, $0, 100    # $11 = 100 (branch target)

# Test jump
j    end             # Jump to end
```

## Expected Results

After running the simulation, the register values should be:

| Register | Value | Description           |
|----------|-------|-----------------------|
| $0       | 0     | Hardwired zero        |
| $1       | 10    | ADDI result           |
| $2       | 20    | ADDI result           |
| $3       | 30    | ADD result (10 + 20)  |
| $4       | 10    | SUB result (20 - 10)  |
| $5       | 0     | AND result            |
| $6       | 30    | OR result             |
| $7       | 1     | SLT result (10 < 20)  |
| $8       | 30    | LW result from mem[0] |
| $9       | 30    | ADDI for comparison   |
| $10      | 0     | Skipped by BEQ        |
| $11      | 100   | Branch target reached |

Memory: mem[0] = 30 (from SW instruction)

## Customizing the Program

To load your own program, modify the `initial` block in `instruction_memory.v`:

```verilog
// Example: Load immediate value into $1
// addi $1, $0, 42
// opcode=001000, rs=00000, rt=00001, imm=0000000000101010
memory[0] = 32'b001000_00000_00001_0000000000101010;
```

## Limitations

This is a simplified educational processor with the following limitations:
- No pipeline (single-cycle only)
- No hazard detection
- No interrupts or exceptions
- Limited instruction set
- Small memory (256 words each for instruction and data)
- No cache

## License

This code is provided for educational purposes.
