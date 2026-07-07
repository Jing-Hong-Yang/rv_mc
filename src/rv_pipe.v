module rv_pipe(

    input wire clk,
    input wire rst

);

wire [31:0] F_pc;
wire [31:0] F_pc_next;
wire [31:0] F_pc4;

wire stall;
wire flush;
wire branch_taken;

wire [31:0] E_target_pc;

wire W_rf_we;
wire [1:0] W_sel_result;

wire [31:0] W_alu_result;
wire [31:0] W_mem_data;
wire [31:0] W_pc4;
wire [31:0] W_imm_ext;

wire [4:0] W_rd;

wire [31:0] W_result;

assign F_pc4 = F_pc + 32'd4;

assign E_target_pc = E_pc + E_imm_ext;

assign F_pc_next =
       flush ?
       E_target_pc :
       F_pc4;

wire [31:0] F_instr;

pc PC(

    .clk(clk),
    .rst(rst),
    .we_pc(~stall),
    .next_pc(F_pc_next),
    .pc(F_pc)

);

my_mem IMEM(

    .clk(clk),
    .rst(rst),
    .mem_we(1'b0),
    .a(F_pc),
    .wd(32'b0),
    .rd(F_instr)

);

wire [31:0] D_instr;
wire [31:0] D_pc;
wire [31:0] D_pc4;

if_id_reg IF_ID(

    .clk(clk),
    .rst(rst),

    .en(~stall),
    .clr(flush),

    .F_instr(F_instr),
    .F_pc(F_pc),
    .F_pc4(F_pc4),

    .D_instr(D_instr),
    .D_pc(D_pc),
    .D_pc4(D_pc4)

);

wire [6:0] op;
wire [2:0] funct3;
wire funct75;

wire [4:0] rs1;
wire [4:0] rs2;
wire [4:0] rd;

assign op      = D_instr[6:0];
assign rd      = D_instr[11:7];
assign funct3  = D_instr[14:12];
assign rs1     = D_instr[19:15];
assign rs2     = D_instr[24:20];
assign funct75 = D_instr[30];

wire [31:0] D_rd1;
wire [31:0] D_rd2;

my_reg REGFILE(

    .clk(clk),
    .rst(rst),

    .rf_we(W_rf_we),

    .a1(rs1),
    .a2(rs2),
    .a3(W_rd),

    .wd(W_result),

    .rd1(D_rd1),
    .rd2(D_rd2)

);

wire [31:0] D_imm_ext;
wire [2:0] D_sel_ext;

sign_ext SIGN_EXT(

    .instr(D_instr),
    .sel_ext(D_sel_ext),
    .imm_ext(D_imm_ext)

);

wire D_rf_we;
wire D_dmem_we;

wire [1:0] D_sel_result;

wire D_sel_alu_src_b;

wire D_branch;
wire D_jump;

wire [1:0] D_alu_op;
wire [3:0] D_alu_control;

controller CONTROLLER(

    .op(op),

    .rf_we(D_rf_we),
    .sel_ext(D_sel_ext),
    .sel_alu_src_b(D_sel_alu_src_b),
    .dmem_we(D_dmem_we),
    .sel_result(D_sel_result),
    .alu_op(D_alu_op),
    .branch(D_branch),
    .jump(D_jump)

);

alu_controller ALU_CONTROLLER(

    .alu_op(D_alu_op),
    .funct3(funct3),
    .funct75(funct75),

    .alu_control(D_alu_control)

);

wire E_rf_we;
wire E_dmem_we;

wire [1:0] E_sel_result;

wire E_sel_alu_src_b;

wire E_branch;
wire E_jump;

wire [3:0] E_alu_control;

wire [31:0] E_pc;
wire [31:0] E_pc4;

wire [31:0] E_rd1;
wire [31:0] E_rd2;

wire [31:0] E_imm_ext;

wire [4:0] E_rs1;
wire [4:0] E_rs2;
wire [4:0] E_rd;

hazard_unit HAZARD(

    .E_rf_we(E_rf_we),
    .E_sel_result(E_sel_result),

    .D_rs1(rs1),
    .D_rs2(rs2),

    .E_rd(E_rd),

    .stall(stall)

);

id_ex_reg ID_EX(

    .clk(clk),
    .rst(rst),

    .clr(stall | flush),

    .D_rf_we(D_rf_we),
    .D_dmem_we(D_dmem_we),
    .D_sel_result(D_sel_result),
    .D_sel_alu_src_b(D_sel_alu_src_b),
    .D_branch(D_branch),
    .D_jump(D_jump),
    .D_alu_control(D_alu_control),

    .D_pc(D_pc),
    .D_pc4(D_pc4),
    .D_rd1(D_rd1),
    .D_rd2(D_rd2),
    .D_imm_ext(D_imm_ext),

    .D_rs1(rs1),
    .D_rs2(rs2),
    .D_rd(rd),

    .E_rf_we(E_rf_we),
    .E_dmem_we(E_dmem_we),
    .E_sel_result(E_sel_result),
    .E_sel_alu_src_b(E_sel_alu_src_b),
    .E_branch(E_branch),
    .E_jump(E_jump),
    .E_alu_control(E_alu_control),

    .E_pc(E_pc),
    .E_pc4(E_pc4),
    .E_rd1(E_rd1),
    .E_rd2(E_rd2),
    .E_imm_ext(E_imm_ext),

    .E_rs1(E_rs1),
    .E_rs2(E_rs2),
    .E_rd(E_rd)

);

wire [31:0] E_src_b;
wire [31:0] E_alu_result;
wire E_zero;

wire [1:0] forward_a;
wire [1:0] forward_b;

wire [31:0] E_forward_a;
wire [31:0] E_forward_b;

forwarding_unit FORWARD(

    .E_rs1(E_rs1),
    .E_rs2(E_rs2),

    .M_rd(M_rd),
    .W_rd(W_rd),

    .M_rf_we(M_rf_we),
    .W_rf_we(W_rf_we),

    .forward_a(forward_a),
    .forward_b(forward_b)

);

mux3to1 MUX_FORWARD_A(

    .d0(E_rd1),
    .d1(W_result),
    .d2(M_alu_result),

    .sel(forward_a),

    .y(E_forward_a)

);

mux3to1 MUX_FORWARD_B(

    .d0(E_rd2),
    .d1(W_result),
    .d2(M_alu_result),

    .sel(forward_b),

    .y(E_forward_b)

);

assign E_src_b =
       (E_sel_alu_src_b == 1'b0) ?
       E_forward_b :
       E_imm_ext;

alu ALU(

    .a(E_forward_a),
    .b(E_src_b),

    .alu_control(E_alu_control),

    .alu_result(E_alu_result),
    .zero(E_zero)

);

assign branch_taken =
       E_branch & E_zero;

assign flush =
       branch_taken | E_jump;

wire M_rf_we;
wire M_dmem_we;

wire [1:0] M_sel_result;

wire [31:0] M_alu_result;
wire [31:0] M_write_data;
wire [31:0] M_pc4;
wire [31:0] M_imm_ext;

wire [4:0] M_rd;

ex_ma_reg EX_MA(

    .clk(clk),
    .rst(rst),

    .clr(1'b0),

    .E_rf_we(E_rf_we),
    .E_dmem_we(E_dmem_we),
    .E_sel_result(E_sel_result),

    .E_alu_result(E_alu_result),
    .E_write_data(E_forward_b),
    .E_pc4(E_pc4),
    .E_imm_ext(E_imm_ext),

    .E_rd(E_rd),

    .M_rf_we(M_rf_we),
    .M_dmem_we(M_dmem_we),
    .M_sel_result(M_sel_result),

    .M_alu_result(M_alu_result),
    .M_write_data(M_write_data),
    .M_pc4(M_pc4),
    .M_imm_ext(M_imm_ext),

    .M_rd(M_rd)

);

wire [31:0] M_mem_data;

my_mem DMEM(

    .clk(clk),
    .rst(rst),

    .mem_we(M_dmem_we),

    .a(M_alu_result),
    .wd(M_write_data),

    .rd(M_mem_data)

);

ma_wb_reg MA_WB(

    .clk(clk),
    .rst(rst),

    .M_rf_we(M_rf_we),
    .M_sel_result(M_sel_result),

    .M_alu_result(M_alu_result),
    .M_mem_data(M_mem_data),
    .M_pc4(M_pc4),
    .M_imm_ext(M_imm_ext),

    .M_rd(M_rd),

    .W_rf_we(W_rf_we),
    .W_sel_result(W_sel_result),

    .W_alu_result(W_alu_result),
    .W_mem_data(W_mem_data),
    .W_pc4(W_pc4),
    .W_imm_ext(W_imm_ext),

    .W_rd(W_rd)

);

assign W_result =
       (W_sel_result == 2'b00) ? W_alu_result :
       (W_sel_result == 2'b01) ? W_mem_data :
       (W_sel_result == 2'b10) ? W_pc4 :
       W_imm_ext;

endmodule