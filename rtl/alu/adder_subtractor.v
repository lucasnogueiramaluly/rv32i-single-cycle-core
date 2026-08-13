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
