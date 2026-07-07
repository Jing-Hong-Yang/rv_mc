module id_ex_reg(
    input wire clk,
    input wire rst,
    input wire clr,

    input wire D_rf_we,
    input wire D_dmem_we,
    input wire [1:0] D_sel_result,
    input wire D_sel_alu_src_b,
    input wire D_branch,
    input wire D_jump,
    input wire [3:0] D_alu_control,

    input wire [31:0] D_pc,
    input wire [31:0] D_pc4,
    input wire [31:0] D_rd1,
    input wire [31:0] D_rd2,
    input wire [31:0] D_imm_ext,

    input wire [4:0] D_rs1,
    input wire [4:0] D_rs2,
    input wire [4:0] D_rd,

    output reg E_rf_we,
    output reg E_dmem_we,
    output reg [1:0] E_sel_result,
    output reg E_sel_alu_src_b,
    output reg E_branch,
    output reg E_jump,
    output reg [3:0] E_alu_control,

    output reg [31:0] E_pc,
    output reg [31:0] E_pc4,
    output reg [31:0] E_rd1,
    output reg [31:0] E_rd2,
    output reg [31:0] E_imm_ext,

    output reg [4:0] E_rs1,
    output reg [4:0] E_rs2,
    output reg [4:0] E_rd
);

always @(posedge clk or posedge rst) begin
    if (rst || clr) begin
        E_rf_we <= 1'b0;
        E_dmem_we <= 1'b0;
        E_sel_result <= 2'b00;
        E_sel_alu_src_b <= 1'b0;
        E_branch <= 1'b0;
        E_jump <= 1'b0;
        E_alu_control <= 4'b0000;

        E_pc <= 32'b0;
        E_pc4 <= 32'b0;
        E_rd1 <= 32'b0;
        E_rd2 <= 32'b0;
        E_imm_ext <= 32'b0;

        E_rs1 <= 5'b0;
        E_rs2 <= 5'b0;
        E_rd <= 5'b0;
    end else begin
        E_rf_we <= D_rf_we;
        E_dmem_we <= D_dmem_we;
        E_sel_result <= D_sel_result;
        E_sel_alu_src_b <= D_sel_alu_src_b;
        E_branch <= D_branch;
        E_jump <= D_jump;
        E_alu_control <= D_alu_control;

        E_pc <= D_pc;
        E_pc4 <= D_pc4;
        E_rd1 <= D_rd1;
        E_rd2 <= D_rd2;
        E_imm_ext <= D_imm_ext;

        E_rs1 <= D_rs1;
        E_rs2 <= D_rs2;
        E_rd <= D_rd;
    end
end

endmodule