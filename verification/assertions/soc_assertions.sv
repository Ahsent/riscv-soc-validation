//=========================================================================
// File: soc_assertions.sv
// Description: SystemVerilog Assertions for SoC validation
// Author: Hussin Abdullah
// Date: 2026-02-18

import soc_pkg::*;

module soc_assertions (
    input logic clk,
    input logic rst_n,
    
    // PMU signals
    input pwr_state_t pmu_state,
    input logic pwr_good,
    input logic core_pwr_en,
    input logic core_clk_en,
    
    // Boot signals
    input boot_stage_t boot_stage,
    input logic boot_complete,
    
    // Memory interface signals
    input logic mem_valid,
    input logic mem_ready,
    input logic [31:0] mem_addr,
    input logic [31:0] mem_rdata
);

    //==========================================================================
    // ASSERTION GROUP 1: PMU State Machine
    //==========================================================================
    
    // A1: PMU must eventually reach ACTIVE state after reset
    property pmu_reaches_active;
        @(posedge clk) disable iff (!rst_n)
        $rose(rst_n) |-> ##[1:1000] (pmu_state == PWR_STATE_ACTIVE);
    endproperty
    
    assert_pmu_reaches_active: assert property (pmu_reaches_active)
        else $error("[ASSERT] PMU never reached ACTIVE state");
    
    // A2: pwr_good must only be high when PMU is in ACTIVE state
    property pwr_good_only_in_active;
        @(posedge clk) disable iff (!rst_n)
        pwr_good |-> (pmu_state == PWR_STATE_ACTIVE);
    endproperty
    
    assert_pwr_good: assert property (pwr_good_only_in_active)
        else $error("[ASSERT] pwr_good=1 but PMU state not ACTIVE");
    
    // A3: core_clk_en must not glitch
    property no_clock_glitches;
        @(posedge clk) disable iff (!rst_n)
        $changed(core_clk_en) |=> $stable(core_clk_en);
    endproperty
    
    assert_no_clk_glitch: assert property (no_clock_glitches)
        else $error("[ASSERT] Clock enable glitched");
    
    // A4: core_pwr_en must be on when PMU is not OFF
    property power_enable_valid;
        @(posedge clk) disable iff (!rst_n)
        (pmu_state != PWR_STATE_OFF) |-> core_pwr_en;
    endproperty
    
    assert_pwr_enable: assert property (power_enable_valid)
        else $error("[ASSERT] Power not enabled in non-OFF state");
    
    //==========================================================================
    // ASSERTION GROUP 2: Boot Sequence
    //==========================================================================
    
    // A5: Boot stages must only progress forward
    property boot_forward_only;
        @(posedge clk) disable iff (!rst_n)
        $changed(boot_stage) |-> (boot_stage > $past(boot_stage));
    endproperty
    
    assert_boot_forward: assert property (boot_forward_only)
        else $error("[ASSERT] Boot regressed");
    
    // A6: Boot must complete within reasonable time
    property boot_completes_in_time;
        @(posedge clk) disable iff (!rst_n)
        $rose(rst_n) |-> ##[1:10000] boot_complete;
    endproperty
    
    assert_boot_timeout: assert property (boot_completes_in_time)
        else $error("[ASSERT] Boot timeout");
    
    // A7: Once boot_complete asserts, it must stay high
    property boot_complete_sticky;
        @(posedge clk) disable iff (!rst_n)
        boot_complete |=> boot_complete;
    endproperty
    
    assert_boot_sticky: assert property (boot_complete_sticky)
        else $error("[ASSERT] boot_complete deasserted");
    
    //==========================================================================
    // ASSERTION GROUP 3: Memory Interface
    //==========================================================================
    
    // A8: Memory must respond within 5 cycles
    property mem_response_time;
        @(posedge clk) disable iff (!rst_n)
        mem_valid |-> ##[1:5] mem_ready;
    endproperty
    
    assert_mem_response: assert property (mem_response_time)
        else $error("[ASSERT] Memory timeout");
    
    // A9: No X on read data when ready
    property no_x_on_read;
        @(posedge clk) disable iff (!rst_n)
        mem_ready |-> !$isunknown(mem_rdata);
    endproperty
    
    assert_no_x_data: assert property (no_x_on_read)
        else $error("[ASSERT] X value on mem_rdata");
    
    // A10: Addresses must be 4-byte aligned
    property aligned_addresses;
        @(posedge clk) disable iff (!rst_n)
        mem_valid |-> (mem_addr[1:0] == 2'b00);
    endproperty
    
    assert_alignment: assert property (aligned_addresses)
        else $error("[ASSERT] Misaligned address");
    
    // A11: No X on control signals
    property no_x_on_control;
        @(posedge clk)
        rst_n |-> (!$isunknown(mem_valid) && !$isunknown(mem_ready));
    endproperty
    
    assert_no_x_control: assert property (no_x_on_control)
        else $error("[ASSERT] X on control signals");

endmodule : soc_assertions