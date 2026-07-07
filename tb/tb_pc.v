`timescale 1ns/1ps

module tb_pc;

    reg clk;
    reg rst;
    reg we_pc;
    reg [31:0] next_pc;

    wire [31:0] pc;

    pc dut (
        .clk(clk),
        .rst(rst),
        .we_pc(we_pc),
        .next_pc(next_pc),
        .pc(pc)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("tb_pc.vcd");
        $dumpvars(0,tb_pc);

        rst = 1;
        we_pc = 0;
        next_pc = 32'h4;

        #12;

        if(pc != 32'h0) begin
            $display("FAIL: reset");
            $finish;
        end

        rst = 0;
        we_pc = 1;

        next_pc = 32'h4;
        @(posedge clk);
        #1;

        if(pc != 32'h4) begin
            $display("FAIL: write pc");
            $finish;
        end

        we_pc = 0;
        next_pc = 32'h8;

        @(posedge clk);
        #1;

        if(pc != 32'h4) begin
            $display("FAIL: pc changed while we_pc=0");
            $finish;
        end

        we_pc = 1;

        @(posedge clk);
        #1;

        if(pc != 32'h8) begin
            $display("FAIL: second update");
            $finish;
        end

        rst = 1;
        #1;

        if(pc != 32'h0) begin
            $display("FAIL: reset again");
            $finish;
        end

        $display("PASS: tb_pc");
        $finish;

    end

endmodule