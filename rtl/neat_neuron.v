// The neuron datapath as one combinational module: one adder for the row add (v + w, the weight sign-extended) and
// for the leak (v - (v >>> K1)), saturation at V_BITS bits, the fire bit of the leak cycle and the reset of a neuron
// that fired; d is the next membrane, zero in reset.
// In simulation it is the code at the end of this file. Under NEAT_SYNTH, for the shipped neurons (14-bit membranes,
// threshold 256, leak shifts 4, 5 and 6), it is the same logic as a netlist of sky130 drive-1 cells: the ABC script of
// LibreLane's default synthesis strategy (AREA 0) mapped the code onto a library of the drive-1 logic cells alone.
// pipeline/cells/ holds the scripts that made these netlists and the SAT proof that each one computes the code below
// for every input. Any other geometry falls back to the code.
module neat_nrn #(
  parameter integer K1     = 4,      // leak shift
  parameter integer V_BITS = 14,     // membrane width
  parameter integer TH_LOG = 8       // firing threshold 2^TH_LOG
)(
  input  wire [V_BITS-1:0] v,        // the membrane
  input  wire [7:0]        wr,       // the weight of the selected row (ROM column)
  input  wire [7:0]        wb,       // the session's bias byte
  input  wire              bias_q,   // this cycle adds the bias row
  input  wire              leak,     // this cycle is the leak / fire / reset cycle
  input  wire              reset,
  output wire [V_BITS-1:0] d,        // the next membrane
  output wire              fire
);
  generate
