`timescale 1ns/1ps

module tb_controller;

    reg  [6:0] op;
    reg  [2:0] funct3;
    reg        funct75;

    wire       rf_we;
    wire [2:0] sel_ext;
    wire       sel_alu_src_b;
    wire       dmem_we;
    wire [1:0] sel_result;
    wire [1:0] alu_op;
    wire       branch;
    wire       jump;
    wire [3:0] alu_control;

    localparam OPCODE_LW      = 7'b0000011;
    localparam OPCODE_SW      = 7'b0100011;
    localparam OPCODE_R_TYPE  = 7'b0110011;
    localparam OPCODE_I_TYPE  = 7'b0010011;
    localparam OPCODE_BEQ     = 7'b1100011;
    localparam OPCODE_JAL     = 7'b1101111;
    localparam OPCODE_LUI     = 7'b0110111;

    localparam EXT_I = 3'b000;
    localparam EXT_S = 3'b001;
    localparam EXT_B = 3'b010;
    localparam EXT_J = 3'b011;
    localparam EXT_U = 3'b100;

    localparam RESULT_ALU = 2'b00;
    localparam RESULT_MEM = 2'b01;
    localparam RESULT_PC4 = 2'b10;
    localparam RESULT_IMM = 2'b11;

    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_SRA  = 4'b0111;

    controller controller_dut (
        .op(op),
        .rf_we(rf_we),
        .sel_ext(sel_ext),
        .sel_alu_src_b(sel_alu_src_b),
        .dmem_we(dmem_we),
        .sel_result(sel_result),
        .alu_op(alu_op),
        .branch(branch),
        .jump(jump)
    );

    alu_controller alu_controller_dut (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct75(funct75),
        .alu_control(alu_control)
    );

    initial begin
        $dumpfile("tb_controller.vcd");
        $dumpvars(0, tb_controller);

        op      = OPCODE_LW;
        funct3  = 3'b010;
        funct75 = 1'b0;
        #1;

        if (rf_we !== 1'b1 || sel_ext !== EXT_I || sel_alu_src_b !== 1'b1 ||
            dmem_we !== 1'b0 || sel_result !== RESULT_MEM ||
            alu_control !== ALU_ADD) begin
            $display("FAIL: LW control signals are wrong.");
            $finish;
        end

        op      = OPCODE_SW;
        funct3  = 3'b010;
        funct75 = 1'b0;
        #1;

        if (rf_we !== 1'b0 || sel_ext !== EXT_S || sel_alu_src_b !== 1'b1 ||
            dmem_we !== 1'b1 || alu_control !== ALU_ADD) begin
            $display("FAIL: SW control signals are wrong.");
            $finish;
        end

        op      = OPCODE_R_TYPE;
        funct3  = 3'b000;
        funct75 = 1'b1;
        #1;

        if (rf_we !== 1'b1 || sel_alu_src_b !== 1'b0 ||
            sel_result !== RESULT_ALU || alu_control !== ALU_SUB) begin
            $display("FAIL: R-type SUB control signals are wrong.");
            $finish;
        end

        op      = OPCODE_I_TYPE;
        funct3  = 3'b101;
        funct75 = 1'b1;
        #1;

        if (rf_we !== 1'b1 || sel_ext !== EXT_I || sel_alu_src_b !== 1'b1 ||
            alu_control !== ALU_SRA) begin
            $display("FAIL: I-type SRAI control signals are wrong.");
            $finish;
        end

        op      = OPCODE_BEQ;
        funct3  = 3'b000;
        funct75 = 1'b0;
        #1;

        if (rf_we !== 1'b0 || sel_ext !== EXT_B || branch !== 1'b1 ||
            alu_control !== ALU_SUB) begin
            $display("FAIL: BEQ control signals are wrong.");
            $finish;
        end

        op      = OPCODE_JAL;
        funct3  = 3'b000;
        funct75 = 1'b0;
        #1;

        if (rf_we !== 1'b1 || sel_ext !== EXT_J || jump !== 1'b1 ||
            sel_result !== RESULT_PC4) begin
            $display("FAIL: JAL control signals are wrong.");
            $finish;
        end

        op      = OPCODE_LUI;
        funct3  = 3'b000;
        funct75 = 1'b0;
        #1;

        if (rf_we !== 1'b1 || sel_ext !== EXT_U ||
            sel_result !== RESULT_IMM) begin
            $display("FAIL: LUI control signals are wrong.");
            $finish;
        end

        $display("PASS: tb_controller");
        $finish;
    end

endmodule