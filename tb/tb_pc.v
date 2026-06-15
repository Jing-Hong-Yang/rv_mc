`timescale 1ns/1ps

module tb_pc;
    reg clk;
    reg rst;
    reg [31:0] next_pc;
    wire [31:0] pc;

    pc dut (
        .clk(clk),
        .rst(rst),
        .next_pc(next_pc),
        .pc(pc)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("tb_pc.vcd");
        $dumpvars(0, tb_pc);

        rst = 1'b1;
        next_pc = 32'h00000004;

        #12;
        if (pc !== 32'h00000000) begin 
            $display("fail", pc);
            $finish;
        end

        rst = 1'b0;
        next_pc = 32'h00000004;
        #10;
        if (pc !== 32'h00000004) begin 
            $display("fail", pc);
            $finish;
        end

        next_pc = 32'h00000008;
        #2;
        if (pc !== 32'h00000004) begin
            $display("fail", pc);
            $finish;
        end

        #8;
        if (pc !== 32'h00000008) begin
            $display("fail", pc);
            $finish;
        end

        rst = 1'b1;
        #10;
        if (pc !== 32'h00000000)begin
            $display("fail", pc);
            $finish;
        end

        $display("pass");
        $finish;
    end

endmodule