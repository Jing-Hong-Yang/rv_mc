`timescale 1ns/1ps

module tb_sign_ext;

    reg  [31:0] instr;
    reg  [2:0]  sel_ext;
    wire [31:0] imm_ext;

    localparam EXT_I = 3'b000;
    localparam EXT_S = 3'b001;
    localparam EXT_B = 3'b010;
    localparam EXT_J = 3'b011;
    localparam EXT_U = 3'b100;

    sign_ext dut (
        .instr(instr),
        .sel_ext(sel_ext),
        .imm_ext(imm_ext)
    );

    initial begin
        $dumpfile("tb_sign_ext.vcd");
        $dumpvars(0, tb_sign_ext);

        instr   = 32'b0;
        sel_ext = EXT_I;
        #1;

        instr   = 32'h00500093;     // addi x1, x0, 5
        sel_ext = EXT_I;
        #1;
        if (imm_ext !== 32'h00000005) begin
            $display("FAIL: I-type positive immediate. imm_ext=%h", imm_ext);
            $finish;
        end

        instr   = 32'hfff00093;     // addi x1, x0, -1
        sel_ext = EXT_I;
        #1;
        if (imm_ext !== 32'hffffffff) begin
            $display("FAIL: I-type negative immediate. imm_ext=%h", imm_ext);
            $finish;
        end

        instr   = 32'h00302023;     // sw x3, 0(x0)
        sel_ext = EXT_S;
        #1;
        if (imm_ext !== 32'h00000000) begin
            $display("FAIL: S-type immediate 0. imm_ext=%h", imm_ext);
            $finish;
        end

        instr   = 32'h00302223;     // sw x3, 4(x0)
        sel_ext = EXT_S;
        #1;
        if (imm_ext !== 32'h00000004) begin
            $display("FAIL: S-type immediate 4. imm_ext=%h", imm_ext);
            $finish;
        end

        instr   = 32'h00208463;     // beq x1, x2, 8
        sel_ext = EXT_B;
        #1;
        if (imm_ext !== 32'h00000008) begin
            $display("FAIL: B-type immediate 8. imm_ext=%h", imm_ext);
            $finish;
        end

        instr   = 32'h008000ef;     // jal x1, 8
        sel_ext = EXT_J;
        #1;
        if (imm_ext !== 32'h00000008) begin
            $display("FAIL: J-type immediate 8. imm_ext=%h", imm_ext);
            $finish;
        end

        instr   = 32'h123450b7;     // lui x1, 0x12345
        sel_ext = EXT_U;
        #1;
        if (imm_ext !== 32'h12345000) begin
            $display("FAIL: U-type immediate. imm_ext=%h", imm_ext);
            $finish;
        end

        $display("PASS: tb_sign_ext");
        $finish;
    end

endmodule