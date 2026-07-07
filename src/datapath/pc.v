module pc(
    input wire clk,
    input wire rst,
    input wire we_pc,
    input wire [31:0] next_pc,
    output reg [31:0] pc
);

always @(posedge clk or posedge rst) begin
    if (rst)
        pc <= 32'b0;
    else if (we_pc)
        pc <= next_pc;
end

endmodule