`ifdef NEAT_SYNTH
    if (V_BITS == 14 && TH_LOG == 8 && K1 == 4) begin : g_k4   // 108 cells
      wire n0, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22,
           n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43,
           n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54, n55, n56, n57, n58, n59, n60, n61, n62, n63, n64,
           n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85,
           n86, n87, n88, n89, n90, n91, n92;
      sky130_fd_sc_hd__inv_1 c0 (.A(v[8]), .Y(n0));
      sky130_fd_sc_hd__inv_1 c1 (.A(leak), .Y(n1));
      sky130_fd_sc_hd__and2_1 c2 (.A(n1), .B(bias_q), .X(n2));
      sky130_fd_sc_hd__nand2_1 c3 (.A(n2), .B(wb[7]), .Y(n3));
      sky130_fd_sc_hd__nor2_1 c4 (.A(bias_q), .B(leak), .Y(n4));
      sky130_fd_sc_hd__nand2_1 c5 (.A(n4), .B(wr[7]), .Y(n5));
      sky130_fd_sc_hd__and2_1 c6 (.A(n3), .B(n5), .X(n6));
      sky130_fd_sc_hd__o21ai_1 c7 (.A1(n1), .A2(v[11]), .B1(n6), .Y(n7));
      sky130_fd_sc_hd__a22oi_1 c8 (.A1(n4), .A2(wr[6]), .B1(n2), .B2(wb[6]), .Y(n8));
      sky130_fd_sc_hd__o21ai_1 c9 (.A1(n1), .A2(v[10]), .B1(n8), .Y(n9));
      sky130_fd_sc_hd__a22oi_1 c10 (.A1(n4), .A2(wr[5]), .B1(n2), .B2(wb[5]), .Y(n10));
      sky130_fd_sc_hd__o21ai_1 c11 (.A1(n1), .A2(v[9]), .B1(n10), .Y(n11));
      sky130_fd_sc_hd__a22oi_1 c12 (.A1(n4), .A2(wr[4]), .B1(n2), .B2(wb[4]), .Y(n12));
      sky130_fd_sc_hd__o21ai_1 c13 (.A1(n1), .A2(v[8]), .B1(n12), .Y(n13));
      sky130_fd_sc_hd__a22oi_1 c14 (.A1(n4), .A2(wr[3]), .B1(n2), .B2(wb[3]), .Y(n14));
      sky130_fd_sc_hd__o21ai_1 c15 (.A1(n1), .A2(v[7]), .B1(n14), .Y(n15));
      sky130_fd_sc_hd__a22oi_1 c16 (.A1(n4), .A2(wr[2]), .B1(n2), .B2(wb[2]), .Y(n16));
      sky130_fd_sc_hd__o21ai_1 c17 (.A1(n1), .A2(v[6]), .B1(n16), .Y(n17));
      sky130_fd_sc_hd__inv_1 c18 (.A(wb[0]), .Y(n18));
      sky130_fd_sc_hd__nor3_1 c19 (.A(bias_q), .B(leak), .C(wr[0]), .Y(n19));
      sky130_fd_sc_hd__a21oi_1 c20 (.A1(n2), .A2(n18), .B1(n19), .Y(n20));
      sky130_fd_sc_hd__or2_1 c21 (.A(v[4]), .B(n1), .X(n21));
      sky130_fd_sc_hd__nand2_1 c22 (.A(n20), .B(n21), .Y(n22));
      sky130_fd_sc_hd__or2_1 c23 (.A(v[0]), .B(n22), .X(n23));
      sky130_fd_sc_hd__and2_1 c24 (.A(n23), .B(n20), .X(n24));
      sky130_fd_sc_hd__a22oi_1 c25 (.A1(n4), .A2(wr[1]), .B1(n2), .B2(wb[1]), .Y(n25));
      sky130_fd_sc_hd__o21ai_1 c26 (.A1(n1), .A2(v[5]), .B1(n25), .Y(n26));
      sky130_fd_sc_hd__xor2_1 c27 (.A(v[1]), .B(n26), .X(n27));
      sky130_fd_sc_hd__nand2_1 c28 (.A(n24), .B(n27), .Y(n28));
      sky130_fd_sc_hd__xor2_1 c29 (.A(v[2]), .B(n17), .X(n29));
      sky130_fd_sc_hd__nand2_1 c30 (.A(n26), .B(v[1]), .Y(n30));
      sky130_fd_sc_hd__nand3_1 c31 (.A(n28), .B(n29), .C(n30), .Y(n31));
      sky130_fd_sc_hd__o21ai_1 c32 (.A1(v[2]), .A2(n17), .B1(n31), .Y(n32));
      sky130_fd_sc_hd__xor2_1 c33 (.A(v[3]), .B(n15), .X(n33));
      sky130_fd_sc_hd__nand2_1 c34 (.A(n32), .B(n33), .Y(n34));
      sky130_fd_sc_hd__o21ai_1 c35 (.A1(v[3]), .A2(n15), .B1(n34), .Y(n35));
      sky130_fd_sc_hd__xor2_1 c36 (.A(v[4]), .B(n13), .X(n36));
      sky130_fd_sc_hd__nand2_1 c37 (.A(n35), .B(n36), .Y(n37));
      sky130_fd_sc_hd__o21ai_1 c38 (.A1(v[4]), .A2(n13), .B1(n37), .Y(n38));
      sky130_fd_sc_hd__xor2_1 c39 (.A(v[5]), .B(n11), .X(n39));
      sky130_fd_sc_hd__nand2_1 c40 (.A(n38), .B(n39), .Y(n40));
      sky130_fd_sc_hd__o21ai_1 c41 (.A1(v[5]), .A2(n11), .B1(n40), .Y(n41));
      sky130_fd_sc_hd__xor2_1 c42 (.A(v[6]), .B(n9), .X(n42));
      sky130_fd_sc_hd__nand2_1 c43 (.A(n41), .B(n42), .Y(n43));
      sky130_fd_sc_hd__o21ai_1 c44 (.A1(v[6]), .A2(n9), .B1(n43), .Y(n44));
      sky130_fd_sc_hd__xor2_1 c45 (.A(v[7]), .B(n7), .X(n45));
      sky130_fd_sc_hd__nand2_1 c46 (.A(n44), .B(n45), .Y(n46));
      sky130_fd_sc_hd__o21ai_1 c47 (.A1(v[7]), .A2(n7), .B1(n46), .Y(n47));
      sky130_fd_sc_hd__or2_1 c48 (.A(n0), .B(n47), .X(n48));
      sky130_fd_sc_hd__nand2_1 c49 (.A(n47), .B(n0), .Y(n49));
      sky130_fd_sc_hd__nand2_1 c50 (.A(n48), .B(n49), .Y(n50));
      sky130_fd_sc_hd__nor2_1 c51 (.A(v[10]), .B(n50), .Y(n51));
      sky130_fd_sc_hd__nor3_1 c52 (.A(v[12]), .B(v[11]), .C(v[9]), .Y(n52));
      sky130_fd_sc_hd__a211oi_1 c53 (.A1(n51), .A2(n52), .B1(v[13]), .C1(n1), .Y(fire));
      sky130_fd_sc_hd__nand2_1 c54 (.A(n22), .B(v[0]), .Y(n53));
      sky130_fd_sc_hd__inv_1 c55 (.A(v[12]), .Y(n54));
      sky130_fd_sc_hd__inv_1 c56 (.A(n6), .Y(n55));
      sky130_fd_sc_hd__a21oi_1 c57 (.A1(leak), .A2(n54), .B1(n55), .Y(n56));
      sky130_fd_sc_hd__or2_1 c58 (.A(n56), .B(n50), .X(n57));
      sky130_fd_sc_hd__nand2_1 c59 (.A(n57), .B(n48), .Y(n58));
      sky130_fd_sc_hd__inv_1 c60 (.A(v[13]), .Y(n59));
      sky130_fd_sc_hd__a21oi_1 c61 (.A1(n59), .A2(leak), .B1(n55), .Y(n60));
      sky130_fd_sc_hd__and2_1 c62 (.A(n60), .B(v[9]), .X(n61));
      sky130_fd_sc_hd__and3_1 c63 (.A(n58), .B(v[10]), .C(n61), .X(n62));
      sky130_fd_sc_hd__nand2_1 c64 (.A(n62), .B(v[11]), .Y(n63));
      sky130_fd_sc_hd__nor3_1 c65 (.A(v[13]), .B(n54), .C(n63), .Y(n64));
      sky130_fd_sc_hd__inv_1 c66 (.A(n64), .Y(n65));
      sky130_fd_sc_hd__nor3_1 c67 (.A(v[9]), .B(n60), .C(n58), .Y(n66));
      sky130_fd_sc_hd__inv_1 c68 (.A(v[10]), .Y(n67));
      sky130_fd_sc_hd__nand2_1 c69 (.A(n66), .B(n67), .Y(n68));
      sky130_fd_sc_hd__o21ai_1 c70 (.A1(v[11]), .A2(n68), .B1(n63), .Y(n69));
      sky130_fd_sc_hd__nand2_1 c71 (.A(n69), .B(n54), .Y(n70));
      sky130_fd_sc_hd__nand2_1 c72 (.A(n63), .B(n60), .Y(n71));
      sky130_fd_sc_hd__nand2_1 c73 (.A(n70), .B(n71), .Y(n72));
      sky130_fd_sc_hd__nor2_1 c74 (.A(n59), .B(n6), .Y(n73));
      sky130_fd_sc_hd__a211o_1 c75 (.A1(n72), .A2(n73), .B1(reset), .C1(fire), .X(n74));
      sky130_fd_sc_hd__a31oi_1 c76 (.A1(n23), .A2(n53), .A3(n65), .B1(n74), .Y(d[0]));
      sky130_fd_sc_hd__xnor2_1 c77 (.A(n27), .B(n24), .Y(n75));
      sky130_fd_sc_hd__a21oi_1 c78 (.A1(n65), .A2(n75), .B1(n74), .Y(d[1]));
      sky130_fd_sc_hd__a21o_1 c79 (.A1(n28), .A2(n30), .B1(n29), .X(n76));
      sky130_fd_sc_hd__a31oi_1 c80 (.A1(n31), .A2(n65), .A3(n76), .B1(n74), .Y(d[2]));
      sky130_fd_sc_hd__or2_1 c81 (.A(n33), .B(n32), .X(n77));
      sky130_fd_sc_hd__a31oi_1 c82 (.A1(n34), .A2(n65), .A3(n77), .B1(n74), .Y(d[3]));
      sky130_fd_sc_hd__or2_1 c83 (.A(n36), .B(n35), .X(n78));
      sky130_fd_sc_hd__a31oi_1 c84 (.A1(n37), .A2(n65), .A3(n78), .B1(n74), .Y(d[4]));
      sky130_fd_sc_hd__or2_1 c85 (.A(n39), .B(n38), .X(n79));
      sky130_fd_sc_hd__a31oi_1 c86 (.A1(n40), .A2(n65), .A3(n79), .B1(n74), .Y(d[5]));
      sky130_fd_sc_hd__or2_1 c87 (.A(n42), .B(n41), .X(n80));
      sky130_fd_sc_hd__a31oi_1 c88 (.A1(n43), .A2(n65), .A3(n80), .B1(n74), .Y(d[6]));
      sky130_fd_sc_hd__or2_1 c89 (.A(n45), .B(n44), .X(n81));
      sky130_fd_sc_hd__a31oi_1 c90 (.A1(n46), .A2(n65), .A3(n81), .B1(n74), .Y(d[7]));
      sky130_fd_sc_hd__nand2_1 c91 (.A(n50), .B(n56), .Y(n82));
      sky130_fd_sc_hd__a21oi_1 c92 (.A1(n57), .A2(n82), .B1(n64), .Y(n83));
      sky130_fd_sc_hd__nor2_1 c93 (.A(n83), .B(n74), .Y(d[8]));
      sky130_fd_sc_hd__nor2_1 c94 (.A(v[9]), .B(n60), .Y(n84));
      sky130_fd_sc_hd__nor2_1 c95 (.A(n84), .B(n61), .Y(n85));
      sky130_fd_sc_hd__xor2_1 c96 (.A(n85), .B(n58), .X(n86));
      sky130_fd_sc_hd__a21oi_1 c97 (.A1(n65), .A2(n86), .B1(n74), .Y(d[9]));
      sky130_fd_sc_hd__a21oi_1 c98 (.A1(n58), .A2(n61), .B1(n66), .Y(n87));
      sky130_fd_sc_hd__xor2_1 c99 (.A(v[10]), .B(n87), .X(n88));
      sky130_fd_sc_hd__a21oi_1 c100 (.A1(n65), .A2(n88), .B1(n74), .Y(d[10]));
      sky130_fd_sc_hd__a21oi_1 c101 (.A1(n66), .A2(n67), .B1(n62), .Y(n89));
      sky130_fd_sc_hd__xor2_1 c102 (.A(v[11]), .B(n89), .X(n90));
      sky130_fd_sc_hd__a21oi_1 c103 (.A1(n65), .A2(n90), .B1(n74), .Y(d[11]));
      sky130_fd_sc_hd__or2_1 c104 (.A(n54), .B(n69), .X(n91));
      sky130_fd_sc_hd__a31oi_1 c105 (.A1(n70), .A2(n65), .A3(n91), .B1(n74), .Y(d[12]));
      sky130_fd_sc_hd__nor2_1 c106 (.A(n73), .B(n72), .Y(n92));
      sky130_fd_sc_hd__a211oi_1 c107 (.A1(n59), .A2(n6), .B1(reset), .C1(n92), .Y(d[13]));
    end else if (V_BITS == 14 && TH_LOG == 8 && K1 == 5) begin : g_k5   // 110 cells
      wire n0, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22,
           n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43,
           n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54, n55, n56, n57, n58, n59, n60, n61, n62, n63, n64,
           n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85,
           n86, n87, n88, n89, n90, n91, n92, n93, n94;
      sky130_fd_sc_hd__inv_1 c0 (.A(v[13]), .Y(n0));
      sky130_fd_sc_hd__nand2_1 c1 (.A(n0), .B(leak), .Y(n1));
      sky130_fd_sc_hd__nor4_1 c2 (.A(v[12]), .B(v[11]), .C(v[10]), .D(v[9]), .Y(n2));
      sky130_fd_sc_hd__inv_1 c3 (.A(n2), .Y(n3));
      sky130_fd_sc_hd__inv_1 c4 (.A(v[8]), .Y(n4));
      sky130_fd_sc_hd__inv_1 c5 (.A(leak), .Y(n5));
      sky130_fd_sc_hd__nor2_1 c6 (.A(bias_q), .B(leak), .Y(n6));
      sky130_fd_sc_hd__inv_1 c7 (.A(bias_q), .Y(n7));
      sky130_fd_sc_hd__nor2_1 c8 (.A(leak), .B(n7), .Y(n8));
      sky130_fd_sc_hd__a22oi_1 c9 (.A1(n6), .A2(wr[6]), .B1(n8), .B2(wb[6]), .Y(n9));
      sky130_fd_sc_hd__o21ai_1 c10 (.A1(n5), .A2(v[11]), .B1(n9), .Y(n10));
      sky130_fd_sc_hd__a22oi_1 c11 (.A1(n6), .A2(wr[5]), .B1(n8), .B2(wb[5]), .Y(n11));
      sky130_fd_sc_hd__o21ai_1 c12 (.A1(n5), .A2(v[10]), .B1(n11), .Y(n12));
      sky130_fd_sc_hd__a22oi_1 c13 (.A1(n6), .A2(wr[4]), .B1(n8), .B2(wb[4]), .Y(n13));
      sky130_fd_sc_hd__o21ai_1 c14 (.A1(n5), .A2(v[9]), .B1(n13), .Y(n14));
      sky130_fd_sc_hd__a22oi_1 c15 (.A1(n6), .A2(wr[3]), .B1(n8), .B2(wb[3]), .Y(n15));
      sky130_fd_sc_hd__o21ai_1 c16 (.A1(n5), .A2(v[8]), .B1(n15), .Y(n16));
      sky130_fd_sc_hd__a22oi_1 c17 (.A1(n6), .A2(wr[2]), .B1(n8), .B2(wb[2]), .Y(n17));
      sky130_fd_sc_hd__o21ai_1 c18 (.A1(n5), .A2(v[7]), .B1(n17), .Y(n18));
      sky130_fd_sc_hd__nor2_1 c19 (.A(v[6]), .B(n5), .Y(n19));
      sky130_fd_sc_hd__a221oi_1 c20 (.A1(n6), .A2(wr[1]), .B1(n8), .B2(wb[1]), .C1(n19), .Y(n20));
      sky130_fd_sc_hd__nor2_1 c21 (.A(v[5]), .B(n5), .Y(n21));
      sky130_fd_sc_hd__inv_1 c22 (.A(n6), .Y(n22));
      sky130_fd_sc_hd__inv_1 c23 (.A(n8), .Y(n23));
      sky130_fd_sc_hd__o22ai_1 c24 (.A1(wr[0]), .A2(n22), .B1(wb[0]), .B2(n23), .Y(n24));
      sky130_fd_sc_hd__o21bai_1 c25 (.A1(v[0]), .A2(n21), .B1_N(n24), .Y(n25));
      sky130_fd_sc_hd__xnor2_1 c26 (.A(n20), .B(n25), .Y(n26));
      sky130_fd_sc_hd__nand2_1 c27 (.A(n25), .B(n20), .Y(n27));
      sky130_fd_sc_hd__o21ai_1 c28 (.A1(v[1]), .A2(n26), .B1(n27), .Y(n28));
      sky130_fd_sc_hd__xor2_1 c29 (.A(v[2]), .B(n18), .X(n29));
      sky130_fd_sc_hd__nand2_1 c30 (.A(n28), .B(n29), .Y(n30));
      sky130_fd_sc_hd__o21ai_1 c31 (.A1(v[2]), .A2(n18), .B1(n30), .Y(n31));
      sky130_fd_sc_hd__xor2_1 c32 (.A(v[3]), .B(n16), .X(n32));
      sky130_fd_sc_hd__nand2_1 c33 (.A(n31), .B(n32), .Y(n33));
      sky130_fd_sc_hd__o21ai_1 c34 (.A1(v[3]), .A2(n16), .B1(n33), .Y(n34));
      sky130_fd_sc_hd__xor2_1 c35 (.A(v[4]), .B(n14), .X(n35));
      sky130_fd_sc_hd__nand2_1 c36 (.A(n34), .B(n35), .Y(n36));
      sky130_fd_sc_hd__o21ai_1 c37 (.A1(v[4]), .A2(n14), .B1(n36), .Y(n37));
      sky130_fd_sc_hd__xor2_1 c38 (.A(v[5]), .B(n12), .X(n38));
      sky130_fd_sc_hd__nand2_1 c39 (.A(n37), .B(n38), .Y(n39));
      sky130_fd_sc_hd__o21ai_1 c40 (.A1(v[5]), .A2(n12), .B1(n39), .Y(n40));
      sky130_fd_sc_hd__xor2_1 c41 (.A(v[6]), .B(n10), .X(n41));
      sky130_fd_sc_hd__nand2_1 c42 (.A(n40), .B(n41), .Y(n42));
      sky130_fd_sc_hd__o21ai_1 c43 (.A1(v[6]), .A2(n10), .B1(n42), .Y(n43));
      sky130_fd_sc_hd__inv_1 c44 (.A(v[7]), .Y(n44));
      sky130_fd_sc_hd__inv_1 c45 (.A(v[12]), .Y(n45));
      sky130_fd_sc_hd__nand2_1 c46 (.A(n8), .B(wb[7]), .Y(n46));
      sky130_fd_sc_hd__nand2_1 c47 (.A(n6), .B(wr[7]), .Y(n47));
      sky130_fd_sc_hd__and2_1 c48 (.A(n46), .B(n47), .X(n48));
      sky130_fd_sc_hd__inv_1 c49 (.A(n48), .Y(n49));
      sky130_fd_sc_hd__a21oi_1 c50 (.A1(leak), .A2(n45), .B1(n49), .Y(n50));
      sky130_fd_sc_hd__xor2_1 c51 (.A(n44), .B(n50), .X(n51));
      sky130_fd_sc_hd__nand2_1 c52 (.A(n43), .B(n51), .Y(n52));
      sky130_fd_sc_hd__nand2_1 c53 (.A(n50), .B(n44), .Y(n53));
      sky130_fd_sc_hd__nand2_1 c54 (.A(n52), .B(n53), .Y(n54));
      sky130_fd_sc_hd__nor2_1 c55 (.A(n4), .B(n54), .Y(n55));
      sky130_fd_sc_hd__nor2_1 c56 (.A(n3), .B(n55), .Y(n56));
      sky130_fd_sc_hd__nor2_1 c57 (.A(n1), .B(n56), .Y(fire));
      sky130_fd_sc_hd__inv_1 c58 (.A(v[9]), .Y(n57));
      sky130_fd_sc_hd__nand2_1 c59 (.A(n55), .B(n48), .Y(n58));
      sky130_fd_sc_hd__nor2_1 c60 (.A(n57), .B(n58), .Y(n59));
      sky130_fd_sc_hd__nand3_1 c61 (.A(n59), .B(v[11]), .C(v[10]), .Y(n60));
      sky130_fd_sc_hd__nor2_1 c62 (.A(n45), .B(n60), .Y(n61));
      sky130_fd_sc_hd__nand2_1 c63 (.A(n61), .B(n0), .Y(n62));
      sky130_fd_sc_hd__nor2_1 c64 (.A(n21), .B(n24), .Y(n63));
      sky130_fd_sc_hd__xnor2_1 c65 (.A(v[0]), .B(n63), .Y(n64));
      sky130_fd_sc_hd__inv_1 c66 (.A(fire), .Y(n65));
      sky130_fd_sc_hd__inv_1 c67 (.A(reset), .Y(n66));
      sky130_fd_sc_hd__nand3_1 c68 (.A(n54), .B(n4), .C(n49), .Y(n67));
      sky130_fd_sc_hd__nor2_1 c69 (.A(n3), .B(n67), .Y(n68));
      sky130_fd_sc_hd__nand2_1 c70 (.A(n68), .B(v[13]), .Y(n69));
      sky130_fd_sc_hd__nand3_1 c71 (.A(n65), .B(n66), .C(n69), .Y(n70));
      sky130_fd_sc_hd__a21oi_1 c72 (.A1(n62), .A2(n64), .B1(n70), .Y(d[0]));
      sky130_fd_sc_hd__xor2_1 c73 (.A(v[1]), .B(n26), .X(n71));
      sky130_fd_sc_hd__a21oi_1 c74 (.A1(n62), .A2(n71), .B1(n70), .Y(d[1]));
      sky130_fd_sc_hd__or2_1 c75 (.A(n29), .B(n28), .X(n72));
      sky130_fd_sc_hd__a31oi_1 c76 (.A1(n62), .A2(n30), .A3(n72), .B1(n70), .Y(d[2]));
      sky130_fd_sc_hd__or2_1 c77 (.A(n32), .B(n31), .X(n73));
      sky130_fd_sc_hd__a31oi_1 c78 (.A1(n62), .A2(n33), .A3(n73), .B1(n70), .Y(d[3]));
      sky130_fd_sc_hd__or2_1 c79 (.A(n35), .B(n34), .X(n74));
      sky130_fd_sc_hd__a31oi_1 c80 (.A1(n62), .A2(n36), .A3(n74), .B1(n70), .Y(d[4]));
      sky130_fd_sc_hd__or2_1 c81 (.A(n38), .B(n37), .X(n75));
      sky130_fd_sc_hd__a31oi_1 c82 (.A1(n62), .A2(n39), .A3(n75), .B1(n70), .Y(d[5]));
      sky130_fd_sc_hd__or2_1 c83 (.A(n41), .B(n40), .X(n76));
      sky130_fd_sc_hd__a31oi_1 c84 (.A1(n62), .A2(n42), .A3(n76), .B1(n70), .Y(d[6]));
      sky130_fd_sc_hd__or2_1 c85 (.A(n51), .B(n43), .X(n77));
      sky130_fd_sc_hd__a31oi_1 c86 (.A1(n62), .A2(n52), .A3(n77), .B1(n70), .Y(d[7]));
      sky130_fd_sc_hd__nand2_1 c87 (.A(n48), .B(n1), .Y(n78));
      sky130_fd_sc_hd__xor2_1 c88 (.A(n4), .B(n78), .X(n79));
      sky130_fd_sc_hd__nor2_1 c89 (.A(n79), .B(n54), .Y(n80));
      sky130_fd_sc_hd__inv_1 c90 (.A(n70), .Y(n81));
      sky130_fd_sc_hd__nand2_1 c91 (.A(n54), .B(n79), .Y(n82));
      sky130_fd_sc_hd__nand2_1 c92 (.A(n81), .B(n82), .Y(n83));
      sky130_fd_sc_hd__a21oi_1 c93 (.A1(n62), .A2(n80), .B1(n83), .Y(d[8]));
      sky130_fd_sc_hd__nand2_1 c94 (.A(n58), .B(n67), .Y(n84));
      sky130_fd_sc_hd__xor2_1 c95 (.A(n57), .B(n84), .X(n85));
      sky130_fd_sc_hd__a21oi_1 c96 (.A1(n62), .A2(n85), .B1(n70), .Y(d[9]));
      sky130_fd_sc_hd__o21bai_1 c97 (.A1(v[9]), .A2(n67), .B1_N(n59), .Y(n86));
      sky130_fd_sc_hd__o21ai_1 c98 (.A1(v[10]), .A2(n86), .B1(n81), .Y(n87));
      sky130_fd_sc_hd__a31oi_1 c99 (.A1(n62), .A2(v[10]), .A3(n86), .B1(n87), .Y(d[10]));
      sky130_fd_sc_hd__or3_1 c100 (.A(v[10]), .B(v[9]), .C(n67), .X(n88));
      sky130_fd_sc_hd__nand2_1 c101 (.A(n59), .B(v[10]), .Y(n89));
      sky130_fd_sc_hd__nand2_1 c102 (.A(n88), .B(n89), .Y(n90));
      sky130_fd_sc_hd__o21ai_1 c103 (.A1(v[11]), .A2(n90), .B1(n81), .Y(n91));
      sky130_fd_sc_hd__a31oi_1 c104 (.A1(n62), .A2(v[11]), .A3(n90), .B1(n91), .Y(d[11]));
      sky130_fd_sc_hd__o21ai_1 c105 (.A1(v[11]), .A2(n88), .B1(n60), .Y(n92));
      sky130_fd_sc_hd__o21ai_1 c106 (.A1(v[12]), .A2(n92), .B1(n81), .Y(n93));
      sky130_fd_sc_hd__a31oi_1 c107 (.A1(v[12]), .A2(n62), .A3(n92), .B1(n93), .Y(d[12]));
      sky130_fd_sc_hd__nor2_1 c108 (.A(v[13]), .B(n68), .Y(n94));
      sky130_fd_sc_hd__nor3_1 c109 (.A(reset), .B(n94), .C(n61), .Y(d[13]));
    end else if (V_BITS == 14 && TH_LOG == 8 && K1 == 6) begin : g_k6   // 111 cells
      wire n0, n1, n2, n3, n4, n5, n6, n7, n8, n9, n10, n11, n12, n13, n14, n15, n16, n17, n18, n19, n20, n21, n22,
           n23, n24, n25, n26, n27, n28, n29, n30, n31, n32, n33, n34, n35, n36, n37, n38, n39, n40, n41, n42, n43,
           n44, n45, n46, n47, n48, n49, n50, n51, n52, n53, n54, n55, n56, n57, n58, n59, n60, n61, n62, n63, n64,
           n65, n66, n67, n68, n69, n70, n71, n72, n73, n74, n75, n76, n77, n78, n79, n80, n81, n82, n83, n84, n85,
           n86, n87, n88, n89, n90, n91, n92, n93, n94, n95;
      sky130_fd_sc_hd__nor4_1 c0 (.A(v[12]), .B(v[11]), .C(v[10]), .D(v[9]), .Y(n0));
      sky130_fd_sc_hd__inv_1 c1 (.A(n0), .Y(n1));
      sky130_fd_sc_hd__inv_1 c2 (.A(v[5]), .Y(n2));
      sky130_fd_sc_hd__inv_1 c3 (.A(leak), .Y(n3));
      sky130_fd_sc_hd__nand2_1 c4 (.A(n3), .B(bias_q), .Y(n4));
      sky130_fd_sc_hd__nor2_1 c5 (.A(bias_q), .B(leak), .Y(n5));
      sky130_fd_sc_hd__inv_1 c6 (.A(n5), .Y(n6));
      sky130_fd_sc_hd__nand2_1 c7 (.A(leak), .B(v[11]), .Y(n7));
      sky130_fd_sc_hd__o221ai_1 c8 (.A1(wb[5]), .A2(n4), .B1(wr[5]), .B2(n6), .C1(n7), .Y(n8));
      sky130_fd_sc_hd__inv_1 c9 (.A(v[4]), .Y(n9));
      sky130_fd_sc_hd__nand2_1 c10 (.A(leak), .B(v[10]), .Y(n10));
      sky130_fd_sc_hd__o221ai_1 c11 (.A1(wb[4]), .A2(n4), .B1(wr[4]), .B2(n6), .C1(n10), .Y(n11));
      sky130_fd_sc_hd__inv_1 c12 (.A(v[3]), .Y(n12));
      sky130_fd_sc_hd__nand2_1 c13 (.A(leak), .B(v[9]), .Y(n13));
      sky130_fd_sc_hd__o221ai_1 c14 (.A1(wb[3]), .A2(n4), .B1(wr[3]), .B2(n6), .C1(n13), .Y(n14));
      sky130_fd_sc_hd__inv_1 c15 (.A(v[2]), .Y(n15));
      sky130_fd_sc_hd__nand2_1 c16 (.A(leak), .B(v[8]), .Y(n16));
      sky130_fd_sc_hd__o221ai_1 c17 (.A1(wb[2]), .A2(n4), .B1(wr[2]), .B2(n6), .C1(n16), .Y(n17));
      sky130_fd_sc_hd__nand2_1 c18 (.A(leak), .B(v[7]), .Y(n18));
      sky130_fd_sc_hd__o221a_1 c19 (.A1(wb[1]), .A2(n4), .B1(wr[1]), .B2(n6), .C1(n18), .X(n19));
      sky130_fd_sc_hd__inv_1 c20 (.A(v[6]), .Y(n20));
      sky130_fd_sc_hd__o22ai_1 c21 (.A1(wb[0]), .A2(n4), .B1(wr[0]), .B2(n6), .Y(n21));
      sky130_fd_sc_hd__a21oi_1 c22 (.A1(leak), .A2(n20), .B1(n21), .Y(n22));
      sky130_fd_sc_hd__inv_1 c23 (.A(v[0]), .Y(n23));
      sky130_fd_sc_hd__a21oi_1 c24 (.A1(n22), .A2(n23), .B1(n21), .Y(n24));
      sky130_fd_sc_hd__or2_1 c25 (.A(n19), .B(n24), .X(n25));
      sky130_fd_sc_hd__nand2_1 c26 (.A(n24), .B(n19), .Y(n26));
      sky130_fd_sc_hd__and2_1 c27 (.A(n25), .B(n26), .X(n27));
      sky130_fd_sc_hd__inv_1 c28 (.A(n27), .Y(n28));
      sky130_fd_sc_hd__o21ai_1 c29 (.A1(v[1]), .A2(n28), .B1(n25), .Y(n29));
      sky130_fd_sc_hd__inv_1 c30 (.A(n29), .Y(n30));
      sky130_fd_sc_hd__xor2_1 c31 (.A(n15), .B(n17), .X(n31));
      sky130_fd_sc_hd__nand2_1 c32 (.A(n30), .B(n31), .Y(n32));
      sky130_fd_sc_hd__o21ai_1 c33 (.A1(n15), .A2(n17), .B1(n32), .Y(n33));
      sky130_fd_sc_hd__xor2_1 c34 (.A(n12), .B(n14), .X(n34));
      sky130_fd_sc_hd__nand2_1 c35 (.A(n33), .B(n34), .Y(n35));
      sky130_fd_sc_hd__o21ai_1 c36 (.A1(n12), .A2(n14), .B1(n35), .Y(n36));
      sky130_fd_sc_hd__xor2_1 c37 (.A(n9), .B(n11), .X(n37));
      sky130_fd_sc_hd__nand2_1 c38 (.A(n36), .B(n37), .Y(n38));
      sky130_fd_sc_hd__o21ai_1 c39 (.A1(n9), .A2(n11), .B1(n38), .Y(n39));
      sky130_fd_sc_hd__xor2_1 c40 (.A(n2), .B(n8), .X(n40));
      sky130_fd_sc_hd__nand2_1 c41 (.A(n39), .B(n40), .Y(n41));
      sky130_fd_sc_hd__o21ai_1 c42 (.A1(n2), .A2(n8), .B1(n41), .Y(n42));
      sky130_fd_sc_hd__nand2_1 c43 (.A(leak), .B(v[12]), .Y(n43));
      sky130_fd_sc_hd__o221ai_1 c44 (.A1(wb[6]), .A2(n4), .B1(wr[6]), .B2(n6), .C1(n43), .Y(n44));
      sky130_fd_sc_hd__xor2_1 c45 (.A(n20), .B(n44), .X(n45));
      sky130_fd_sc_hd__nand2_1 c46 (.A(n42), .B(n45), .Y(n46));
      sky130_fd_sc_hd__or2_1 c47 (.A(n20), .B(n44), .X(n47));
      sky130_fd_sc_hd__nand2_1 c48 (.A(n46), .B(n47), .Y(n48));
      sky130_fd_sc_hd__inv_1 c49 (.A(n4), .Y(n49));
      sky130_fd_sc_hd__nor2_1 c50 (.A(v[13]), .B(n3), .Y(n50));
      sky130_fd_sc_hd__a221oi_1 c51 (.A1(n5), .A2(wr[7]), .B1(n49), .B2(wb[7]), .C1(n50), .Y(n51));
      sky130_fd_sc_hd__and2_1 c52 (.A(n51), .B(v[7]), .X(n52));
      sky130_fd_sc_hd__nand2_1 c53 (.A(n48), .B(n52), .Y(n53));
      sky130_fd_sc_hd__nor2_1 c54 (.A(v[7]), .B(n51), .Y(n54));
      sky130_fd_sc_hd__nand3_1 c55 (.A(n46), .B(n54), .C(n47), .Y(n55));
      sky130_fd_sc_hd__nand2_1 c56 (.A(n53), .B(n55), .Y(n56));
      sky130_fd_sc_hd__xor2_1 c57 (.A(v[8]), .B(n56), .X(n57));
      sky130_fd_sc_hd__o21ai_1 c58 (.A1(n1), .A2(n57), .B1(n50), .Y(n58));
      sky130_fd_sc_hd__inv_1 c59 (.A(n58), .Y(fire));
      sky130_fd_sc_hd__inv_1 c60 (.A(v[10]), .Y(n59));
      sky130_fd_sc_hd__inv_1 c61 (.A(v[9]), .Y(n60));
      sky130_fd_sc_hd__nand3_1 c62 (.A(n48), .B(v[8]), .C(n52), .Y(n61));
      sky130_fd_sc_hd__nor2_1 c63 (.A(n60), .B(n61), .Y(n62));
      sky130_fd_sc_hd__inv_1 c64 (.A(n62), .Y(n63));
      sky130_fd_sc_hd__nor2_1 c65 (.A(n59), .B(n63), .Y(n64));
      sky130_fd_sc_hd__nand3_1 c66 (.A(n64), .B(v[12]), .C(v[11]), .Y(n65));
      sky130_fd_sc_hd__nor2_1 c67 (.A(v[13]), .B(n65), .Y(n66));
      sky130_fd_sc_hd__inv_1 c68 (.A(n66), .Y(n67));
      sky130_fd_sc_hd__nand2_1 c69 (.A(n22), .B(n23), .Y(n68));
      sky130_fd_sc_hd__or2_1 c70 (.A(n23), .B(n22), .X(n69));
      sky130_fd_sc_hd__nor2_1 c71 (.A(v[8]), .B(n55), .Y(n70));
      sky130_fd_sc_hd__inv_1 c72 (.A(n70), .Y(n71));
      sky130_fd_sc_hd__nor2_1 c73 (.A(n1), .B(n71), .Y(n72));
      sky130_fd_sc_hd__a21oi_1 c74 (.A1(n72), .A2(v[13]), .B1(reset), .Y(n73));
      sky130_fd_sc_hd__nand2_1 c75 (.A(n58), .B(n73), .Y(n74));
      sky130_fd_sc_hd__a31oi_1 c76 (.A1(n67), .A2(n68), .A3(n69), .B1(n74), .Y(d[0]));
      sky130_fd_sc_hd__xnor2_1 c77 (.A(v[1]), .B(n27), .Y(n75));
      sky130_fd_sc_hd__a21oi_1 c78 (.A1(n67), .A2(n75), .B1(n74), .Y(d[1]));
      sky130_fd_sc_hd__xor2_1 c79 (.A(n31), .B(n29), .X(n76));
      sky130_fd_sc_hd__a21oi_1 c80 (.A1(n67), .A2(n76), .B1(n74), .Y(d[2]));
      sky130_fd_sc_hd__xnor2_1 c81 (.A(n34), .B(n33), .Y(n77));
      sky130_fd_sc_hd__a21oi_1 c82 (.A1(n67), .A2(n77), .B1(n74), .Y(d[3]));
      sky130_fd_sc_hd__xnor2_1 c83 (.A(n37), .B(n36), .Y(n78));
      sky130_fd_sc_hd__a21oi_1 c84 (.A1(n67), .A2(n78), .B1(n74), .Y(d[4]));
      sky130_fd_sc_hd__xnor2_1 c85 (.A(n40), .B(n39), .Y(n79));
      sky130_fd_sc_hd__a21oi_1 c86 (.A1(n67), .A2(n79), .B1(n74), .Y(d[5]));
      sky130_fd_sc_hd__xnor2_1 c87 (.A(n45), .B(n42), .Y(n80));
      sky130_fd_sc_hd__a21oi_1 c88 (.A1(n67), .A2(n80), .B1(n74), .Y(d[6]));
      sky130_fd_sc_hd__nor2_1 c89 (.A(n54), .B(n52), .Y(n81));
      sky130_fd_sc_hd__xor2_1 c90 (.A(n81), .B(n48), .X(n82));
      sky130_fd_sc_hd__a21oi_1 c91 (.A1(n67), .A2(n82), .B1(n74), .Y(d[7]));
      sky130_fd_sc_hd__nor2_1 c92 (.A(n57), .B(n66), .Y(n83));
      sky130_fd_sc_hd__nor2_1 c93 (.A(n74), .B(n83), .Y(d[8]));
      sky130_fd_sc_hd__nand2_1 c94 (.A(n71), .B(n61), .Y(n84));
      sky130_fd_sc_hd__xor2_1 c95 (.A(n60), .B(n84), .X(n85));
      sky130_fd_sc_hd__a21oi_1 c96 (.A1(n67), .A2(n85), .B1(n74), .Y(d[9]));
      sky130_fd_sc_hd__nor2_1 c97 (.A(v[9]), .B(n71), .Y(n86));
      sky130_fd_sc_hd__nor2_1 c98 (.A(n62), .B(n86), .Y(n87));
      sky130_fd_sc_hd__xor2_1 c99 (.A(v[10]), .B(n87), .X(n88));
      sky130_fd_sc_hd__a21oi_1 c100 (.A1(n67), .A2(n88), .B1(n74), .Y(d[10]));
      sky130_fd_sc_hd__nand2_1 c101 (.A(n86), .B(n59), .Y(n89));
      sky130_fd_sc_hd__o21ai_1 c102 (.A1(n59), .A2(n63), .B1(n89), .Y(n90));
      sky130_fd_sc_hd__xnor2_1 c103 (.A(v[11]), .B(n90), .Y(n91));
      sky130_fd_sc_hd__a21oi_1 c104 (.A1(n91), .A2(n67), .B1(n74), .Y(d[11]));
      sky130_fd_sc_hd__nand2_1 c105 (.A(n64), .B(v[11]), .Y(n92));
      sky130_fd_sc_hd__o21ai_1 c106 (.A1(v[11]), .A2(n89), .B1(n92), .Y(n93));
      sky130_fd_sc_hd__o211ai_1 c107 (.A1(v[12]), .A2(n93), .B1(n58), .C1(n73), .Y(n94));
      sky130_fd_sc_hd__a31oi_1 c108 (.A1(v[12]), .A2(n67), .A3(n93), .B1(n94), .Y(d[12]));
      sky130_fd_sc_hd__nor2_1 c109 (.A(v[13]), .B(n72), .Y(n95));
      sky130_fd_sc_hd__nor3b_1 c110 (.A(reset), .B(n95), .C_N(n65), .Y(d[13]));
    end else begin : g_rtl
`else
    if (1) begin : g_rtl
