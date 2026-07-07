module if_id_reg(
    input wire clk,
    input wire rst,
    input wire en,
    input wire clr,

    input wire [31:0] F_instr,
    input wire [31:0] F_pc,
    input wire [31:0] F_pc4,

    output reg [31:0] D_instr,
    output reg [31:0] D_pc,
    output reg [31:0] D_pc4
);

always @(posedge clk or posedge rst) begin
    if (rst || clr) begin
        D_instr <= 32'b0;
        D_pc    <= 32'b0;
        D_pc4   <= 32'b0;
    end else if (en) begin
        D_instr <= F_instr;
        D_pc    <= F_pc;
        D_pc4   <= F_pc4;
    end
end

endmodule