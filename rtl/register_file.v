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