`endif
      wire [7:0]               w8   = bias_q ? wb : wr;
      wire signed [V_BITS-1:0] vs   = v;
      wire signed [V_BITS-1:0] dec  = vs >>> K1;
      // one adder: v + w8 in a row cycle, v - (v >>> K1) in the leak cycle
      wire [V_BITS:0]          opnd = leak ? ~{dec[V_BITS-1], dec} : {{(V_BITS-7){w8[7]}}, w8};
      wire [V_BITS:0]          sum  = {v[V_BITS-1], v} + opnd + {{V_BITS{1'b0}}, leak};
      wire ovf_pos = ~sum[V_BITS] &  sum[V_BITS-1];
      wire ovf_neg =  sum[V_BITS] & ~sum[V_BITS-1];
      assign fire = leak & ~sum[V_BITS-1] & (|sum[V_BITS-2:TH_LOG]);                       // vl >= 2^TH_LOG
      wire [V_BITS-1:0] nxt = fire ? {V_BITS{1'b0}} : ovf_pos ? {1'b0, {(V_BITS-1){1'b1}}} :
                              ovf_neg ? {1'b1, {(V_BITS-1){1'b0}}} : sum[V_BITS-1:0];
      assign d = reset ? {V_BITS{1'b0}} : nxt;
    end
  endgenerate
endmodule
