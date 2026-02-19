# simulate.do - Run simulation
# Fixed for Questa Starter Edition

# Load design (no coverage - not supported in Starter Edition)
vsim -voptargs="+acc" tb_soc_top

# Add waves - Top level
add wave -group "Top Level" sim:/tb_soc_top/clk
add wave -group "Top Level" sim:/tb_soc_top/rst_n
add wave -group "Top Level" sim:/tb_soc_top/boot_stage
add wave -group "Top Level" sim:/tb_soc_top/boot_complete
add wave -group "Top Level" sim:/tb_soc_top/pmu_state
add wave -group "Top Level" sim:/tb_soc_top/pwr_good

# Add waves - CPU
add wave -group "CPU" sim:/tb_soc_top/dut/u_cpu/core_rst_n
add wave -group "CPU" sim:/tb_soc_top/dut/u_cpu/pwr_en
add wave -group "CPU" sim:/tb_soc_top/dut/u_cpu/clk_en
add wave -group "CPU" sim:/tb_soc_top/dut/u_cpu/gated_clk
add wave -group "CPU" sim:/tb_soc_top/dut/u_cpu/cpu_core/mem_valid
add wave -group "CPU" sim:/tb_soc_top/dut/u_cpu/cpu_core/mem_ready
add wave -group "CPU" -hex sim:/tb_soc_top/dut/u_cpu/cpu_core/mem_addr
add wave -group "CPU" -hex sim:/tb_soc_top/dut/u_cpu/cpu_core/mem_wdata
add wave -group "CPU" -hex sim:/tb_soc_top/dut/u_cpu/cpu_core/mem_rdata
add wave -group "CPU" sim:/tb_soc_top/dut/u_cpu/cpu_core/mem_wstrb

# Add waves - PMU
add wave -group "PMU" sim:/tb_soc_top/dut/u_pmu/current_state
add wave -group "PMU" sim:/tb_soc_top/dut/u_pmu/pwr_seq_timer
add wave -group "PMU" sim:/tb_soc_top/dut/u_pmu/core_pwr_en
add wave -group "PMU" sim:/tb_soc_top/dut/u_pmu/core_clk_en
add wave -group "PMU" sim:/tb_soc_top/dut/u_pmu/pwr_good
add wave -group "PMU" -hex sim:/tb_soc_top/dut/u_pmu/ctrl_reg

# Add waves - Boot ROM
add wave -group "Boot ROM" sim:/tb_soc_top/dut/u_boot_rom/boot_stage
add wave -group "Boot ROM" sim:/tb_soc_top/dut/u_boot_rom/boot_complete
add wave -group "Boot ROM" -hex sim:/tb_soc_top/dut/u_boot_rom/boot_cycle_cnt
add wave -group "Boot ROM" sim:/tb_soc_top/dut/u_boot_rom/mem_bus/valid
add wave -group "Boot ROM" sim:/tb_soc_top/dut/u_boot_rom/mem_bus/ready
add wave -group "Boot ROM" -hex sim:/tb_soc_top/dut/u_boot_rom/mem_bus/addr

# Run simulation
echo ""
echo "========================================="
echo "Starting simulation..."
echo "========================================="
run -all

# Zoom to fit
wave zoom full

echo ""
echo "========================================="
echo "Simulation finished"
echo "========================================="