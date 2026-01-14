//==============================================================================
// Register File
// 32 x 32-bit registers, Register 0 is hardwired to 0
//==============================================================================

module register_file (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [4:0]  read_reg1,
    input  wire [4:0]  read_reg2,
    input  wire [4:0]  write_reg,
    input  wire [31:0] write_data,
    input  wire        reg_write,
    output wire [31:0] read_data1,
    output wire [31:0] read_data2
);

    // 32 registers, each 32 bits wide
    reg [31:0] registers [0:31];
    
    integer i;

    // Asynchronous read
    assign read_data1 = (read_reg1 == 5'd0) ? 32'd0 : registers[read_reg1];
    assign read_data2 = (read_reg2 == 5'd0) ? 32'd0 : registers[read_reg2];

    // Synchronous write
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            // Reset all registers to 0
            for (i = 0; i < 32; i = i + 1) begin
                registers[i] <= 32'd0;
            end
        end else begin
            // Write to register (except $0 which is always 0)
            if (reg_write && write_reg != 5'd0) begin
                registers[write_reg] <= write_data;
            end
        end
    end

endmodule
