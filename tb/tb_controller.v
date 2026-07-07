`timescale 1ns/1ps

module tb_controller;

    reg clk;
    reg rst;

    reg [6:0] op;
    reg [2:0] funct3;
    reg funct75;
    reg zero;

    wire we_pc;
    wire we_ir;
    wire we_mem;
    wire we_rf;

    wire [1:0] sel_result;
    wire [1:0] sel_alu_src_a;
    wire [1:0] sel_alu_src_b;

    wire sel_mem_addr;
    wire branch;
    wire pc_update;

    wire [3:0] alu_control;
    wire [2:0] sel_ext;

    controller dut(
        .clk(clk),
        .rst(rst),

        .op(op),
        .funct3(funct3),
        .funct75(funct75),
        .zero(zero),

        .we_pc(we_pc),
        .we_ir(we_ir),
        .we_mem(we_mem),
        .we_rf(we_rf),

        .sel_result(sel_result),
        .sel_alu_src_a(sel_alu_src_a),
        .sel_alu_src_b(sel_alu_src_b),

        .sel_mem_addr(sel_mem_addr),
        .branch(branch),
        .pc_update(pc_update),

        .alu_control(alu_control),
        .sel_ext(sel_ext)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    initial begin

        $dumpfile("tb_controller.vcd");
        $dumpvars(0,tb_controller);

        rst = 1;
        zero = 0;
        funct3 = 3'b000;
        funct75 = 0;
        op = 7'b0000011;

        @(posedge clk);
        @(posedge clk);

        rst = 0;

        // FETCH
        @(posedge clk);
        #1;

        if(!we_ir) begin
            $display("FAIL: FETCH");
            $finish;
        end

        // DECODE
        @(posedge clk);
        #1;

        // EXEC_ADDR
        @(posedge clk);
        #1;

        // MEM_READ
        @(posedge clk);
        #1;

        if(sel_mem_addr != 1'b1) begin
            $display("FAIL: MEM READ");
            $finish;
        end

        // WB
        @(posedge clk);
        #1;

        if(!we_rf) begin
            $display("FAIL: WB");
            $finish;
        end

        $display("PASS: tb_controller");

        $finish;

    end

endmodule