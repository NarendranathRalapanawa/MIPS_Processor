//==============================================================================
// Data Memory
// RAM for load (lw) and store (sw) instructions
// Word-addressed (divide byte address by 4)
//==============================================================================

module data_memory (
    input  wire        clk,
    input  wire        mem_write,
    input  wire        mem_read,
    input  wire [31:0] addr,
    input  wire [31:0] write_data,
    output reg  [31:0] read_data
);

    // Data memory (256 words = 1KB)
    reg [31:0] memory [0:255];

    // Word address (byte address / 4)
    wire [7:0] word_addr = addr[9:2];
    
    integer i;

    // Initialize memory to 0
    initial begin
        for (i = 0; i < 256; i = i + 1) begin
            memory[i] = 32'd0;
        end
    end

    // Synchronous write
    always @(posedge clk) begin
        if (mem_write) begin
            memory[word_addr] <= write_data;
        end
    end

    // Asynchronous read
    always @(*) begin
        if (mem_read) begin
            read_data = memory[word_addr];
        end else begin
            read_data = 32'd0;
        end
    end

endmodule
