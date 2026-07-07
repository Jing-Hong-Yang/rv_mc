module fsm(
    input wire clk,
    input wire rst,

    input wire [6:0] op,
    input wire zero,

    output reg [3:0] state,

    output reg we_pc,
    output reg we_ir,
    output reg we_mem,
    output reg we_rf,

    output reg [1:0] sel_result,
    output reg [1:0] sel_alu_src_a,
    output reg [1:0] sel_alu_src_b,

    output reg sel_mem_addr,
    output reg branch,
    output reg pc_update,
    output reg [1:0] alu_op
  );

  localparam S0_FETCH    = 4'd0;
  localparam S1_DECODE   = 4'd1;
  localparam S2_EXE_ADDR = 4'd2;
  localparam S3_MEM_RD   = 4'd3;
  localparam S4_WB_MEM   = 4'd4;
  localparam S5_MEM_WR   = 4'd5;
  localparam S6_EXE_R    = 4'd6;
  localparam S7_WB_ALU   = 4'd7;
  localparam S8_BEQ      = 4'd8;
  localparam S9_EXE_I    = 4'd9;
  localparam S10_JAL     = 4'd10;
  localparam S11_LUI     = 4'd11;

  localparam OPCODE_LW     = 7'b0000011;
  localparam OPCODE_SW     = 7'b0100011;
  localparam OPCODE_R_TYPE = 7'b0110011;
  localparam OPCODE_I_TYPE = 7'b0010011;
  localparam OPCODE_BEQ    = 7'b1100011;
  localparam OPCODE_JAL    = 7'b1101111;
  localparam OPCODE_LUI    = 7'b0110111;

  reg [3:0] next_state;

  always @(*)
  begin
    next_state = S0_FETCH;

    case(state)
      S0_FETCH:
        next_state = S1_DECODE;

      S1_DECODE:
      begin
        case(op)
          OPCODE_LW:
            next_state = S2_EXE_ADDR;
          OPCODE_SW:
            next_state = S2_EXE_ADDR;
          OPCODE_R_TYPE:
            next_state = S6_EXE_R;
          OPCODE_I_TYPE:
            next_state = S9_EXE_I;
          OPCODE_BEQ:
            next_state = S8_BEQ;
          OPCODE_JAL:
            next_state = S10_JAL;
          OPCODE_LUI:
            next_state = S11_LUI;
          default:
            next_state = S0_FETCH;
        endcase
      end

      S2_EXE_ADDR:
      begin
        if(op == OPCODE_LW)
          next_state = S3_MEM_RD;
        else
          next_state = S5_MEM_WR;
      end

      S3_MEM_RD:
        next_state = S4_WB_MEM;
      S4_WB_MEM:
        next_state = S0_FETCH;
      S5_MEM_WR:
        next_state = S0_FETCH;
      S6_EXE_R:
        next_state = S7_WB_ALU;
      S7_WB_ALU:
        next_state = S0_FETCH;
      S8_BEQ:
        next_state = S0_FETCH;
      S9_EXE_I:
        next_state = S7_WB_ALU;
      S10_JAL:
        next_state = S0_FETCH;
      S11_LUI:
        next_state = S0_FETCH;

      default:
        next_state = S0_FETCH;
    endcase
  end

  always @(posedge clk or posedge rst)
  begin
    if(rst)
      state <= S0_FETCH;
    else
      state <= next_state;
  end

  always @(*)
  begin
    we_pc = 1'b0;
    we_ir = 1'b0;
    we_mem = 1'b0;
    we_rf = 1'b0;

    sel_result = 2'b00;
    sel_alu_src_a = 2'b00;
    sel_alu_src_b = 2'b00;

    sel_mem_addr = 1'b0;
    branch = 1'b0;
    pc_update = 1'b0;
    alu_op = 2'b00;

    case(state)

      S0_FETCH:
      begin
        sel_mem_addr = 1'b0;
        we_ir = 1'b1;

        sel_alu_src_a = 2'b00;
        sel_alu_src_b = 2'b10;
        alu_op = 2'b00;

        pc_update = 1'b1;
      end

      S1_DECODE:
      begin
        sel_alu_src_a = 2'b01;
        sel_alu_src_b = 2'b01;
        alu_op = 2'b00;
      end

      S2_EXE_ADDR:
      begin
        sel_alu_src_a = 2'b10;
        sel_alu_src_b = 2'b01;
        alu_op = 2'b00;
      end

      S3_MEM_RD:
      begin
        sel_mem_addr = 1'b1;
      end

      S4_WB_MEM:
      begin
        sel_result = 2'b01;
        we_rf = 1'b1;
      end

      S5_MEM_WR:
      begin
        sel_mem_addr = 1'b1;
        we_mem = 1'b1;
      end

      S6_EXE_R:
      begin
        sel_alu_src_a = 2'b10;
        sel_alu_src_b = 2'b00;
        alu_op = 2'b01;
      end

      S7_WB_ALU:
      begin
        sel_result = 2'b00;
        we_rf = 1'b1;
      end

      S8_BEQ:
      begin
        sel_alu_src_a = 2'b10;
        sel_alu_src_b = 2'b00;
        alu_op = 2'b11;
        branch = 1'b1;
      end

      S9_EXE_I:
      begin
        sel_alu_src_a = 2'b10;
        sel_alu_src_b = 2'b01;
        alu_op = 2'b10;
      end

      S10_JAL:
      begin
        sel_alu_src_a = 2'b11;
        sel_alu_src_b = 2'b11;
        alu_op = 2'b00;

        sel_result = 2'b10;
        we_rf = 1'b1;
        pc_update = 1'b1;
      end

      S11_LUI:
      begin
        sel_result = 2'b11;
        we_rf = 1'b1;
      end

      default:
      begin
      end
    endcase

    we_pc = pc_update | (branch & zero);
  end

endmodule
