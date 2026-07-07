module data_reg(
    input wire clk,
    input wire rst,
    input wire [31:0] d,
    output reg [31:0] q
);

always @(posedge clk or posedge rst) begin
    if(rst)
        q <= 32'b0;
    else
        q <= d;
end

endmodule