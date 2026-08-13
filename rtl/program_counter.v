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
