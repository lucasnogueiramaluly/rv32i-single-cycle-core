
//Caro corretor, o código tem algumas partes que está desenvolvido em inglês, inclusive com comentarios
//Isso acontece pois a ALU foi reaproveitada e adaptada de um projeto pessoal de um dos integrantes do grupo. 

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

// Registrador Contador de Programa
module pc #(
    parameter W = 32,
    parameter RST_ADDR = 0
    )(
    input [W-1:0] NextPC, // Entrada do próximo valor do PC a ser carregado
    input load, // Sinal de controle para habilitar a carga do próximo valor do PC
    output reg [W-1:0] PC, // Saída do valor atual do PC
    input clock, reset
    );
    // Preencha aqui
    always @(posedge clock or posedge reset) begin
    if (reset) begin
        PC <= RST_ADDR; // Ao resetar, o PC é carregado com o endereço de reset
        end else if (load) begin
        PC <= NextPC; // Se load for 1, o PC é atualizado com NextPC
        end
    end
endmodule

// MUX 2:1 
module mux21
    #( parameter W = 32)
     ( input  [W-1:0] A, B,
       input  Sel,
       output [W-1:0] Y
     );
    assign Y = (Sel) ? B : A; // B é sel = 1 e A é sel = 0
endmodule

module immgen
#(
    parameter W = 32
    )(
    input [31:0] instruction,
    output [W-1:0] immediate
);
    wire is_i, is_s, is_b, is_u, is_j;
    assign is_i = (instruction[6:0] == 7'b0010011) || (instruction[6:0] == 7'b0000011) || (instruction[6:0] == 7'b1100111); 
    assign is_s = (instruction[6:0] == 7'b0100011); 
    assign is_b = (instruction[6:0] == 7'b1100011); 
    assign is_u = (instruction[6:0] == 7'b0110111) || (instruction[6:0] == 7'b0010111); 
    assign is_j = (instruction[6:0] == 7'b1101111); 

    assign immediate =
        is_i ? {{20{instruction[31]}}, instruction[31:20]} :

        is_s ? {{20{instruction[31]}}, instruction[31:25], instruction[11:7]} :

        is_b ? {{19{instruction[31]}},
        instruction[31],
        instruction[7],
        instruction[30:25],
        instruction[11:8],
        1'b0} :

        is_u ? {instruction[31:12], 12'b0} :

        is_j ? {{11{instruction[31]}},
        instruction[31],
        instruction[19:12],
        instruction[20],
        instruction[30:21],
        1'b0} :

        {W{1'b0}};

endmodule

// Banco de Registradores
module registerfile
    #( parameter W = 32)
    ( 
        input  [4  :0] Read1, Read2, WriteReg, // Entrada de escolha dos registradores a ler e a escrever
        input  [W-1:0] WriteData, // Dado a ser escrito no registrador escolhido por WriteReg
        input  RegWrite, // Sinal de controle para habilitar a escrita no registrador escolhido por WriteReg
        output [W-1:0] Data1, Data2, // Saída de dados dos registradores lidos
        input clock
    );
    reg [W-1:0] registersBank [0:31]; // aqui, os dados serão armazenados
    integer i;
    initial begin
        for (i = 0; i < 32; i = i + 1) begin
            registersBank[i] = {W{1'b0}};
        end
    end
    always @(posedge clock) begin
        if (RegWrite && WriteReg != 0) begin
            registersBank[WriteReg] <= WriteData;
        end

    end
       
   assign Data1 = (Read1 == 5'b0) ? {W{1'b0}} : registersBank[Read1];   
   assign Data2 = (Read2 == 5'b0) ? {W{1'b0}} : registersBank[Read2];

endmodule






module polirv_sc_fd #(
    parameter W = 32, // Largura dos dados em bits
    parameter IM_ADR_WIDTH = 10,
    parameter RESET_ADDR = 32'h00000000
) (
    input          clk, rst, halt_i,
    input          branch, alu_src_a, alu_src_b, reg_write, jal, jalr,
    input  [1:0]   wb_sel,
    input  [3:0]   alu_op,
    input  [31:0]  im_data_i,
    input  [31:0]  dm_data_i,
    output [IM_ADR_WIDTH-1:0] im_addr_o,
    output [31:0]  instruction,
    output         zero,
    output [31:0]  alu_result_o,
    output [31:0]  rd2_o
);

    // ==========================================
    // Fios internos de interconexão
    // ==========================================
    wire [W-1:0] pc_current, pc_next, pc_plus4, pc_branch, rs1_immediate, pc_jalr;
    wire [W-1:0] rd1, rd2, imm_ext;
    wire [W-1:0] alu_a, alu_b, alu_result;
    wire [W-1:0] reg_write_data;
    wire         pc_src;
    wire         cout_pc4, cout_pcbranch, cout_rs1imm;
    wire [2:0] funct3;
    assign funct3 = instruction[14:12];
    wire greater;
    wire less;
    assign less = ~(zero | greater);
    
    wire branch_taken;
    assign branch_taken =
    (funct3 == 3'b000) ?  zero :            // beq
    (funct3 == 3'b001) ? ~zero :            // bne
    (funct3 == 3'b100) ?  less :     // blt
    (funct3 == 3'b101) ? ~less :     // bge
    (funct3 == 3'b110) ?  less :   // bltu
    (funct3 == 3'b111) ? ~less :   // bgeu
                         1'b0;

    // ==========================================
    // 1. Lógica do PC (Program Counter)
    // ==========================================
    
    // Somador: PC + 4
    adder_subtractor #(.WIDTH(W)) pc_adder_4 (
        .sub(1'b0),
        .A(pc_current), 
        .B(32'd4), 
        .result(pc_plus4),
        .cout(cout_pc4)
    );

    // Somador: PC + Imediato (O seu immgen já coloca o bit 0 no LSB para o tipo B, então não precisa de shift aqui)
    adder_subtractor #(.WIDTH(W)) pc_adder_branch (
        .sub(1'b0),
        .A(pc_current), 
        .B(imm_ext), 
        .result(pc_branch),
        .cout(cout_pcbranch)
    );

    // Somador: rs1 + Imediato
    adder_subtractor #(.WIDTH(W)) adder_rs1_immediate (
        .sub(1'b0),
        .A(rd1), 
        .B(imm_ext), 
        .result(rs1_immediate),
        .cout(cout_rs1imm)
    );


    assign pc_jalr = {rs1_immediate[31:1], 1'b0}; 
    assign pc_src = branch & branch_taken;
    assign pc_next = jalr ? pc_jalr :
                     jal ? pc_branch :
                     pc_src ? pc_branch : pc_plus4;


    // O Registrador PC
    pc #(.W(W), .RST_ADDR(RESET_ADDR)) pc_inst (
        .NextPC(pc_next), 
        .load(~halt_i), // Em processadores monociclo, o PC carrega um novo valor todo ciclo
        .PC(pc_current), 
        .clock(clk), 
        .reset(rst)
    );

    assign im_addr_o = pc_current[IM_ADR_WIDTH-1:0];
    assign instruction = im_data_i;

    // ==========================================
    // 3. Banco de Registradores
    // ==========================================
    registerfile #(.W(W)) regfile (
        .Read1(instruction[19:15]),  // rs1
        .Read2(instruction[24:20]),  // rs2
        .WriteReg(instruction[11:7]), // rd
        .WriteData(reg_write_data), 
        .RegWrite(reg_write & ~halt_i), 
        .Data1(rd1), 
        .Data2(rd2), 
        .clock(clk)
    );

    // ==========================================
    // 4. Extensor de Sinal (Immediate Generator)
    // ==========================================
    immgen #(.W(W)) ig (
        .instruction(instruction), 
        .immediate(imm_ext)
    );

    // ==========================================
    // 5. Unidade Lógica e Aritmética (ULA/ALU)
    // ==========================================

    // MUX da entrada A da ULA (rs1 ou PC)
    mux21 #(.W(W)) mux_alu_src_A (
        .A(rd1),      // Sel = 0 (Tipo R)
        .B(pc_current),  // Sel = 1 para auipc
        .Sel(alu_src_a), 
        .Y(alu_a)
    );
    
    // MUX da entrada B da ULA (Reg2 vs Imediato)
    mux21 #(.W(W)) mux_alu_src_B (
        .A(rd2),      
        .B(imm_ext),  
        .Sel(alu_src_b), 
        .Y(alu_b)
    );

    ALU alu_inst (
        .ALUOP(alu_op), 
        .A(alu_a), 
        .B(alu_b), 
        .result(alu_result), 
        .equal(zero),
        .greater(greater)
    );

    // ==========================================
    // 7. Lógica de Write Back (MUX Mem2Reg)
    // ==========================================
    // MUX que escolhe o que será escrito no registrador destino (rd)
    assign reg_write_data =
            (wb_sel == 2'b00) ? alu_result :
            (wb_sel == 2'b01) ? dm_data_i :
            (wb_sel == 2'b10) ? pc_plus4 :
                                imm_ext;

    assign alu_result_o = alu_result;
    assign rd2_o = rd2;


endmodule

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



module ALU (
    input [3:0] ALUOP,
    input [31:0] A,
    input [31:0] B,
    output [31:0] result,
    output equal,
    output greater
 );

wire sig, sub, mag_sig;

assign sub = ALUOP[3];
assign sig = ALUOP[3]; // Aluop most significant bit decides if the operations are signed (shift anf subtract)

assign mag_sig = (~ALUOP[2] | ~ALUOP[1]) & (~ALUOP[1] | ~ALUOP[0]);// mag_sig is separated because it needs the 3 leats significant bit to decide the signal (set and branch)

wire aux_eq, aux_gt, less_than;
assign less_than = ~(aux_eq | aux_gt); 


wire [31:0] result_addsub;
wire [31:0] result_shift;
wire [31:0] result_compare;
wire [31:0] result_xor;
wire [31:0] result_or;
wire [31:0] result_and;
wire cout_addsub;

adder_subtractor #(.WIDTH(32)) u0 (
    .sub(sub),
    .A(A),
    .B(B),
    .result(result_addsub),
    .cout(cout_addsub)
);


barrel_shifter u1 (
    .right(ALUOP[2]), // ALUOP[2] is 1 on the right shift funct3 and 0 on the left shift, so it controls
    .sig(sig),   
    .data(A),
    .offset(B[4:0]), 
    .shifted(result_shift)
);


mag_comparator #(.WIDTH(32)) u2 (
    .sig(mag_sig), 
    .A(A), 
    .B(B), 
    .AGTBO(aux_gt), 
    .AEQBO(aux_eq) 
);

assign equal = aux_eq;
assign greater = aux_gt;
assign result_compare = {31'b0, less_than};

assign result_xor = A ^ B;
assign result_or  = A | B;
assign result_and = A & B;


assign result =
    (ALUOP[2:0] == 3'b000) ? result_addsub :
    (ALUOP[2:0] == 3'b001) ? result_shift :
    (ALUOP[2:0] == 3'b010) ? result_compare :
    (ALUOP[2:0] == 3'b011) ? result_compare :
    (ALUOP[2:0] == 3'b100) ? result_xor :
    (ALUOP[2:0] == 3'b101) ? result_shift :
    (ALUOP[2:0] == 3'b110) ? result_or :
                             result_and;  // sel == 3'b111 


endmodule


module four_bit_adder(
    input [3:0] A,
    input [3:0] B,
    input cin,
    output[3:0] Sum,
    output cout
 );

 wire [2:0] carry;
 wire [3:0] prop; // propagate
 wire [3:0] gen; // generate 

 assign prop = A | B; // it was decided to use an or intead of a xor because it is faster 
 assign gen = A & B;    

 assign carry[0] = gen[0] | prop[0] & cin;
 assign carry[1] = gen[1] | prop[1] & (gen[0] | prop[0] & cin);
 assign carry[2] = gen[2] | prop[2] & (gen[1] | prop[1] & (gen[0] | prop[0] & cin));
 assign cout = gen[3] | prop[3] & (gen[2] | prop[2] & (gen[1] | prop[1] & (gen[0] | prop[0] & cin)));

 assign Sum[0] = cin ^ A[0] ^ B[0];
 assign Sum[1] = carry[0] ^ A[1] ^ B[1];
 assign Sum[2] = carry[1] ^ A[2] ^ B[2];
 assign Sum[3] = carry[2] ^ A[3] ^ B[3];

 endmodule 


module adder_subtractor #(parameter WIDTH = 32)(
    input sub,
    input [WIDTH - 1:0] A,
    input [WIDTH - 1:0] B,
    output [WIDTH - 1:0] result,
    output cout
);
    localparam size = WIDTH / 4;

    wire [size:0] carry;
    wire [WIDTH - 1:0] new_B;
    
    assign carry[0] = sub;
    assign new_B = sub ? (~B) : B; 

    generate 
        genvar i;
        for(i = 0; i < size; i = i + 1) begin : RIPPLE
            four_bit_adder ui (
                .A(A[(i*4)+3 : (i*4)]),
                .B(new_B[(i*4)+3 : (i*4)]),
                .cin(carry[i]),
                .Sum(result[(i*4)+3 : (i*4)]),
                .cout(carry[i+1])
            );
        end
    endgenerate 

    assign cout = carry[size];

endmodule





module agtb (
input wire AGTBI, 
input wire AEQBI, 
input wire A, 
input wire B, 
output wire AGTBO, 
output wire AEQBO 
);

wire C, D;
assign C = AEQBI;
assign D =  AGTBI;
assign  AEQBO = ~(A ^ B) & C;
assign  AGTBO = D| A&~B&C;

endmodule 



module barrel_shifter (
    input [31:0] data,
    input right, 
    input sig,   
    input [4:0] offset, 
    output [31:0] shifted
);


wire [31:0] reversed;

genvar i;
generate
    for(i = 0; i < 32; i = i + 1) begin : REVERSE
        assign reversed[i] = data[31 - i];
    end
endgenerate 

wire [31:0] rev_mux;
assign rev_mux = right ? data : reversed;  // this multiplexor decides between the reversed and original data, for left shifts the reversed is choosen 

wire extension;
assign extension =  data[31] & sig & right; // this wire allows to extend the signal if its shifting right and if it is signed, else it is zero 


//Now 5 muxes will be needed fot shifting

// shifts 1 bit
wire [31:0] shift_1;
assign shift_1 = offset[0] ? {extension, rev_mux[31:1]} : rev_mux;

// shifts 2 bits
wire [31:0] shift_2;
assign shift_2 = offset[1] ? {{2{extension}}, shift_1[31:2]} : shift_1;

// shifts 4 bits
wire [31:0] shift_4;
assign shift_4 = offset[2] ? {{4{extension}}, shift_2[31:4]} : shift_2;

// shifts 8 bits
wire [31:0] shift_8;
assign shift_8 = offset[3] ? {{8{extension}}, shift_4[31:8]} : shift_4;

// shifts 16 bits
wire [31:0] shift_16;
assign shift_16 = offset[4] ? {{16{extension}}, shift_8[31:16]} : shift_8;

wire [31:0] unreversed; // unreverses

genvar j;
generate
    for(j = 0; j < 32; j = j + 1) begin : UNREVERSE
        assign unreversed[j] = shift_16[31 - j];
    end
endgenerate 

assign shifted = right ? shift_16 : unreversed;

endmodule 

module mag_comparator #(parameter WIDTH = 32) (
    input wire sig, // when asserted it is signes (High-active)
    input wire [WIDTH-1:0] A, 
    input wire [WIDTH-1:0] B, 
    output wire AGTBO, 
    output wire AEQBO 
);

    wire [WIDTH:0] E; 
    wire [WIDTH:0] G;

    assign G[WIDTH] = 0;
    assign E[WIDTH] = 1;

    genvar i;
        generate
            for (i = WIDTH; i > 0; i = i - 1) begin : bit_loop
                agtb u(
                    .AGTBI(G[i]),
                    .AEQBI(E[i]),
                    .A(A[i-1]),
                    .B(B[i-1]),
                    .AGTBO(G[i-1]),
                    .AEQBO(E[i-1])
                );
            end
        endgenerate



    
    
    assign AEQBO = E[0];
    /*
     * A multiplexor decides what the output will be depending if it is signed. 
     * sig = 0, the outputs are what the comparator calculates 
     * sig = 1 and both most significant bits from A and B are equal, the outputs are what the comparator calculates 
     * sig = 1 and both most significant bits from A and B are different, the outputs are the value of negated most significant bit of A 
    */
    assign AGTBO = sig ? ((A[WIDTH-1] ^ B[WIDTH-1]) ? ~A[WIDTH-1] :  G[0]) : G[0];
    


endmodule 