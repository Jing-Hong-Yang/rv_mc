module rv_sc (
    input wire clk,
    input wire rst
  );

  wire [31:0] pc_current;
  wire [31:0] pc_next;

  wire [31:0] instr_pc;
  wire [31:0] instr_pc_plus4;

  wire [31:0] mem_addr;
  wire [31:0] mem_rd;
  wire [31:0] mem_wd;

  wire [31:0] instr;

  wire [6:0] op;
  wire [2:0] funct3;
  wire funct75;

  wire [4:0] rs1;
  wire [4:0] rs2;
  wire [4:0] rd;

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

  wire [31:0] rd1;
  wire [31:0] rd2;

  wire [31:0] rd1_reg_out;
  wire [31:0] rd2_reg_out;

  wire [31:0] imm_ext;

  wire [31:0] alu_src_a;
  wire [31:0] alu_src_b;
  wire [31:0] alu_result;
  wire zero;

  wire [31:0] alu_reg_out;
  wire [31:0] data_reg_out;

  wire [31:0] wd;

  assign op      = instr[6:0];
  assign rd      = instr[11:7];
  assign funct3  = instr[14:12];
  assign rs1     = instr[19:15];
  assign rs2     = instr[24:20];
  assign funct75 = instr[30];

  assign instr_pc_plus4 = instr_pc + 32'd4;

  assign mem_addr = (sel_mem_addr == 1'b0) ? pc_current : alu_reg_out;
  assign mem_wd   = rd2_reg_out;

  assign pc_next = (branch && zero) ? alu_reg_out : alu_result;

  pc PC (
       .clk(clk),
       .rst(rst),
       .we_pc(we_pc),
       .next_pc(pc_next),
       .pc(pc_current)
     );

  data_reg INSTR_PC_REG (
             .clk(clk),
             .rst(rst),
             .d(pc_current),
             .q(instr_pc)
           );

  my_mem MEMORY (
           .clk(clk),
           .rst(rst),
           .mem_we(we_mem),
           .a(mem_addr),
           .wd(mem_wd),
           .rd(mem_rd)
         );

  instr_reg INSTR_REG (
              .clk(clk),
              .rst(rst),
              .we_ir(we_ir),
              .instr_in(mem_rd),
              .instr_out(instr)
            );

  my_reg REGFILE (
           .clk(clk),
           .rst(rst),
           .rf_we(we_rf),
           .a1(rs1),
           .a2(rs2),
           .a3(rd),
           .wd(wd),
           .rd1(rd1),
           .rd2(rd2)
         );

  data_reg RD1_REG (
             .clk(clk),
             .rst(rst),
             .d(rd1),
             .q(rd1_reg_out)
           );

  data_reg RD2_REG (
             .clk(clk),
             .rst(rst),
             .d(rd2),
             .q(rd2_reg_out)
           );

  sign_ext SIGN_EXT (
             .instr(instr),
             .sel_ext(sel_ext),
             .imm_ext(imm_ext)
           );

  controller CONTROLLER (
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

  assign alu_src_a = (sel_alu_src_a == 2'b00) ? pc_current :
         (sel_alu_src_a == 2'b01) ? instr_pc :
         (sel_alu_src_a == 2'b10) ? rd1_reg_out :
         alu_reg_out;

  assign alu_src_b = (sel_alu_src_b == 2'b00) ? rd2_reg_out :
         (sel_alu_src_b == 2'b01) ? imm_ext :
         (sel_alu_src_b == 2'b10) ? 32'd4 :
         32'd0;

  alu ALU (
        .a(alu_src_a),
        .b(alu_src_b),
        .alu_control(alu_control),
        .alu_result(alu_result),
        .zero(zero)
      );

  data_reg ALU_REG (
             .clk(clk),
             .rst(rst),
             .d(alu_result),
             .q(alu_reg_out)
           );

  data_reg DATA_REG (
             .clk(clk),
             .rst(rst),
             .d(mem_rd),
             .q(data_reg_out)
           );

  assign wd = (sel_result == 2'b00) ? alu_reg_out :
         (sel_result == 2'b01) ? data_reg_out :
         (sel_result == 2'b10) ? instr_pc_plus4 :
         imm_ext;

endmodule
