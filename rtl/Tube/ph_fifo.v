`timescale 1ns / 1ns

module ph_fifo (
                input h_rst_b,
                input h_rd,
                input h_selectData,
                input h_phi2,
                input [7:0] p_data,
                input p_selectData,
                input p_phi2,
                input p_rdnw,
                output [7:0] h_data,
                output h_data_available,
                output p_full
                );

// The 24-byte parasite to host FIFO of Tube register 1 (VDU output).
// MiSTer: h_phi2 and p_phi2 are the same 48 MHz clock and each select is high for one
// clock per access, so the pointers can be compared directly. This replaces the
// Xilinx/Altera FIFO cores of the original.
// Kept in plain registers: an MLAB may write on the falling clock edge, which the
// timing constraints do not check properly for the gated 48 MHz clock.
(* ramstyle = "logic" *) reg [7:0] mem[0:31];
reg  [5:0] wptr, rptr;
wire [5:0] used = wptr - rptr;

assign p_full           = (used >= 6'd24);
assign h_data_available = (used != 6'd0);
assign h_data           = mem[rptr[4:0]];

always @(posedge p_phi2)
    if (p_selectData & ~p_rdnw & ~p_full) mem[wptr[4:0]] <= p_data;

always @(posedge p_phi2 or negedge h_rst_b)
    if (!h_rst_b)                              wptr <= 6'd0;
    else if (p_selectData & ~p_rdnw & ~p_full) wptr <= wptr + 6'd1;

always @(posedge h_phi2 or negedge h_rst_b)
    if (!h_rst_b)                                       rptr <= 6'd0;
    else if (h_selectData & h_rd & h_data_available)    rptr <= rptr + 6'd1;

endmodule // ph_fifo
