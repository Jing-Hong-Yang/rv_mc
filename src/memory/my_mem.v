// instruction memory and data memory
module my_mem #(
    parameter MEM_DEPTH = 256
)(
    input  wire        clk,
    input  wire        rst,
    input  wire        mem_we,

    input  wire [31:0] a,
    input  wire [31:0] wd,

    output wire [31:0] rd
);

    reg [31:0] RAM [0:MEM_DEPTH-1];

    wire [31:0] word_addr;

    assign word_addr = a[31:2];
    assign rd = RAM[word_addr];

    always @(posedge clk) begin
        if (mem_we) begin
            RAM[word_addr] <= wd;
        end
    end

endmodule