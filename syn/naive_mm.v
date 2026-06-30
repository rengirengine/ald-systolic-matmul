module naive_mm
  (input  clk,
   input  rst,
   input  start,
   input  [511:0] a,
   input  [511:0] b,
   output [2047:0] c,
   output done);
  reg [1:0] state;
  wire [511:0] areg;
  wire [511:0] breg;
  wire [2047:0] creg;
  reg [2:0] i;
  reg [2:0] j;
  reg [2:0] k;
  reg [31:0] acc;
  reg done_i;
  wire [1:0] n13;
  wire [511:0] n14;
  wire [511:0] n15;
  wire [2:0] n17;
  wire [2:0] n19;
  wire [2:0] n21;
  wire [31:0] n23;
  wire n25;
  wire n27;
  wire [2:0] n29;
  wire [2:0] n32;
  wire [2:0] n37;
  wire [2:0] n40;
  wire [15:0] n44;
  wire [15:0] n45;
  wire [15:0] n46;
  wire [31:0] n47;
  wire [31:0] n48;
  wire n50;
  wire [2:0] n52;
  wire [2:0] n55;
  wire [31:0] n58;
  wire [31:0] n60;
  wire n62;
  wire [31:0] n63;
  wire n65;
  wire [31:0] n66;
  wire [31:0] n68;
  wire [2:0] n69;
  wire [1:0] n71;
  wire [2:0] n72;
  wire [31:0] n73;
  wire [31:0] n75;
  wire [2:0] n76;
  wire n77;
  wire [2:0] n78;
  wire [2:0] n80;
  wire [31:0] n81;
  wire [31:0] n82;
  wire [31:0] n84;
  wire [2:0] n85;
  wire n86;
  wire [2047:0] n87;
  wire n88;
  wire [2:0] n89;
  wire [2:0] n91;
  wire [31:0] n93;
  wire n95;
  wire n97;
  wire [2:0] n98;
  reg [1:0] n101;
  reg [511:0] n103;
  reg [511:0] n105;
  reg [2047:0] n107;
  reg [2:0] n109;
  reg [2:0] n111;
  reg [2:0] n113;
  reg [31:0] n115;
  reg n118;
  wire [1:0] n122;
  wire [511:0] n123;
  wire [511:0] n124;
  wire [2047:0] n125;
  wire [2:0] n126;
  wire [2:0] n127;
  wire [2:0] n128;
  wire [31:0] n129;
  wire n131;
  reg [1:0] n144;
  reg [511:0] n145;
  reg [511:0] n146;
  reg [2047:0] n147;
  reg [2:0] n148;
  reg [2:0] n149;
  reg [2:0] n150;
  reg [31:0] n151;
  reg n152;
  wire [5:0] n153;
  wire [7:0] n154;
  wire [5:0] n155;
  wire [7:0] n156;
  wire [5:0] n157;
  wire n158;
  wire n159;
  wire n160;
  wire n161;
  wire n162;
  wire n163;
  wire n164;
  wire n165;
  wire n166;
  wire n167;
  wire n168;
  wire n169;
  wire n170;
  wire n171;
  wire n172;
  wire n173;
  wire n174;
  wire n175;
  wire n176;
  wire n177;
  wire n178;
  wire n179;
  wire n180;
  wire n181;
  wire n182;
  wire n183;
  wire n184;
  wire n185;
  wire n186;
  wire n187;
  wire n188;
  wire n189;
  wire n190;
  wire n191;
  wire n192;
  wire n193;
  wire n194;
  wire n195;
  wire n196;
  wire n197;
  wire n198;
  wire n199;
  wire n200;
  wire n201;
  wire n202;
  wire n203;
  wire n204;
  wire n205;
  wire n206;
  wire n207;
  wire n208;
  wire n209;
  wire n210;
  wire n211;
  wire n212;
  wire n213;
  wire n214;
  wire n215;
  wire n216;
  wire n217;
  wire n218;
  wire n219;
  wire n220;
  wire n221;
  wire n222;
  wire n223;
  wire n224;
  wire n225;
  wire n226;
  wire n227;
  wire n228;
  wire n229;
  wire n230;
  wire n231;
  wire n232;
  wire n233;
  wire n234;
  wire n235;
  wire n236;
  wire n237;
  wire n238;
  wire n239;
  wire n240;
  wire n241;
  wire n242;
  wire n243;
  wire n244;
  wire n245;
  wire n246;
  wire n247;
  wire n248;
  wire n249;
  wire n250;
  wire n251;
  wire n252;
  wire n253;
  wire n254;
  wire n255;
  wire n256;
  wire n257;
  wire n258;
  wire n259;
  wire n260;
  wire n261;
  wire n262;
  wire n263;
  wire n264;
  wire n265;
  wire n266;
  wire n267;
  wire n268;
  wire n269;
  wire n270;
  wire n271;
  wire n272;
  wire n273;
  wire n274;
  wire n275;
  wire n276;
  wire n277;
  wire n278;
  wire n279;
  wire n280;
  wire n281;
  wire n282;
  wire n283;
  wire n284;
  wire n285;
  wire n286;
  wire n287;
  wire n288;
  wire n289;
  wire n290;
  wire n291;
  wire n292;
  wire n293;
  wire [31:0] n294;
  wire [31:0] n295;
  wire [31:0] n296;
  wire [31:0] n297;
  wire [31:0] n298;
  wire [31:0] n299;
  wire [31:0] n300;
  wire [31:0] n301;
  wire [31:0] n302;
  wire [31:0] n303;
  wire [31:0] n304;
  wire [31:0] n305;
  wire [31:0] n306;
  wire [31:0] n307;
  wire [31:0] n308;
  wire [31:0] n309;
  wire [31:0] n310;
  wire [31:0] n311;
  wire [31:0] n312;
  wire [31:0] n313;
  wire [31:0] n314;
  wire [31:0] n315;
  wire [31:0] n316;
  wire [31:0] n317;
  wire [31:0] n318;
  wire [31:0] n319;
  wire [31:0] n320;
  wire [31:0] n321;
  wire [31:0] n322;
  wire [31:0] n323;
  wire [31:0] n324;
  wire [31:0] n325;
  wire [31:0] n326;
  wire [31:0] n327;
  wire [31:0] n328;
  wire [31:0] n329;
  wire [31:0] n330;
  wire [31:0] n331;
  wire [31:0] n332;
  wire [31:0] n333;
  wire [31:0] n334;
  wire [31:0] n335;
  wire [31:0] n336;
  wire [31:0] n337;
  wire [31:0] n338;
  wire [31:0] n339;
  wire [31:0] n340;
  wire [31:0] n341;
  wire [31:0] n342;
  wire [31:0] n343;
  wire [31:0] n344;
  wire [31:0] n345;
  wire [31:0] n346;
  wire [31:0] n347;
  wire [31:0] n348;
  wire [31:0] n349;
  wire [31:0] n350;
  wire [31:0] n351;
  wire [31:0] n352;
  wire [31:0] n353;
  wire [31:0] n354;
  wire [31:0] n355;
  wire [31:0] n356;
  wire [31:0] n357;
  wire [31:0] n358;
  wire [31:0] n359;
  wire [31:0] n360;
  wire [31:0] n361;
  wire [31:0] n362;
  wire [31:0] n363;
  wire [31:0] n364;
  wire [31:0] n365;
  wire [31:0] n366;
  wire [31:0] n367;
  wire [31:0] n368;
  wire [31:0] n369;
  wire [31:0] n370;
  wire [31:0] n371;
  wire [31:0] n372;
  wire [31:0] n373;
  wire [31:0] n374;
  wire [31:0] n375;
  wire [31:0] n376;
  wire [31:0] n377;
  wire [31:0] n378;
  wire [31:0] n379;
  wire [31:0] n380;
  wire [31:0] n381;
  wire [31:0] n382;
  wire [31:0] n383;
  wire [31:0] n384;
  wire [31:0] n385;
  wire [31:0] n386;
  wire [31:0] n387;
  wire [31:0] n388;
  wire [31:0] n389;
  wire [31:0] n390;
  wire [31:0] n391;
  wire [31:0] n392;
  wire [31:0] n393;
  wire [31:0] n394;
  wire [31:0] n395;
  wire [31:0] n396;
  wire [31:0] n397;
  wire [31:0] n398;
  wire [31:0] n399;
  wire [31:0] n400;
  wire [31:0] n401;
  wire [31:0] n402;
  wire [31:0] n403;
  wire [31:0] n404;
  wire [31:0] n405;
  wire [31:0] n406;
  wire [31:0] n407;
  wire [31:0] n408;
  wire [31:0] n409;
  wire [31:0] n410;
  wire [31:0] n411;
  wire [31:0] n412;
  wire [31:0] n413;
  wire [31:0] n414;
  wire [31:0] n415;
  wire [31:0] n416;
  wire [31:0] n417;
  wire [31:0] n418;
  wire [31:0] n419;
  wire [31:0] n420;
  wire [31:0] n421;
  wire [2047:0] n422;
  assign c = creg; //(module output)
  assign done = done_i; //(module output)
  /*# src/naive_mm.vhd:19:10 */
  always @*
    state = n144; // (isignal)
  initial
    state = 2'b00;
  /*# src/naive_mm.vhd:20:10 */
  assign areg = n145; // (signal)
  /*# src/naive_mm.vhd:20:16 */
  assign breg = n146; // (signal)
  /*# src/naive_mm.vhd:21:10 */
  assign creg = n147; // (signal)
  /*# src/naive_mm.vhd:22:10 */
  always @*
    i = n148; // (isignal)
  initial
    i = 3'b000;
  /*# src/naive_mm.vhd:22:13 */
  always @*
    j = n149; // (isignal)
  initial
    j = 3'b000;
  /*# src/naive_mm.vhd:22:16 */
  always @*
    k = n150; // (isignal)
  initial
    k = 3'b000;
  /*# src/naive_mm.vhd:23:10 */
  always @*
    acc = n151; // (isignal)
  initial
    acc = 32'b00000000000000000000000000000000;
  /*# src/naive_mm.vhd:24:10 */
  always @*
    done_i = n152; // (isignal)
  initial
    done_i = 1'b0;
  /*# src/naive_mm.vhd:39:13 */
  assign n13 = start ? 2'b01 : state;
  /*# src/naive_mm.vhd:39:13 */
  assign n14 = start ? a : areg;
  /*# src/naive_mm.vhd:39:13 */
  assign n15 = start ? b : breg;
  /*# src/naive_mm.vhd:39:13 */
  assign n17 = start ? 3'b000 : i;
  /*# src/naive_mm.vhd:39:13 */
  assign n19 = start ? 3'b000 : j;
  /*# src/naive_mm.vhd:39:13 */
  assign n21 = start ? 3'b000 : k;
  /*# src/naive_mm.vhd:39:13 */
  assign n23 = start ? 32'b00000000000000000000000000000000 : acc;
  /*# src/naive_mm.vhd:39:13 */
  assign n25 = start ? 1'b0 : done_i;
  /*# src/naive_mm.vhd:38:11 */
  assign n27 = state == 2'b00;
  /*# src/naive_mm.vhd:48:30 */
  assign n29 = 3'b111 - i;
  /*# src/naive_mm.vhd:48:33 */
  assign n32 = 3'b111 - k;
  /*# src/naive_mm.vhd:48:43 */
  assign n37 = 3'b111 - k;
  /*# src/naive_mm.vhd:48:46 */
  assign n40 = 3'b111 - j;
  /*# src/naive_mm.vhd:48:36 */
  assign n44 = {{8{n154[7]}}, n154}; // sext
  /*# src/naive_mm.vhd:48:36 */
  assign n45 = {{8{n156[7]}}, n156}; // sext
  /*# src/naive_mm.vhd:48:36 */
  assign n46 = $signed(n44) * $signed(n45); // smul
  /*# src/naive_mm.vhd:48:18 */
  assign n47 = {{16{n46[15]}}, n46}; // sext
  /*# src/naive_mm.vhd:49:18 */
  assign n48 = {29'b0, k};  // uext
  /*# src/naive_mm.vhd:49:18 */
  assign n50 = n48 == 32'b00000000000000000000000000000111;
  /*# src/naive_mm.vhd:50:20 */
  assign n52 = 3'b111 - i;
  /*# src/naive_mm.vhd:50:23 */
  assign n55 = 3'b111 - j;
  /*# src/naive_mm.vhd:50:33 */
  assign n58 = acc + n47;
  /*# src/naive_mm.vhd:53:20 */
  assign n60 = {29'b0, j};  // uext
  /*# src/naive_mm.vhd:53:20 */
  assign n62 = n60 == 32'b00000000000000000000000000000111;
  /*# src/naive_mm.vhd:55:22 */
  assign n63 = {29'b0, i};  // uext
  /*# src/naive_mm.vhd:55:22 */
  assign n65 = n63 == 32'b00000000000000000000000000000111;
  /*# src/naive_mm.vhd:55:59 */
  assign n66 = {29'b0, i};  // uext
  /*# src/naive_mm.vhd:55:59 */
  assign n68 = n66 + 32'b00000000000000000000000000000001;
  /*# src/naive_mm.vhd:55:57 */
  assign n69 = n68[2:0];  // trunc
  /*# src/naive_mm.vhd:49:13 */
  assign n71 = n86 ? 2'b10 : state;
  /*# src/naive_mm.vhd:55:17 */
  assign n72 = n65 ? i : n69;
  /*# src/naive_mm.vhd:57:24 */
  assign n73 = {29'b0, j};  // uext
  /*# src/naive_mm.vhd:57:24 */
  assign n75 = n73 + 32'b00000000000000000000000000000001;
  /*# src/naive_mm.vhd:57:22 */
  assign n76 = n75[2:0];  // trunc
  /*# src/naive_mm.vhd:53:15 */
  assign n77 = n65 & n62;
  /*# src/naive_mm.vhd:49:13 */
  assign n78 = n88 ? n72 : i;
  /*# src/naive_mm.vhd:53:15 */
  assign n80 = n62 ? 3'b000 : n76;
  /*# src/naive_mm.vhd:60:26 */
  assign n81 = acc + n47;
  /*# src/naive_mm.vhd:61:22 */
  assign n82 = {29'b0, k};  // uext
  /*# src/naive_mm.vhd:61:22 */
  assign n84 = n82 + 32'b00000000000000000000000000000001;
  /*# src/naive_mm.vhd:61:20 */
  assign n85 = n84[2:0];  // trunc
  /*# src/naive_mm.vhd:49:13 */
  assign n86 = n77 & n50;
  /*# src/naive_mm.vhd:49:13 */
  assign n87 = n50 ? n422 : creg;
  /*# src/naive_mm.vhd:49:13 */
  assign n88 = n62 & n50;
  /*# src/naive_mm.vhd:49:13 */
  assign n89 = n50 ? n80 : j;
  /*# src/naive_mm.vhd:49:13 */
  assign n91 = n50 ? 3'b000 : n85;
  /*# src/naive_mm.vhd:49:13 */
  assign n93 = n50 ? 32'b00000000000000000000000000000000 : n81;
  /*# src/naive_mm.vhd:47:11 */
  assign n95 = state == 2'b01;
  /*# src/naive_mm.vhd:63:11 */
  assign n97 = state == 2'b10;
  /*# src/naive_mm.vhd:37:9 */
  assign n98 = {n97, n95, n27};
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n101 = 2'b00;
      3'b010: n101 = n71;
      3'b001: n101 = n13;
      default: n101 = 2'bX;
    endcase
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n103 = areg;
      3'b010: n103 = areg;
      3'b001: n103 = n14;
      default: n103 = 512'bX;
    endcase
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n105 = breg;
      3'b010: n105 = breg;
      3'b001: n105 = n15;
      default: n105 = 512'bX;
    endcase
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n107 = creg;
      3'b010: n107 = n87;
      3'b001: n107 = creg;
      default: n107 = 2048'bX;
    endcase
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n109 = i;
      3'b010: n109 = n78;
      3'b001: n109 = n17;
      default: n109 = 3'bX;
    endcase
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n111 = j;
      3'b010: n111 = n89;
      3'b001: n111 = n19;
      default: n111 = 3'bX;
    endcase
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n113 = k;
      3'b010: n113 = n91;
      3'b001: n113 = n21;
      default: n113 = 3'bX;
    endcase
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n115 = acc;
      3'b010: n115 = n93;
      3'b001: n115 = n23;
      default: n115 = 32'bX;
    endcase
  /*# src/naive_mm.vhd:37:9 */
  always @*
    case (n98)
      3'b100: n118 = 1'b1;
      3'b010: n118 = done_i;
      3'b001: n118 = n25;
      default: n118 = 1'bX;
    endcase
  /*# src/naive_mm.vhd:33:7 */
  assign n122 = rst ? 2'b00 : n101;
  /*# src/naive_mm.vhd:33:7 */
  assign n123 = rst ? areg : n103;
  /*# src/naive_mm.vhd:33:7 */
  assign n124 = rst ? breg : n105;
  /*# src/naive_mm.vhd:33:7 */
  assign n125 = rst ? creg : n107;
  /*# src/naive_mm.vhd:33:7 */
  assign n126 = rst ? i : n109;
  /*# src/naive_mm.vhd:33:7 */
  assign n127 = rst ? j : n111;
  /*# src/naive_mm.vhd:33:7 */
  assign n128 = rst ? k : n113;
  /*# src/naive_mm.vhd:33:7 */
  assign n129 = rst ? acc : n115;
  /*# src/naive_mm.vhd:33:7 */
  assign n131 = rst ? 1'b0 : n118;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n144 <= n122;
  initial
    n144 = 2'b00;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n145 <= n123;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n146 <= n124;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n147 <= n125;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n148 <= n126;
  initial
    n148 = 3'b000;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n149 <= n127;
  initial
    n149 = 3'b000;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n150 <= n128;
  initial
    n150 = 3'b000;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n151 <= n129;
  initial
    n151 = 32'b00000000000000000000000000000000;
  /*# src/naive_mm.vhd:32:5 */
  always @(posedge clk)
    n152 <= n131;
  initial
    n152 = 1'b0;
  /*# src/naive_mm.vhd:48:30 */
  assign n153 = {n29, n32};
  /*# src/naive_mm.vhd:48:30 */
  assign n154 = areg[n153 * 8 +: 8]; //(Bmux)
  /*# src/naive_mm.vhd:48:43 */
  assign n155 = {n37, n40};
  /*# src/naive_mm.vhd:48:43 */
  assign n156 = breg[n155 * 8 +: 8]; //(Bmux)
  /*# src/naive_mm.vhd:50:20 */
  assign n157 = {n52, n55};
  /*# src/naive_mm.vhd:50:15 */
  assign n158 = n157[5]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n159 = ~n158;
  /*# src/naive_mm.vhd:50:15 */
  assign n160 = n157[4]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n161 = ~n160;
  /*# src/naive_mm.vhd:50:15 */
  assign n162 = n159 & n161;
  /*# src/naive_mm.vhd:50:15 */
  assign n163 = n159 & n160;
  /*# src/naive_mm.vhd:50:15 */
  assign n164 = n158 & n161;
  /*# src/naive_mm.vhd:50:15 */
  assign n165 = n158 & n160;
  /*# src/naive_mm.vhd:50:15 */
  assign n166 = n157[3]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n167 = ~n166;
  /*# src/naive_mm.vhd:50:15 */
  assign n168 = n162 & n167;
  /*# src/naive_mm.vhd:50:15 */
  assign n169 = n162 & n166;
  /*# src/naive_mm.vhd:50:15 */
  assign n170 = n163 & n167;
  /*# src/naive_mm.vhd:50:15 */
  assign n171 = n163 & n166;
  /*# src/naive_mm.vhd:50:15 */
  assign n172 = n164 & n167;
  /*# src/naive_mm.vhd:50:15 */
  assign n173 = n164 & n166;
  /*# src/naive_mm.vhd:50:15 */
  assign n174 = n165 & n167;
  /*# src/naive_mm.vhd:50:15 */
  assign n175 = n165 & n166;
  /*# src/naive_mm.vhd:50:15 */
  assign n176 = n157[2]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n177 = ~n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n178 = n168 & n177;
  /*# src/naive_mm.vhd:50:15 */
  assign n179 = n168 & n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n180 = n169 & n177;
  /*# src/naive_mm.vhd:50:15 */
  assign n181 = n169 & n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n182 = n170 & n177;
  /*# src/naive_mm.vhd:50:15 */
  assign n183 = n170 & n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n184 = n171 & n177;
  /*# src/naive_mm.vhd:50:15 */
  assign n185 = n171 & n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n186 = n172 & n177;
  /*# src/naive_mm.vhd:50:15 */
  assign n187 = n172 & n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n188 = n173 & n177;
  /*# src/naive_mm.vhd:50:15 */
  assign n189 = n173 & n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n190 = n174 & n177;
  /*# src/naive_mm.vhd:50:15 */
  assign n191 = n174 & n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n192 = n175 & n177;
  /*# src/naive_mm.vhd:50:15 */
  assign n193 = n175 & n176;
  /*# src/naive_mm.vhd:50:15 */
  assign n194 = n157[1]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n195 = ~n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n196 = n178 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n197 = n178 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n198 = n179 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n199 = n179 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n200 = n180 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n201 = n180 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n202 = n181 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n203 = n181 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n204 = n182 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n205 = n182 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n206 = n183 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n207 = n183 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n208 = n184 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n209 = n184 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n210 = n185 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n211 = n185 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n212 = n186 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n213 = n186 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n214 = n187 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n215 = n187 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n216 = n188 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n217 = n188 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n218 = n189 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n219 = n189 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n220 = n190 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n221 = n190 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n222 = n191 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n223 = n191 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n224 = n192 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n225 = n192 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n226 = n193 & n195;
  /*# src/naive_mm.vhd:50:15 */
  assign n227 = n193 & n194;
  /*# src/naive_mm.vhd:50:15 */
  assign n228 = n157[0]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n229 = ~n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n230 = n196 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n231 = n196 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n232 = n197 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n233 = n197 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n234 = n198 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n235 = n198 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n236 = n199 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n237 = n199 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n238 = n200 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n239 = n200 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n240 = n201 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n241 = n201 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n242 = n202 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n243 = n202 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n244 = n203 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n245 = n203 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n246 = n204 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n247 = n204 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n248 = n205 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n249 = n205 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n250 = n206 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n251 = n206 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n252 = n207 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n253 = n207 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n254 = n208 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n255 = n208 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n256 = n209 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n257 = n209 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n258 = n210 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n259 = n210 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n260 = n211 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n261 = n211 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n262 = n212 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n263 = n212 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n264 = n213 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n265 = n213 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n266 = n214 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n267 = n214 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n268 = n215 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n269 = n215 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n270 = n216 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n271 = n216 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n272 = n217 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n273 = n217 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n274 = n218 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n275 = n218 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n276 = n219 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n277 = n219 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n278 = n220 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n279 = n220 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n280 = n221 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n281 = n221 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n282 = n222 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n283 = n222 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n284 = n223 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n285 = n223 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n286 = n224 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n287 = n224 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n288 = n225 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n289 = n225 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n290 = n226 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n291 = n226 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n292 = n227 & n229;
  /*# src/naive_mm.vhd:50:15 */
  assign n293 = n227 & n228;
  /*# src/naive_mm.vhd:50:15 */
  assign n294 = creg[31:0]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n295 = n230 ? n58 : n294;
  /*# src/naive_mm.vhd:50:15 */
  assign n296 = creg[63:32]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n297 = n231 ? n58 : n296;
  /*# src/naive_mm.vhd:50:15 */
  assign n298 = creg[95:64]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n299 = n232 ? n58 : n298;
  /*# src/naive_mm.vhd:50:15 */
  assign n300 = creg[127:96]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n301 = n233 ? n58 : n300;
  /*# src/naive_mm.vhd:50:15 */
  assign n302 = creg[159:128]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n303 = n234 ? n58 : n302;
  /*# src/naive_mm.vhd:50:15 */
  assign n304 = creg[191:160]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n305 = n235 ? n58 : n304;
  /*# src/naive_mm.vhd:50:15 */
  assign n306 = creg[223:192]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n307 = n236 ? n58 : n306;
  /*# src/naive_mm.vhd:50:15 */
  assign n308 = creg[255:224]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n309 = n237 ? n58 : n308;
  /*# src/naive_mm.vhd:50:15 */
  assign n310 = creg[287:256]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n311 = n238 ? n58 : n310;
  /*# src/naive_mm.vhd:50:15 */
  assign n312 = creg[319:288]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n313 = n239 ? n58 : n312;
  /*# src/naive_mm.vhd:50:15 */
  assign n314 = creg[351:320]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n315 = n240 ? n58 : n314;
  /*# src/naive_mm.vhd:50:15 */
  assign n316 = creg[383:352]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n317 = n241 ? n58 : n316;
  /*# src/naive_mm.vhd:50:15 */
  assign n318 = creg[415:384]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n319 = n242 ? n58 : n318;
  /*# src/naive_mm.vhd:50:15 */
  assign n320 = creg[447:416]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n321 = n243 ? n58 : n320;
  /*# src/naive_mm.vhd:50:15 */
  assign n322 = creg[479:448]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n323 = n244 ? n58 : n322;
  /*# src/naive_mm.vhd:50:15 */
  assign n324 = creg[511:480]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n325 = n245 ? n58 : n324;
  /*# src/naive_mm.vhd:50:15 */
  assign n326 = creg[543:512]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n327 = n246 ? n58 : n326;
  /*# src/naive_mm.vhd:50:15 */
  assign n328 = creg[575:544]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n329 = n247 ? n58 : n328;
  /*# src/naive_mm.vhd:50:15 */
  assign n330 = creg[607:576]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n331 = n248 ? n58 : n330;
  /*# src/naive_mm.vhd:50:15 */
  assign n332 = creg[639:608]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n333 = n249 ? n58 : n332;
  /*# src/naive_mm.vhd:50:15 */
  assign n334 = creg[671:640]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n335 = n250 ? n58 : n334;
  /*# src/naive_mm.vhd:50:15 */
  assign n336 = creg[703:672]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n337 = n251 ? n58 : n336;
  /*# src/naive_mm.vhd:50:15 */
  assign n338 = creg[735:704]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n339 = n252 ? n58 : n338;
  /*# src/naive_mm.vhd:50:15 */
  assign n340 = creg[767:736]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n341 = n253 ? n58 : n340;
  /*# src/naive_mm.vhd:50:15 */
  assign n342 = creg[799:768]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n343 = n254 ? n58 : n342;
  /*# src/naive_mm.vhd:50:15 */
  assign n344 = creg[831:800]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n345 = n255 ? n58 : n344;
  /*# src/naive_mm.vhd:50:15 */
  assign n346 = creg[863:832]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n347 = n256 ? n58 : n346;
  /*# src/naive_mm.vhd:50:15 */
  assign n348 = creg[895:864]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n349 = n257 ? n58 : n348;
  /*# src/naive_mm.vhd:50:15 */
  assign n350 = creg[927:896]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n351 = n258 ? n58 : n350;
  /*# src/naive_mm.vhd:50:15 */
  assign n352 = creg[959:928]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n353 = n259 ? n58 : n352;
  /*# src/naive_mm.vhd:50:15 */
  assign n354 = creg[991:960]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n355 = n260 ? n58 : n354;
  /*# src/naive_mm.vhd:50:15 */
  assign n356 = creg[1023:992]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n357 = n261 ? n58 : n356;
  /*# src/naive_mm.vhd:50:15 */
  assign n358 = creg[1055:1024]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n359 = n262 ? n58 : n358;
  /*# src/naive_mm.vhd:50:15 */
  assign n360 = creg[1087:1056]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n361 = n263 ? n58 : n360;
  /*# src/naive_mm.vhd:50:15 */
  assign n362 = creg[1119:1088]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n363 = n264 ? n58 : n362;
  /*# src/naive_mm.vhd:50:15 */
  assign n364 = creg[1151:1120]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n365 = n265 ? n58 : n364;
  /*# src/naive_mm.vhd:50:15 */
  assign n366 = creg[1183:1152]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n367 = n266 ? n58 : n366;
  /*# src/naive_mm.vhd:50:15 */
  assign n368 = creg[1215:1184]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n369 = n267 ? n58 : n368;
  /*# src/naive_mm.vhd:50:15 */
  assign n370 = creg[1247:1216]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n371 = n268 ? n58 : n370;
  /*# src/naive_mm.vhd:50:15 */
  assign n372 = creg[1279:1248]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n373 = n269 ? n58 : n372;
  /*# src/naive_mm.vhd:50:15 */
  assign n374 = creg[1311:1280]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n375 = n270 ? n58 : n374;
  /*# src/naive_mm.vhd:50:15 */
  assign n376 = creg[1343:1312]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n377 = n271 ? n58 : n376;
  /*# src/naive_mm.vhd:50:15 */
  assign n378 = creg[1375:1344]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n379 = n272 ? n58 : n378;
  /*# src/naive_mm.vhd:50:15 */
  assign n380 = creg[1407:1376]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n381 = n273 ? n58 : n380;
  /*# src/naive_mm.vhd:50:15 */
  assign n382 = creg[1439:1408]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n383 = n274 ? n58 : n382;
  /*# src/naive_mm.vhd:50:15 */
  assign n384 = creg[1471:1440]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n385 = n275 ? n58 : n384;
  /*# src/naive_mm.vhd:50:15 */
  assign n386 = creg[1503:1472]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n387 = n276 ? n58 : n386;
  /*# src/naive_mm.vhd:50:15 */
  assign n388 = creg[1535:1504]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n389 = n277 ? n58 : n388;
  /*# src/naive_mm.vhd:50:15 */
  assign n390 = creg[1567:1536]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n391 = n278 ? n58 : n390;
  /*# src/naive_mm.vhd:50:15 */
  assign n392 = creg[1599:1568]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n393 = n279 ? n58 : n392;
  /*# src/naive_mm.vhd:50:15 */
  assign n394 = creg[1631:1600]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n395 = n280 ? n58 : n394;
  /*# src/naive_mm.vhd:50:15 */
  assign n396 = creg[1663:1632]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n397 = n281 ? n58 : n396;
  /*# src/naive_mm.vhd:50:15 */
  assign n398 = creg[1695:1664]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n399 = n282 ? n58 : n398;
  /*# src/naive_mm.vhd:50:15 */
  assign n400 = creg[1727:1696]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n401 = n283 ? n58 : n400;
  /*# src/naive_mm.vhd:50:15 */
  assign n402 = creg[1759:1728]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n403 = n284 ? n58 : n402;
  /*# src/naive_mm.vhd:50:15 */
  assign n404 = creg[1791:1760]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n405 = n285 ? n58 : n404;
  /*# src/naive_mm.vhd:50:15 */
  assign n406 = creg[1823:1792]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n407 = n286 ? n58 : n406;
  /*# src/naive_mm.vhd:50:15 */
  assign n408 = creg[1855:1824]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n409 = n287 ? n58 : n408;
  /*# src/naive_mm.vhd:50:15 */
  assign n410 = creg[1887:1856]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n411 = n288 ? n58 : n410;
  /*# src/naive_mm.vhd:50:15 */
  assign n412 = creg[1919:1888]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n413 = n289 ? n58 : n412;
  /*# src/naive_mm.vhd:50:15 */
  assign n414 = creg[1951:1920]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n415 = n290 ? n58 : n414;
  /*# src/naive_mm.vhd:50:15 */
  assign n416 = creg[1983:1952]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n417 = n291 ? n58 : n416;
  /*# src/naive_mm.vhd:50:15 */
  assign n418 = creg[2015:1984]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n419 = n292 ? n58 : n418;
  /*# src/naive_mm.vhd:50:15 */
  assign n420 = creg[2047:2016]; // extract
  /*# src/naive_mm.vhd:50:15 */
  assign n421 = n293 ? n58 : n420;
  /*# src/naive_mm.vhd:50:15 */
  assign n422 = {n421, n419, n417, n415, n413, n411, n409, n407, n405, n403, n401, n399, n397, n395, n393, n391, n389, n387, n385, n383, n381, n379, n377, n375, n373, n371, n369, n367, n365, n363, n361, n359, n357, n355, n353, n351, n349, n347, n345, n343, n341, n339, n337, n335, n333, n331, n329, n327, n325, n323, n321, n319, n317, n315, n313, n311, n309, n307, n305, n303, n301, n299, n297, n295};
endmodule

