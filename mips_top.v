//==============================================================================
// Simple Single-Cycle MIPS Processor
// Supports: ADD, SUB, AND, OR, SLT, LW, SW, BEQ, J
//==============================================================================

module mips_top (
    input  wire        clk,
    input  wire        rst_n,
    output wire [31:0] pc_out,
    output wire [31:0] alu_result_out
);

    // Internal signals
    wire [31:0] pc, pc_next, pc_plus4, pc_branch, pc_jump;
    wire [31:0] instruction;
    wire [31:0] read_data1, read_data2, write_data;
    wire [31:0] alu_src_b, alu_result;
    wire [31:0] mem_read_data;
    wire [31:0] sign_extended;
    wire [31:0] branch_offset;
    wire [4:0]  write_reg;
    wire        zero_flag;
    
    // Control signals
    wire        reg_dst, jump, branch, mem_read, mem_to_reg;
    wire        mem_write, alu_src, reg_write;
    wire [2:0]  alu_op;

    // Instruction fields
    wire [5:0]  opcode    = instruction[31:26];
    wire [4:0]  rs        = instruction[25:21];
    wire [4:0]  rt        = instruction[20:16];
    wire [4:0]  rd        = instruction[15:11];
    wire [5:0]  funct     = instruction[5:0];
    wire [15:0] immediate = instruction[15:0];
    wire [25:0] jump_addr = instruction[25:0];

    //==========================================================================
    // Program Counter
    //==========================================================================
    program_counter u_pc (
        .clk     (clk),
        .rst_n   (rst_n),
        .pc_next (pc_next),
        .pc      (pc)
    );

    assign pc_plus4 = pc + 32'd4;
    assign branch_offset = sign_extended << 2;
    assign pc_branch = pc_plus4 + branch_offset;
    assign pc_jump = {pc_plus4[31:28], jump_addr, 2'b00};
    
    // PC MUX: Select between PC+4, branch target, or jump target
    assign pc_next = jump ? pc_jump :
                     (branch & zero_flag) ? pc_branch :
                     pc_plus4;

    //==========================================================================
    // Instruction Memory
    //==========================================================================
    instruction_memory u_imem (
        .addr        (pc),
        .instruction (instruction)
    );

    //==========================================================================
    // Control Unit
    //==========================================================================
    control_unit u_control (
        .opcode     (opcode),
        .funct      (funct),
        .reg_dst    (reg_dst),
        .jump       (jump),
        .branch     (branch),
        .mem_read   (mem_read),
        .mem_to_reg (mem_to_reg),
        .alu_op     (alu_op),
        .mem_write  (mem_write),
        .alu_src    (alu_src),
        .reg_write  (reg_write)
    );

    //==========================================================================
    // Register File
    //==========================================================================
    // Select destination register: rd for R-type, rt for I-type
    assign write_reg = reg_dst ? rd : rt;
    
    // Select write data: ALU result or memory data
    assign write_data = mem_to_reg ? mem_read_data : alu_result;

    register_file u_regfile (
        .clk        (clk),
        .rst_n      (rst_n),
        .read_reg1  (rs),
        .read_reg2  (rt),
        .write_reg  (write_reg),
        .write_data (write_data),
        .reg_write  (reg_write),
        .read_data1 (read_data1),
        .read_data2 (read_data2)
    );

    //==========================================================================
    // Sign Extension
    //==========================================================================
    assign sign_extended = {{16{immediate[15]}}, immediate};

    //==========================================================================
    // ALU
    //==========================================================================
    assign alu_src_b = alu_src ? sign_extended : read_data2;

    alu u_alu (
        .a      (read_data1),
        .b      (alu_src_b),
        .alu_op (alu_op),
        .result (alu_result),
        .zero   (zero_flag)
    );

    //==========================================================================
    // Data Memory
    //==========================================================================
    data_memory u_dmem (
        .clk        (clk),
        .mem_write  (mem_write),
        .mem_read   (mem_read),
        .addr       (alu_result),
        .write_data (read_data2),
        .read_data  (mem_read_data)
    );

    // Debug outputs
    assign pc_out = pc;
    assign alu_result_out = alu_result;

endmodule
