module rv_sc (
    input wire clk,
    input wire rst
);

    wire [31:0] pc_current;
    wire [31:0] pc_next;
    wire [31:0] pc_plus4;
    wire [31:0] pc_target;
    wire [31:0] pc_next_branch;

    wire [31:0] instr;

    wire [6:0]  op;
    wire [2:0]  funct3;
    wire        funct75;

    wire [4:0]  rs1;
    wire [4:0]  rs2;
    wire [4:0]  rd;

    wire        rf_we;
    wire [2:0]  sel_ext;
    wire        sel_alu_src_b;
    wire        dmem_we;
    wire [1:0]  sel_result;
    wire [1:0]  alu_op;
    wire        branch;
    wire        jump;

    wire [3:0]  alu_control;

    wire [31:0] rd1;
    wire [31:0] rd2;
    wire [31:0] wd;

    wire [31:0] imm_ext;

    wire [31:0] alu_src_b;
    wire [31:0] alu_result;
    wire        zero;

    wire [31:0] dmem_rd;

    wire        take_branch;

    assign op      = instr[6:0];
    assign rd      = instr[11:7];
    assign funct3  = instr[14:12];
    assign rs1     = instr[19:15];
    assign rs2     = instr[24:20];
    assign funct75 = instr[30];

    assign take_branch = branch && zero;

    pc PC (
        .clk(clk),
        .rst(rst),
        .next_pc(pc_next),
        .pc(pc_current)
    );

    adder #(
        .WIDTH(32)
    ) PC_ADD4 (
        .a(pc_current),
        .b(32'd4),
        .y(pc_plus4)
    );

    adder #(
        .WIDTH(32)
    ) PC_TARGET_ADD (
        .a(pc_current),
        .b(imm_ext),
        .y(pc_target)
    );

    mux2to1 #(
        .WIDTH(32)
    ) PC_BRANCH_MUX (
        .d0(pc_plus4),
        .d1(pc_target),
        .sel(take_branch),
        .y(pc_next_branch)
    );

    mux2to1 #(
        .WIDTH(32)
    ) PC_JUMP_MUX (
        .d0(pc_next_branch),
        .d1(pc_target),
        .sel(jump),
        .y(pc_next)
    );

    my_mem IMEM (
        .clk(clk),
        .rst(rst),
        .mem_we(1'b0),
        .a(pc_current),
        .wd(32'b0),
        .rd(instr)
    );

    my_reg REGFILE (
        .clk(clk),
        .rst(rst),
        .rf_we(rf_we),
        .a1(rs1),
        .a2(rs2),
        .a3(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    sign_ext SIGN_EXT (
        .instr(instr),
        .sel_ext(sel_ext),
        .imm_ext(imm_ext)
    );

    controller CONTROLLER (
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

    alu_controller ALU_CONTROLLER (
        .alu_op(alu_op),
        .funct3(funct3),
        .funct75(funct75),
        .alu_control(alu_control)
    );

    mux2to1 #(
        .WIDTH(32)
    ) ALU_SRC_B_MUX (
        .d0(rd2),
        .d1(imm_ext),
        .sel(sel_alu_src_b),
        .y(alu_src_b)
    );

    alu ALU (
        .a(rd1),
        .b(alu_src_b),
        .alu_control(alu_control),
        .alu_result(alu_result),
        .zero(zero)
    );

    my_mem DMEM (
        .clk(clk),
        .rst(rst),
        .mem_we(dmem_we),
        .a(alu_result),
        .wd(rd2),
        .rd(dmem_rd)
    );

    assign wd = (sel_result == 2'b00) ? alu_result :
                (sel_result == 2'b01) ? dmem_rd :
                (sel_result == 2'b10) ? pc_plus4 :
                imm_ext;

endmodule
