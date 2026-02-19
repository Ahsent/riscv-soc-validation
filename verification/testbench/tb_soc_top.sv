//==============================================================================
// File: tb_soc_top.sv
// Description: Testbench for SoC
// Author: Hussin Abdullah
//==============================================================================

`timescale 1ns/1ps

import soc_pkg::*;

module tb_soc_top;

    //==========================================================================
    // Clock and Reset
    //==========================================================================
    
    logic clk = 0;
    logic rst_n;
    
    always #5 clk = ~clk;  // 100MHz clock (10ns period)
    
    //==========================================================================
    // DUT Signals
    //==========================================================================
    
    boot_stage_t boot_stage;
    logic        boot_complete;
    pwr_state_t  pmu_state;
    logic        pwr_good;
    
    //==========================================================================
    // DUT Instantiation
    //==========================================================================
    
    soc_top dut (
        .clk           (clk),
        .rst_n         (rst_n),
        .boot_stage    (boot_stage),
        .boot_complete (boot_complete),
        .pmu_state     (pmu_state),
        .pwr_good      (pwr_good)
    );

    //==========================================================================
    // SystemVerilog Assertions
    //==========================================================================
    
    soc_assertions u_assertions (
        .clk          (clk),
        .rst_n        (rst_n),
        
        // PMU signals
        .pmu_state    (dut.pmu_state),
        .pwr_good     (dut.pwr_good),
        .core_pwr_en  (dut.core_pwr_en),
        .core_clk_en  (dut.core_clk_en),
        
        // Boot signals
        .boot_stage   (dut.boot_stage),
        .boot_complete(dut.boot_complete),
        
        // Memory signals
        .mem_valid    (dut.cpu_bus.valid),
        .mem_ready    (dut.cpu_bus.ready),
        .mem_addr     (dut.cpu_bus.addr),
        .mem_rdata    (dut.cpu_bus.rdata)
    );
    
    //==========================================================================
    // Functional Coverage Collection
    //==========================================================================
        // COMMENTED OUT - Requires full Questa license, not available in Starter Edition
    /*
    soc_coverage u_coverage (
        .clk          (clk),
        .rst_n        (rst_n),
        .pmu_state    (dut.pmu_state),
        .boot_stage   (dut.boot_stage),
        .boot_complete(dut.boot_complete),
        .pwr_good     (dut.pwr_good),
        .mem_addr     (dut.cpu_bus.addr),
        .mem_valid    (dut.cpu_bus.valid)
    );
    */
    
    //==========================================================================
    // Test Stimulus
    //==========================================================================
    
    initial begin
        $display("==================================================");
        $display("  SoC Basic Testbench - Hussin Abdullah");
        $display("==================================================");
        
        // Initialize
        rst_n = 0;
        
        // Wait 10 clocks
        repeat(10) @(posedge clk);
        
        // Release reset
        rst_n = 1;
        $display("[%0t] Reset released", $time);
        
        // Wait for boot to complete
        wait(boot_complete);
        $display("[%0t] Boot complete! Stage: %s", $time, boot_stage.name());
        
        // Run for 100 more clocks
        repeat(100) @(posedge clk);
        
        $display("==================================================");
        $display("  Test PASSED");
        $display("==================================================");
        $finish;
    end
    
    //==========================================================================
    // Boot Stage Monitor
    //==========================================================================
    
    always @(posedge clk) begin
        if (rst_n) begin
            static boot_stage_t last_stage = BOOT_STAGE_POR;
            if (boot_stage != last_stage) begin
                $display("[%0t] Boot stage: %s -> %s", 
                         $time, last_stage.name(), boot_stage.name());
                last_stage = boot_stage;
            end
        end
    end
    
    //==========================================================================
    // PMU State Monitor
    //==========================================================================
    
    always @(posedge clk) begin
        if (rst_n) begin
            static pwr_state_t last_pwr = PWR_STATE_OFF;
            if (pmu_state != last_pwr) begin
                $display("[%0t] PMU state: %s -> %s", 
                         $time, last_pwr.name(), pmu_state.name());
                last_pwr = pmu_state;
            end
        end
    end
    
    //==========================================================================
    // Timeout Watchdog
    //==========================================================================
    
    initial begin
        #1000000;  // 1ms timeout
        $display("[%0t] ERROR: Timeout!", $time);
        $display("Boot did not complete within expected time");
        $finish;
    end
    
    //==========================================================================
    // Waveform Dumping
    //==========================================================================
    
    initial begin
        $dumpfile("tb_soc_top.vcd");
        $dumpvars(0, tb_soc_top);
    end

endmodule : tb_soc_top