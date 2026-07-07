module forwarding_unit(

    input wire [4:0] E_rs1,
    input wire [4:0] E_rs2,

    input wire [4:0] M_rd,
    input wire [4:0] W_rd,

    input wire M_rf_we,
    input wire W_rf_we,

    output reg [1:0] forward_a,
    output reg [1:0] forward_b

);

always @(*) begin

    forward_a = 2'b00;
    forward_b = 2'b00;

    if (M_rf_we && (M_rd != 5'b0) && (M_rd == E_rs1))
        forward_a = 2'b10;
    else if (W_rf_we && (W_rd != 5'b0) && (W_rd == E_rs1))
        forward_a = 2'b01;

    if (M_rf_we && (M_rd != 5'b0) && (M_rd == E_rs2))
        forward_b = 2'b10;
    else if (W_rf_we && (W_rd != 5'b0) && (W_rd == E_rs2))
        forward_b = 2'b01;

end

endmodule