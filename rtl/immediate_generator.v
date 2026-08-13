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
