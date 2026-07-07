module instr_reg(
    input wire clk,
    input wire rst,
    input wire we_ir,
    input wire [31:0] instr_in,
    output reg [31:0] instr_out
);

always @(posedge clk or posedge rst) begin
    if(rst)
        instr_out <= 32'b0;
    else if(we_ir)
        instr_out <= instr_in;
end

endmodule