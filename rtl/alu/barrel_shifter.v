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
