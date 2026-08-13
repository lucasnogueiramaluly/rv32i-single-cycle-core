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
