// ============================================================================== 
// File: mem_if.sv
// Description: Memory interface definition
// Author: Hussin Abdullah
// Date [2026-02-13]
// ==============================================================================

interface mem_if (
    input logic clk,
    input logic rst_n
);

    // Address and data signals
    logic [31:0] addr;
    logic [31:0] wdata;
    logic [31:0] rdata;
    logic [3:0]  wstrb; // Write strobe for byte enables

    // Control Signals
    logic       valid; // Request valid,  Driven by CPU, "I have a request"
    logic       ready; // Response ready, Driven by slave (memory/peripheral), "I have a response"
    logic       we;    // Write enable, we 1 = -> write, we 0 = -> read

    // Master modport (CPU side), defines the direction of signals for the master (CPU) and slave (Memory/Peripheral)
    modport master (
        input clk, rst_n, rdata, ready, output addr, wdata, wstrb, valid, we
    );

    // Save modport (Memory / Peripheral side)
    modport slave (
        input clk, rst_n, addr, wdata, wstrb, valid, we, output rdata, ready
    );

endinterface : mem_if 