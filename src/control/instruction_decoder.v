module instruction_decoder(
    input wire [6:0] op,
    output reg [2:0] sel_ext
);

always @(*) begin
    case(op)
        7'b0000011: sel_ext = 3'b000; // LW
        7'b0010011: sel_ext = 3'b000; // I-type
        7'b0100011: sel_ext = 3'b001; // SW
        7'b1100011: sel_ext = 3'b010; // BEQ
        7'b1101111: sel_ext = 3'b011; // JAL
        7'b0110111: sel_ext = 3'b100; // LUI
        default:    sel_ext = 3'b000;
    endcase
end

endmodule