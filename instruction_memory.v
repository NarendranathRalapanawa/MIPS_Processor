//==============================================================================
// Instruction Memory
// ROM-like memory containing the program instructions
// Word-addressed (divide byte address by 4)
//==============================================================================

module instruction_memory (
    input  wire [31:0] addr,
    output reg  [31:0] instruction
);

    // Instruction memory (256 words = 1KB)
    reg [31:0] memory [0:255];

    // Word address (byte address / 4)
    wire [7:0] word_addr = addr[9:2];

    // Asynchronous read
    always @(*) begin
        instruction = memory[word_addr];
    end

    // Loop variable declared at module level for Verilog-2001 compatibility
    integer i;

    // Initialize with test program
    // This program tests various instructions
    initial begin
        // Initialize all memory to NOP (0x00000000)
        for (i = 0; i < 256; i = i + 1) begin
            memory[i] = 32'h00000000;
        end

        //======================================================================
        // Test Program
        //======================================================================
        // Instruction format reminders:
        // R-type: opcode(6) | rs(5) | rt(5) | rd(5) | shamt(5) | funct(6)
        // I-type: opcode(6) | rs(5) | rt(5) | immediate(16)
        // J-type: opcode(6) | address(26)

        // Address 0x00: addi $1, $0, 10    # $1 = 10
        // opcode=001000, rs=00000, rt=00001, imm=0000000000001010
        memory[0] = 32'b001000_00000_00001_0000000000001010;

        // Address 0x04: addi $2, $0, 20    # $2 = 20
        memory[1] = 32'b001000_00000_00010_0000000000010100;

        // Address 0x08: add $3, $1, $2     # $3 = $1 + $2 = 30
        // opcode=000000, rs=00001, rt=00010, rd=00011, shamt=00000, funct=100000
        memory[2] = 32'b000000_00001_00010_00011_00000_100000;

        // Address 0x0C: sub $4, $2, $1     # $4 = $2 - $1 = 10
        // funct=100010
        memory[3] = 32'b000000_00010_00001_00100_00000_100010;

        // Address 0x10: and $5, $1, $2     # $5 = $1 & $2
        // funct=100100
        memory[4] = 32'b000000_00001_00010_00101_00000_100100;

        // Address 0x14: or $6, $1, $2      # $6 = $1 | $2
        // funct=100101
        memory[5] = 32'b000000_00001_00010_00110_00000_100101;

        // Address 0x18: slt $7, $1, $2     # $7 = ($1 < $2) ? 1 : 0 = 1
        // funct=101010
        memory[6] = 32'b000000_00001_00010_00111_00000_101010;

        // Address 0x1C: sw $3, 0($0)       # mem[0] = $3 = 30
        // opcode=101011
        memory[7] = 32'b101011_00000_00011_0000000000000000;

        // Address 0x20: lw $8, 0($0)       # $8 = mem[0] = 30
        // opcode=100011
        memory[8] = 32'b100011_00000_01000_0000000000000000;

        // Address 0x24: addi $9, $0, 30    # $9 = 30 (for comparison)
        memory[9] = 32'b001000_00000_01001_0000000000011110;

        // Address 0x28: beq $8, $9, 2      # if ($8 == $9) jump to PC+4+8 = 0x34
        // opcode=000100, offset=2 (words)
        memory[10] = 32'b000100_01000_01001_0000000000000010;

        // Address 0x2C: addi $10, $0, 999  # $10 = 999 (should be skipped)
        memory[11] = 32'b001000_00000_01010_0000001111100111;

        // Address 0x30: addi $10, $0, 888  # $10 = 888 (should be skipped)
        memory[12] = 32'b001000_00000_01010_0000001101111000;

        // Address 0x34: addi $11, $0, 100  # $11 = 100 (branch target)
        memory[13] = 32'b001000_00000_01011_0000000001100100;

        // Address 0x38: j 0               # Jump to address 0 (infinite loop)
        // opcode=000010, address=15 (word address for 0x3C = NOP)
        memory[14] = 32'b000010_00000000000000000000001111;

        // Address 0x3C: NOP (loop target - just stops here)
        memory[15] = 32'h00000000;
    end

endmodule
