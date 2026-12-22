// BCD ADDER 

`timescale 1ns / 1ps
// final BCD adder
module BCD_adder(
input [3:0] A, B,
output [3:0]S, R
);

wire [3:0]Z, D; // internal sum of 1st adder and D is +6
wire K, M, C_out ; // K is c4 and M is input for +6

// first adder 
full_4bit_adder FA1( .a(A) , .b(B), .z(Z), .C4(K) );

// combination ckt to check invalid case in BCD
ckt_ctrl Ckt(.x(Z), .k(K), .m(M));

// this is +6 stage if  case is invalid or M = 1;
assign  D[0] = 1'b0;
assign  D[3] = 1'b0;
assign D[1] = M;
assign D[2] = M;

// here adder add +6 in invalid for the unit digit of BCD
full_4bit_adder FA2( .a(Z) , .b(D), .z(S), .C4(C_out) );

// for the then digit output of BCD cause C_out = M ( K + Z3Z2 + Z3Z1 )
assign R[3:1] = 1'b0;
assign R[0] = M;

endmodule

 //4 bit carry lockhead adder
module full_4bit_adder(
input [3:0] a , b, 
 
output [3:0]z, 
output C4
 );
 wire [3:0] P, G;
 wire [3:0]C;
 assign C[0] = 1'b0;
 

assign P = a ^ b;
assign G = a & b;
// caarry lockhead generator 
assign C[1] = G[0] | ( P[0] & C[0]); 
assign C[2] = G[1] | ( G[0] & P[1]) | ( P[1] & P[0] & C[0]);
assign C[3] = G[2] | ( G[1] & P[2]) | (G[0] & P[2] & P[1]) | ( P[2] & P[1] & P[0] & C[0]); 
assign C4 = G[3] | ( G[2] & P[3]) | (G[1] & P[3] & P[2]) | (G[0] & P[3] & P[2] & P[1]) | (P[3]&P[2]&P[1]&P[0]&C[0]);

// 1st adder module
assign z = P^C;
endmodule


// this is combination ckt that will verify BCD bit.
module ckt_ctrl(
input [3:0]x,
input k,
output m
);
wire w1, w2;
assign w1 = x[3] & x[2];
assign w2 = x[3] & x[1];
assign m = k | w1 | w2;
endmodule 


// PARALLEL ADDER AND SUBTRACTOR

`timescale 1ns / 1ps
module bit4_add_sub(
input [3:0] A , B,
input M,                     // M = 0 for adder and M = 1 for subtractor
output [3:0] S, 
output C_out
    );
    wire [3:0]Z; 
    mode_ctrl M1(.x(B), .m(M) , .w(Z));
    
    // carry lockhead module
    full_4bit_adder FA1(.a(A), .b(Z), .C0(M), .z(S), .C4(C_out));
endmodule

//4 bit carry lockhead adder
module full_4bit_adder(
input [3:0] a , b, 
input C0, 
output [3:0]z, 
output C4
 );
 wire [3:0] P, G;
 wire [3:1]C;
 
assign P = a ^ b;
assign G = a & b;
// caarry lockhead generator 
assign C[1] = G[0] | ( P[0] & C0); 
assign C[2] = G[1] | ( G[0] & P[1]) | ( P[1] & P[0] & C0);
assign C[3] = G[2] | ( G[1] & P[2]) | (G[0] & P[2] & P[1]) | ( P[2] & P[1] & P[0] & C0); 
assign C4 = G[3] | ( G[2] & P[3]) | (G[1] & P[3] & P[2]) | (G[0] & P[3] & P[2] & P[1]) | (P[3]&P[2]&P[1]&P[0]&C0);

// 1st adder module
assign z[3:1] = P[3:1]^C[3:1];
assign z[0] = P [0] ^ C0;
endmodule

// mode control module 
module mode_ctrl(
  input [3:0]x,
  input m,
  output [3:0]w
);
assign w[0] = x[0] ^ m;
assign w[1] = x[1] ^ m;
assign w[2] = x[2] ^ m;
assign w[3] = x[3] ^ m;
endmodule 

// 4BIT MULTIPLIER 
module multiplier_4bit(
input [3:0] a , b ,
output [7:0] P
    );
    wire [3:0] x1, x2, x3, x4;
    wire [3:0]s1, s2;
    
    wire [6:0]p; // for product bit
    wire c1, c2, c6; //c6 for last cout
    
    // for 1st and 2nd row
     multi M1(.a(a) , .b(b[0]), .d(x1));
     assign p[0] = x1[0];
     multi M2(.a(a) , .b(b[1]), .d(x2));
      full_4bit_adder FA1(.y(x1[3:1]), .y3(0), .b(x2), .z(s1), .C4(c1) );
     assign p[1] = s1[0];
     
     // output of first two with 3rd row.
     multi M3(.a(a) , .b(b[2]), .d(x3));
     full_4bit_adder FA2(.y(s1[3:1]), .y3(c1), .b(x3), .z(s2), .C4(c2));
     assign p[2] = s2[0];
     
       // output of  3rd sum with 4th row.
     multi M4(.a(a) , .b(b[3]), .d(x4));
      full_4bit_adder FA3(.y(s2[3:1]), .y3(c2), .b(x4), .z(p[6:3]), .C4(c6));
      
      assign P = {c6 , p}; // is this the right way to concatinate...? 
      
endmodule 

// each bit multi 
module multi(
input [3:0]a,
input b,
output  [3:0]d
);
assign d = a & {4{b}};
endmodule

// adder module
module full_4bit_adder(
input [3:0] b,
input [2:0]y ,
input y3, 
output [3:0]z, 
output C4
 );
 wire [3:0]a;
 assign a[2:0] = y; // we have inputs of our choice. 
 assign a[3] = y3;
 
 wire [3:0] P, G;
 wire [3:0]C;
 //assign a[3] = 1'b0;
 assign C[0] = 1'b0;
 
assign P = a ^ b;
assign G = a & b;
// caarry lockhead generator 
assign C[1] = G[0] | ( P[0] & C[0]); 
assign C[2] = G[1] | ( G[0] & P[1]) | ( P[1] & P[0] & C[0]);
assign C[3] = G[2] | ( G[1] & P[2]) | (G[0] & P[2] & P[1]) | ( P[2] & P[1] & P[0] & C[0]); 
assign C4 = G[3] | ( G[2] & P[3]) | (G[1] & P[3] & P[2]) | (G[0] & P[3] & P[2] & P[1]) | (P[3]&P[2]&P[1]&P[0]&C[0]);

// 1st adder module
assign z = P^C;
endmodule