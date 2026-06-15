`timescale 1ns/1ps

module tb_my_mem;

    reg         clk;
    reg         rst;
    reg         mem_we;

    reg  [31:0] a;
    reg  [31:0] wd;

    wire [31:0] rd;

    my_mem #(
        .MEM_DEPTH(256)
    ) dut (
        .clk(clk),
        .rst(rst),
        .mem_we(mem_we),
        .a(a),
        .wd(wd),
        .rd(rd)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("tb_my_mem.vcd");
        $dumpvars(0, tb_my_mem);

        rst    = 1'b1;
        mem_we = 1'b0;
        a      = 32'h00000000;
        wd     = 32'h00000000;

        #12;
        rst = 1'b0;

        mem_we = 1'b1;
        a      = 32'h00000000;
        wd     = 32'h11112222;
        @(posedge clk);
        #1;

        mem_we = 1'b0;
        a      = 32'h00000000;
        #1;

        if (rd !== 32'h11112222) begin
            $display("FAIL: read after write at address 0 failed. rd=%h", rd);
            $finish;
        end

        mem_we = 1'b1;
        a      = 32'h00000004;
        wd     = 32'h33334444;
        @(posedge clk);
        #1;

        mem_we = 1'b0;
        a      = 32'h00000004;
        #1;

        if (rd !== 32'h33334444) begin
            $display("FAIL: read after write at address 4 failed. rd=%h", rd);
            $finish;
        end

        a = 32'h00000000;
        #1;

        if (rd !== 32'h11112222) begin
            $display("FAIL: word addressing is inconsistent. rd=%h", rd);
            $finish;
        end

        $display("PASS: tb_my_mem");
        $finish;
    end

endmodule