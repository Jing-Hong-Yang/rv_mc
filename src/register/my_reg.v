// register file with one write port and two read ports
module my_reg(
    input wire clk,
    input wire rst,
    input wire rf_we,

    input wire [4:0] a1,
    input wire [4:0] a2,
    input wire [4:0] a3,

    input wire [31:0] wd,

    output wire [31:0] rd1,
    output wire [31:0] rd2
);

    integer i;

    reg [31:0] REG [0:31];

    assign rd1 = (a1 == 5'd0) ? 32'b0 : REG[a1];
    assign rd2 = (a2 == 5'd0) ? 32'b0 : REG[a2];

    always @(posedge clk) begin
        if (rst) begin
            for (i = 0; i < 32; i = i + 1) begin
                REG[i] <= 32'b0;
            end
        end else begin
            if (rf_we && (a3 != 5'b0)) begin
                REG[a3] <= wd;
            end
        end
    end

endmodule