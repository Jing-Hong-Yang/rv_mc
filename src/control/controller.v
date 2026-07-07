module controller(

    input wire [6:0] op,

    output reg rf_we,
    output reg [2:0] sel_ext,
    output reg sel_alu_src_b,
    output reg dmem_we,
    output reg [1:0] sel_result,
    output reg [1:0] alu_op,
    output reg branch,
    output reg jump

);

localparam OP_R      = 7'b0110011;
localparam OP_I      = 7'b0010011;
localparam OP_LOAD   = 7'b0000011;
localparam OP_STORE  = 7'b0100011;
localparam OP_BRANCH = 7'b1100011;
localparam OP_JAL    = 7'b1101111;
localparam OP_LUI    = 7'b0110111;

always @(*) begin

    rf_we          = 1'b0;
    sel_ext        = 3'b000;
    sel_alu_src_b  = 1'b0;
    dmem_we        = 1'b0;
    sel_result     = 2'b00;
    alu_op         = 2'b00;
    branch         = 1'b0;
    jump           = 1'b0;

    case(op)

        OP_R: begin
            rf_we = 1'b1;
            alu_op = 2'b01;
        end

        OP_I: begin
            rf_we = 1'b1;
            sel_ext = 3'b000;
            sel_alu_src_b = 1'b1;
            alu_op = 2'b10;
        end

        OP_LOAD: begin
            rf_we = 1'b1;
            sel_ext = 3'b000;
            sel_alu_src_b = 1'b1;
            sel_result = 2'b01;
            alu_op = 2'b00;
        end

        OP_STORE: begin
            sel_ext = 3'b001;
            sel_alu_src_b = 1'b1;
            dmem_we = 1'b1;
            alu_op = 2'b00;
        end

        OP_BRANCH: begin
            sel_ext = 3'b010;
            branch = 1'b1;
            alu_op = 2'b11;
        end

        OP_JAL: begin
            rf_we = 1'b1;
            sel_ext = 3'b011;
            sel_result = 2'b10;
            jump = 1'b1;
        end

        OP_LUI: begin
            rf_we = 1'b1;
            sel_ext = 3'b100;
            sel_result = 2'b11;
        end

    endcase

end

endmodule