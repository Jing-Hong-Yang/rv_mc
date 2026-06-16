`timescale 1ns/1ps

module tb_alu;

    reg  [31:0] a;
    reg  [31:0] b;
    reg  [3:0]  alu_control;

    wire [31:0] alu_result;
    wire        zero;

    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_SLL  = 4'b0010;
    localparam ALU_SLT  = 4'b0011;
    localparam ALU_SLTU = 4'b0100;
    localparam ALU_XOR  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_OR   = 4'b1000;
    localparam ALU_AND  = 4'b1001;

    alu dut (
        .a(a),
        .b(b),
        .alu_control(alu_control),
        .alu_result(alu_result),
        .zero(zero)
    );

    initial begin
        $dumpfile("tb_alu.vcd");
        $dumpvars(0, tb_alu);

        a = 32'd10;
        b = 32'd5;
        alu_control = ALU_ADD;
        #1;
        if (alu_result !== 32'd15) begin
            $display("FAIL: ADD. result=%h", alu_result);
            $finish;
        end

        a = 32'd10;
        b = 32'd10;
        alu_control = ALU_SUB;
        #1;
        if (alu_result !== 32'd0 || zero !== 1'b1) begin
            $display("FAIL: SUB/ZERO. result=%h zero=%b", alu_result, zero);
            $finish;
        end

        a = 32'h00000001;
        b = 32'd4;
        alu_control = ALU_SLL;
        #1;
        if (alu_result !== 32'h00000010) begin
            $display("FAIL: SLL. result=%h", alu_result);
            $finish;
        end

        a = 32'hffffffff;
        b = 32'h00000001;
        alu_control = ALU_SLT;
        #1;
        if (alu_result !== 32'd1) begin
            $display("FAIL: SLT signed. result=%h", alu_result);
            $finish;
        end

        a = 32'hffffffff;
        b = 32'h00000001;
        alu_control = ALU_SLTU;
        #1;
        if (alu_result !== 32'd0) begin
            $display("FAIL: SLTU unsigned. result=%h", alu_result);
            $finish;
        end

        a = 32'hf0f0f0f0;
        b = 32'h0f0f0f0f;
        alu_control = ALU_XOR;
        #1;
        if (alu_result !== 32'hffffffff) begin
            $display("FAIL: XOR. result=%h", alu_result);
            $finish;
        end

        a = 32'h80000000;
        b = 32'd4;
        alu_control = ALU_SRL;
        #1;
        if (alu_result !== 32'h08000000) begin
            $display("FAIL: SRL. result=%h", alu_result);
            $finish;
        end

        a = 32'h80000000;
        b = 32'd4;
        alu_control = ALU_SRA;
        #1;
        if (alu_result !== 32'hf8000000) begin
            $display("FAIL: SRA. result=%h", alu_result);
            $finish;
        end

        a = 32'hf0f00000;
        b = 32'h00000f0f;
        alu_control = ALU_OR;
        #1;
        if (alu_result !== 32'hf0f00f0f) begin
            $display("FAIL: OR. result=%h", alu_result);
            $finish;
        end

        a = 32'hffff0000;
        b = 32'h00ffff00;
        alu_control = ALU_AND;
        #1;
        if (alu_result !== 32'h00ff0000) begin
            $display("FAIL: AND. result=%h", alu_result);
            $finish;
        end

        $display("PASS: tb_alu");
        $finish;
    end

endmodule