module mux21
    #( parameter W = 32)
     ( input  [W-1:0] A, B,
       input  Sel,
       output [W-1:0] Y
     );
    assign Y = (Sel) ? B : A; // B é sel = 1 e A é sel = 0
endmodule
