//==============================================================================
// MIPS Processor Testbench
// Tests all supported instructions: ADD, SUB, AND, OR, SLT, LW, SW, BEQ, J, ADDI
//==============================================================================

`timescale 1ns/1ps

module mips_tb;

    //==========================================================================
    // Signals
    //==========================================================================
    reg         clk;
    reg         rst_n;
    wire [31:0] pc_out;
    wire [31:0] alu_result_out;

    // Clock period (100MHz = 10ns period)
    localparam CLK_PERIOD = 10;

    //==========================================================================
    // DUT Instantiation
    //==========================================================================
    mips_top dut (
        .clk            (clk),
        .rst_n          (rst_n),
        .pc_out         (pc_out),
        .alu_result_out (alu_result_out)
    );

    //==========================================================================
    // Clock Generation
    //==========================================================================
    initial begin
        clk = 1'b0;
        forever #(CLK_PERIOD/2) clk = ~clk;
    end

    //==========================================================================
    // Test Stimulus
    //==========================================================================
    initial begin
        // Initialize
        $display("========================================");
        $display("MIPS Processor Testbench");
        $display("========================================");
        $display("");

        // Apply reset
        rst_n = 1'b0;
        #(CLK_PERIOD * 2);
        rst_n = 1'b1;
        $display("Time %0t: Reset released", $time);
        $display("");

        // Wait for program to execute
        // The test program has 15 instructions, plus branch skips some
        #(CLK_PERIOD * 20);

        // Display final results
        $display("========================================");
        $display("Final Register Values:");
        $display("========================================");
        display_registers();

        $display("");
        $display("========================================");
        $display("Memory Contents (first 4 words):");
        $display("========================================");
        display_memory();

        $display("");
        $display("========================================");
        $display("Test Verification:");
        $display("========================================");
        verify_results();

        $display("");
        $display("========================================");
        $display("Simulation Complete");
        $display("========================================");

        #(CLK_PERIOD * 2);
        $finish;
    end

    //==========================================================================
    // Instruction Execution Monitor
    //==========================================================================
    always @(posedge clk) begin
        if (rst_n) begin
            $display("Time %0t: PC=0x%08h, Instruction=0x%08h, ALU_Result=%0d",
                     $time, pc_out, dut.instruction, alu_result_out);
        end
    end

    //==========================================================================
    // Helper Tasks
    //==========================================================================
    
    // Display register contents
    task display_registers;
        integer i;
        begin
            for (i = 0; i < 16; i = i + 1) begin
                $display("$%02d = %0d (0x%08h)", i, 
                         dut.u_regfile.registers[i],
                         dut.u_regfile.registers[i]);
            end
        end
    endtask

    // Display memory contents
    task display_memory;
        integer i;
        begin
            for (i = 0; i < 4; i = i + 1) begin
                $display("mem[%0d] = %0d (0x%08h)", i,
                         dut.u_dmem.memory[i],
                         dut.u_dmem.memory[i]);
            end
        end
    endtask

    // Verify expected results
    task verify_results;
        reg [31:0] reg_val;
        reg [31:0] mem_val;
        integer errors;
        begin
            errors = 0;

            // Check $1 = 10 (addi $1, $0, 10)
            reg_val = dut.u_regfile.registers[1];
            if (reg_val !== 32'd10) begin
                $display("FAIL: $1 expected 10, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $1 = 10 (ADDI test)");
            end

            // Check $2 = 20 (addi $2, $0, 20)
            reg_val = dut.u_regfile.registers[2];
            if (reg_val !== 32'd20) begin
                $display("FAIL: $2 expected 20, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $2 = 20 (ADDI test)");
            end

            // Check $3 = 30 (add $3, $1, $2)
            reg_val = dut.u_regfile.registers[3];
            if (reg_val !== 32'd30) begin
                $display("FAIL: $3 expected 30, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $3 = 30 (ADD test)");
            end

            // Check $4 = 10 (sub $4, $2, $1)
            reg_val = dut.u_regfile.registers[4];
            if (reg_val !== 32'd10) begin
                $display("FAIL: $4 expected 10, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $4 = 10 (SUB test)");
            end

            // Check $5 = 0 (and $5, $1, $2) - 10 & 20 = 01010 & 10100 = 0
            reg_val = dut.u_regfile.registers[5];
            if (reg_val !== 32'd0) begin
                $display("FAIL: $5 expected 0, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $5 = 0 (AND test: 10 & 20)");
            end

            // Check $6 = 30 (or $6, $1, $2) - 10 | 20 = 01010 | 10100 = 11110 = 30
            reg_val = dut.u_regfile.registers[6];
            if (reg_val !== 32'd30) begin
                $display("FAIL: $6 expected 30, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $6 = 30 (OR test: 10 | 20)");
            end

            // Check $7 = 1 (slt $7, $1, $2) - 10 < 20 = 1
            reg_val = dut.u_regfile.registers[7];
            if (reg_val !== 32'd1) begin
                $display("FAIL: $7 expected 1, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $7 = 1 (SLT test: 10 < 20)");
            end

            // Check mem[0] = 30 (sw $3, 0($0))
            mem_val = dut.u_dmem.memory[0];
            if (mem_val !== 32'd30) begin
                $display("FAIL: mem[0] expected 30, got %0d", mem_val);
                errors = errors + 1;
            end else begin
                $display("PASS: mem[0] = 30 (SW test)");
            end

            // Check $8 = 30 (lw $8, 0($0))
            reg_val = dut.u_regfile.registers[8];
            if (reg_val !== 32'd30) begin
                $display("FAIL: $8 expected 30, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $8 = 30 (LW test)");
            end

            // Check $10 != 999 and != 888 (BEQ should skip these)
            reg_val = dut.u_regfile.registers[10];
            if (reg_val == 32'd999 || reg_val == 32'd888) begin
                $display("FAIL: $10 = %0d (BEQ failed to branch)", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $10 != 999/888 (BEQ test - branch taken)");
            end

            // Check $11 = 100 (branch target reached)
            reg_val = dut.u_regfile.registers[11];
            if (reg_val !== 32'd100) begin
                $display("FAIL: $11 expected 100, got %0d", reg_val);
                errors = errors + 1;
            end else begin
                $display("PASS: $11 = 100 (Branch target reached)");
            end

            $display("");
            if (errors == 0) begin
                $display("*** ALL TESTS PASSED ***");
            end else begin
                $display("*** %0d TEST(S) FAILED ***", errors);
            end
        end
    endtask

    //==========================================================================
    // Waveform Dump (for viewing in GTKWave or other viewers)
    //==========================================================================
    initial begin
        $dumpfile("mips_tb.vcd");
        $dumpvars(0, mips_tb);
    end

endmodule
