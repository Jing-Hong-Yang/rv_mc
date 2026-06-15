`timescale 1ns/1ps

module tb_my_reg;

    reg         clk;
    reg         rst;
    reg         rf_we;

    reg  [4:0]  a1;
    reg  [4:0]  a2;
    reg  [4:0]  a3;

    reg  [31:0] wd;

    wire [31:0] rd1;
    wire [31:0] rd2;

    my_reg dut (
        .clk(clk),
        .rst(rst),
        .rf_we(rf_we),
        .a1(a1),
        .a2(a2),
        .a3(a3),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    initial begin
        clk = 1'b0;
        forever #5 clk = ~clk;
    end

    initial begin
        $dumpfile("tb_my_reg.vcd");
        $dumpvars(0, tb_my_reg);

        rst   = 1'b1;
        rf_we = 1'b0;
        a1    = 5'd0;
        a2    = 5'd0;
        a3    = 5'd0;
        wd    = 32'b0;

        #12;
        rst = 1'b0;

        a1 = 5'd0;
        a2 = 5'd1;
        #1;

        if (rd1 !== 32'h00000000) begin
            $display("FAIL: x0 read is not zero. rd1=%h", rd1);
            $finish;
        end

        rf_we = 1'b1;
        a3    = 5'd1;
        wd    = 32'h12345678;
        @(posedge clk);
        #1;

        rf_we = 1'b0;
        a1    = 5'd1;
        #1;

        if (rd1 !== 32'h12345678) begin
            $display("FAIL: write/read x1 failed. rd1=%h", rd1);
            $finish;
        end

        rf_we = 1'b1;
        a3    = 5'd0;
        wd    = 32'hFFFFFFFF;
        @(posedge clk);
        #1;

        rf_we = 1'b0;
        a1    = 5'd0;
        #1;

        if (rd1 !== 32'h00000000) begin
            $display("FAIL: x0 was overwritten. rd1=%h", rd1);
            $finish;
        end

        rf_we = 1'b1;
        a3    = 5'd2;
        wd    = 32'hA5A5A5A5;
        @(posedge clk);
        #1;

        rst = 1'b1;
        @(posedge clk);
        #1;

        rst   = 1'b0;
        rf_we = 1'b0;
        a1    = 5'd2;
        #1;

        if (rd1 !== 32'h00000000) begin
            $display("FAIL: reset did not clear register x2. rd1=%h", rd1);
            $finish;
        end

        $display("PASS: tb_my_reg");
        $finish;
    end

endmodule