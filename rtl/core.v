module poliriscv32_sc #(
    parameter RESET_ADDR = 32'h00000000,
    parameter IM_ADR_WIDTH = 10,
    parameter DM_ADR_WIDTH = 10
) (
    input clk_i, rst_i, halt_i,

    input  [31:0] im_data_i,
    output [IM_ADR_WIDTH-1:0] im_addr_o,

    input  [31:0] dm_data_i,
    output [DM_ADR_WIDTH-1:0] dm_addr_o,
    output [31:0] dm_data_o,
    output dm_op_o, dm_we_o
);

    wire reg_write;
    wire alu_src_a;
    wire alu_src_b;
    wire [1:0] wb_sel;
    wire [3:0] alu_op;

    wire dm_op;
    wire dm_we;

    wire is_branch;
    wire is_jal;
    wire is_jalr;
    wire is_load;
    wire is_store;

    wire [31:0] instruction;
    wire [31:0] alu_result_o;
    wire [31:0] rd2_o;
    wire zero;

    polirv_sc_fd #(
        .W(32),
        .IM_ADR_WIDTH(IM_ADR_WIDTH),
        .RESET_ADDR(RESET_ADDR)
    ) fluxo_dados (
        .clk(clk_i),
        .rst(rst_i),
        .halt_i(halt_i),

        .branch(is_branch),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .reg_write(reg_write),
        .jal(is_jal),
        .jalr(is_jalr),
        .wb_sel(wb_sel),
        .alu_op(alu_op),

        .im_data_i(im_data_i),
        .dm_data_i(dm_data_i),

        .im_addr_o(im_addr_o),
        .instruction(instruction),
        .zero(zero),

        .alu_result_o(alu_result_o),
        .rd2_o(rd2_o)
    );

    polirv_sc_uc unidade_controle (
        .instruction(instruction),

        .reg_write(reg_write),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .wb_sel(wb_sel),
        .alu_op(alu_op),

        .dm_op(dm_op),
        .dm_we(dm_we),

        .is_branch(is_branch),
        .is_jal(is_jal),
        .is_jalr(is_jalr),
        .is_load(is_load),
        .is_store(is_store)
    );

    assign dm_addr_o = alu_result_o[DM_ADR_WIDTH-1:0];
    assign dm_data_o = rd2_o;

    assign dm_op_o = dm_op & ~halt_i;
    assign dm_we_o = dm_we & ~halt_i;

endmodule
