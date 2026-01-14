//==============================================================================
// Control Unit
// Generates control signals based on opcode and function code
//==============================================================================

module control_unit (
    input  wire [5:0] opcode,
    input  wire [5:0] funct,
    output reg        reg_dst,
    output reg        jump,
    output reg        branch,
    output reg        mem_read,
    output reg        mem_to_reg,
    output reg  [2:0] alu_op,
    output reg        mem_write,
    output reg        alu_src,
    output reg        reg_write
);

    // Opcode definitions
    localparam OP_RTYPE = 6'b000000;  // R-type instructions
    localparam OP_LW    = 6'b100011;  // Load word
    localparam OP_SW    = 6'b101011;  // Store word
    localparam OP_BEQ   = 6'b000100;  // Branch if equal
    localparam OP_ADDI  = 6'b001000;  // Add immediate
    localparam OP_J     = 6'b000010;  // Jump

    // ALU operation codes
    localparam ALU_ADD  = 3'b000;
    localparam ALU_SUB  = 3'b001;
    localparam ALU_AND  = 3'b010;
    localparam ALU_OR   = 3'b011;
    localparam ALU_SLT  = 3'b100;

    // Function codes for R-type
    localparam FUNCT_ADD = 6'b100000;
    localparam FUNCT_SUB = 6'b100010;
    localparam FUNCT_AND = 6'b100100;
    localparam FUNCT_OR  = 6'b100101;
    localparam FUNCT_SLT = 6'b101010;

    // Main control logic
    always @(*) begin
        // Default values
        reg_dst    = 1'b0;
        jump       = 1'b0;
        branch     = 1'b0;
        mem_read   = 1'b0;
        mem_to_reg = 1'b0;
        alu_op     = ALU_ADD;
        mem_write  = 1'b0;
        alu_src    = 1'b0;
        reg_write  = 1'b0;

        case (opcode)
            OP_RTYPE: begin
                reg_dst   = 1'b1;      // Write to rd
                reg_write = 1'b1;      // Enable register write
                
                // Decode function field for ALU operation
                case (funct)
                    FUNCT_ADD: alu_op = ALU_ADD;
                    FUNCT_SUB: alu_op = ALU_SUB;
                    FUNCT_AND: alu_op = ALU_AND;
                    FUNCT_OR:  alu_op = ALU_OR;
                    FUNCT_SLT: alu_op = ALU_SLT;
                    default:   alu_op = ALU_ADD;
                endcase
            end

            OP_LW: begin
                alu_src    = 1'b1;     // Use immediate
                mem_to_reg = 1'b1;     // Write memory data to register
                reg_write  = 1'b1;     // Enable register write
                mem_read   = 1'b1;     // Enable memory read
                alu_op     = ALU_ADD;  // Add base + offset
            end

            OP_SW: begin
                alu_src   = 1'b1;      // Use immediate
                mem_write = 1'b1;      // Enable memory write
                alu_op    = ALU_ADD;   // Add base + offset
            end

            OP_BEQ: begin
                branch = 1'b1;         // Enable branch
                alu_op = ALU_SUB;      // Subtract to compare
            end

            OP_ADDI: begin
                alu_src   = 1'b1;      // Use immediate
                reg_write = 1'b1;      // Enable register write
                alu_op    = ALU_ADD;   // Add
            end

            OP_J: begin
                jump = 1'b1;           // Jump instruction
            end

            default: begin
                // NOP - all control signals remain at default
            end
        endcase
    end

endmodule
