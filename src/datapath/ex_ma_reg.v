module ex_ma_reg(
    input wire clk,
    input wire rst,
    input wire clr,

    input wire E_rf_we,
    input wire E_dmem_we,
    input wire [1:0] E_sel_result,

    input wire [31:0] E_alu_result,
    input wire [31:0] E_write_data,
    input wire [31:0] E_pc4,
    input wire [31:0] E_imm_ext,

    input wire [4:0] E_rd,

    output reg M_rf_we,
    output reg M_dmem_we,
    output reg [1:0] M_sel_result,

    output reg [31:0] M_alu_result,
    output reg [31:0] M_write_data,
    output reg [31:0] M_pc4,
    output reg [31:0] M_imm_ext,

    output reg [4:0] M_rd
);

always @(posedge clk or posedge rst) begin
    if (rst || clr) begin
        M_rf_we <= 1'b0;
        M_dmem_we <= 1'b0;
        M_sel_result <= 2'b00;

        M_alu_result <= 32'b0;
        M_write_data <= 32'b0;
        M_pc4 <= 32'b0;
        M_imm_ext <= 32'b0;

        M_rd <= 5'b0;
    end else begin
        M_rf_we <= E_rf_we;
        M_dmem_we <= E_dmem_we;
        M_sel_result <= E_sel_result;

        M_alu_result <= E_alu_result;
        M_write_data <= E_write_data;
        M_pc4 <= E_pc4;
        M_imm_ext <= E_imm_ext;

        M_rd <= E_rd;
    end
end

endmodule