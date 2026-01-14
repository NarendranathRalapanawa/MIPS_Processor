//==============================================================================
// Program Counter
// Simple register that holds the current instruction address
//==============================================================================

module program_counter (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [31:0] pc_next,
    output reg  [31:0] pc
);

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pc <= 32'h00000000;  // Reset to address 0
        end else begin
            pc <= pc_next;
        end
    end

endmodule
