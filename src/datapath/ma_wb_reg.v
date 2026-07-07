module ma_wb_reg(
    input wire clk,
    input wire rst,

    input wire M_rf_we,
    input wire [1:0] M_sel_result,

    input wire [31:0] M_alu_result,
    input wire [31:0] M_mem_data,
    input wire [31:0] M_pc4,
    input wire [31:0] M_imm_ext,

    input wire [4:0] M_rd,

    output reg W_rf_we,
    output reg [1:0] W_sel_result,

    output reg [31:0] W_alu_result,
    output reg [31:0] W_mem_data,
    output reg [31:0] W_pc4,
    output reg [31:0] W_imm_ext,

    output reg [4:0] W_rd
);

always @(posedge clk or posedge rst) begin
    if (rst) begin
        W_rf_we <= 1'b0;
        W_sel_result <= 2'b00;

        W_alu_result <= 32'b0;
        W_mem_data <= 32'b0;
        W_pc4 <= 32'b0;
        W_imm_ext <= 32'b0;

        W_rd <= 5'b0;
    end else begin
        W_rf_we <= M_rf_we;
        W_sel_result <= M_sel_result;

        W_alu_result <= M_alu_result;
        W_mem_data <= M_mem_data;
        W_pc4 <= M_pc4;
        W_imm_ext <= M_imm_ext;

        W_rd <= M_rd;
    end
end

endmodule