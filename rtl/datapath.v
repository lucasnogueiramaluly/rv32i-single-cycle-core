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
