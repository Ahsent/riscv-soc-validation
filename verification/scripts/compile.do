# compile.do - Compile all RTL and testbench files
# Fixed for Windows paths

# Create work library
vlib work
vmap work work

# Get absolute paths (works reliably on Windows)
set PROJECT_ROOT "C:/Users/Hussin/riscv-soc-validation"
set RTL_ROOT "$PROJECT_ROOT/rtl"
set TB_ROOT "$PROJECT_ROOT/verification/testbench"

echo "Project root: $PROJECT_ROOT"
echo "RTL root: $RTL_ROOT"

# Compile common files (package must be first!)
echo "Compiling common files..."
vlog -sv -work work +incdir+$RTL_ROOT/common $RTL_ROOT/common/soc_pkg.sv
vlog -sv -work work +incdir+$RTL_ROOT/common $RTL_ROOT/common/mem_if.sv
vlog -sv -work work +incdir+$RTL_ROOT/common $RTL_ROOT/common/simple_ram.sv

# Compile PicoRV32 core
echo "Compiling PicoRV32 core..."
vlog -work work $RTL_ROOT/core/picorv32.v

# Compile custom RTL
echo "Compiling PMU..."
vlog -sv -work work +incdir+$RTL_ROOT/common $RTL_ROOT/pmu/pmu.sv

echo "Compiling Boot ROM..."
vlog -sv -work work +incdir+$RTL_ROOT/common $RTL_ROOT/boot/boot_rom.sv

echo "Compiling Core Wrapper..."
vlog -sv -work work +incdir+$RTL_ROOT/common $RTL_ROOT/core/riscv_core_wrapper.sv

echo "Compiling Interconnect..."
vlog -sv -work work +incdir+$RTL_ROOT/common $RTL_ROOT/integration/mem_interconnect.sv

echo "Compiling SoC Top..."
vlog -sv -work work +incdir+$RTL_ROOT/common $RTL_ROOT/integration/soc_top.sv

# Compile assertions
echo "Compiling assertions..."
vlog -sv -work work +incdir+$RTL_ROOT/common $PROJECT_ROOT/verification/assertions/soc_assertions.sv

# Compile coverage
# echo "Compiling coverage..."
# vlog -sv -work work +incdir+$RTL_ROOT/common $PROJECT_ROOT/verification/coverage/soc_coverage.sv

# Compile testbench
echo "Compiling testbench..."
vlog -sv -work work +incdir+$RTL_ROOT/common $TB_ROOT/tb_soc_top.sv

echo ""
echo "==================================="
echo "Compilation complete!"
echo "==================================="