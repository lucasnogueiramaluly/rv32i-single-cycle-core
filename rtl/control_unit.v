module polirv_sc_uc (
    input  wire [31:0] instruction,
    output wire        reg_write,
    output wire        alu_src_a, 
    output wire        alu_src_b, 
    output wire [1:0]  wb_sel,    
    output wire [3:0]  alu_op,
    output wire        dm_op,
    output wire        dm_we,
    output wire        is_branch,
    output wire        is_jal,
    output wire        is_jalr,
    output wire        is_load,
    output wire        is_store
);

    localparam OP_R = 7'b0110011;
    localparam OP_I = 7'b0010011;
    localparam OP_LOAD  = 7'b0000011;
    localparam OP_STORE = 7'b0100011;
    localparam OP_BR = 7'b1100011;
    localparam OP_JAL = 7'b1101111;
    localparam OP_JALR  = 7'b1100111;
    localparam OP_LUI  = 7'b0110111;
    localparam OP_AUIPC = 7'b0010111;

    wire [6:0] opcode;
    wire [2:0] funct3;
    wire bit30;

    assign opcode = instruction[6:0];
    assign funct3 = instruction[14:12];
    assign bit30  = instruction[30];

    wire is_r = (opcode == OP_R);
    wire is_i = (opcode == OP_I);
    wire is_lui = (opcode == OP_LUI);
    wire is_auipc = (opcode == OP_AUIPC);

    assign is_load = (opcode == OP_LOAD);
    assign is_store  = (opcode == OP_STORE);
    assign is_branch = (opcode == OP_BR);
    assign is_jal = (opcode == OP_JAL);
    assign is_jalr = (opcode == OP_JALR);

    assign reg_write = is_r | is_i | is_load | is_jal | is_jalr | is_lui | is_auipc;
    assign alu_src_a = is_auipc;
    assign alu_src_b = is_i | is_load | is_store | is_jalr | is_auipc;
    assign dm_op = is_load | is_store;
    assign dm_we = is_store;
    assign wb_sel = (is_load) ? 2'b01 : (is_jal | is_jalr) ? 2'b10 : (is_lui) ? 2'b11 : 2'b00;

    assign alu_op =
    (is_r & (funct3 == 3'b000) & bit30) ? 4'b1000 :
    (is_r & (funct3 == 3'b101) & bit30) ? 4'b1101 :
    (is_r)                              ? {1'b0, funct3} :

    (is_i & (funct3 == 3'b101) & bit30) ? 4'b1101 :
    (is_i)                              ? {1'b0, funct3} :

    (is_branch && ((funct3 == 3'b110) || (funct3 == 3'b111))) ? 4'b0011 :
    (is_branch)                         ? 4'b0010 :

                                           4'b0000;

endmodule
