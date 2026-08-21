// # Copyright (C) 2025, Advanced Micro Devices, Inc. All rights reserved.
// # SPDX-License-Identifier: MIT

`timescale 1ns / 1ps

module fanout_pmod(
    output [7:0] pmod_o,
    input [7:0] pmod_t,
    input [7:0] pmod_i,
    inout pin01,
    inout pin02,
    inout pin03,
    inout pin04,
    inout pin05,
    inout pin06,
    inout pin07,
    inout pin08
    );
    
IOBUF IOBUF0 (
   .O(pmod_o[0]),
   .IO(pin01),
   .I(pmod_i[0]),
   .T(pmod_t[0])
);
IOBUF IOBUF1 (
   .O(pmod_o[1]),
   .IO(pin02),
   .I(pmod_i[1]),
   .T(pmod_t[1])
);
IOBUF IOBUF2 (
   .O(pmod_o[2]),
   .IO(pin03),
   .I(pmod_i[2]),
   .T(pmod_t[2])
);
IOBUF IOBUF3 (
   .O(pmod_o[3]),
   .IO(pin04),
   .I(pmod_i[3]),
   .T(pmod_t[3])
);
IOBUF IOBUF4 (
   .O(pmod_o[4]),
   .IO(pin05),
   .I(pmod_i[4]),
   .T(pmod_t[4])
);
IOBUF IOBUF5 (
   .O(pmod_o[5]),
   .IO(pin06),
   .I(pmod_i[5]),
   .T(pmod_t[5])
);
IOBUF IOBUF6 (
   .O(pmod_o[6]),
   .IO(pin07),
   .I(pmod_i[6]),
   .T(pmod_t[6])
);
IOBUF IOBUF7 (
   .O(pmod_o[7]),
   .IO(pin08),
   .I(pmod_i[7]),
   .T(pmod_t[7])
);

    
endmodule
