module hazard_unit(

    input wire E_rf_we,
    input wire [1:0] E_sel_result,

    input wire [4:0] D_rs1,
    input wire [4:0] D_rs2,

    input wire [4:0] E_rd,

    output wire stall

);

assign stall =
       E_rf_we &&
       (E_sel_result == 2'b01) &&
       (E_rd != 5'b00000) &&
       (
           (E_rd == D_rs1) ||
           (E_rd == D_rs2)
       );

endmodule