#!/bin/bash

# run_sim.sh - Automated simulation runner

# Colours for output
GREEN ='\033[0;32m'
RED ='\033[0;31m'
YELLOW ='\033[1;33m'
NC ='\033[0m' # No Color

echo -e "${GREEN}==============================================${NC}"
echo -e "${GREEN} RISC-V SoC Simulation${NC}"
echo -e "${GREEN}==============================================${NC}"

# Navigate to sim directory
cd ../sim 2>/dev/null || mkdir -p ../sim
cd ../sim

# Clean previous simulation
echo -e "${YELLOW}Cleaning previous simulation...${NC}"
rm -rf work
rm -rf transcript
rm -f *.wlf
rm -f *.vcd

# Compile
echo -e "${YELLOW}Compiling design...${NC}"
vsim -c -do "do../scripts/compile.do; quit"

if [ $? -ne 0 ]; then
    echo -e "${RED}Compilation failed!${NC}"
    exit 1
fi

echo -e "${GREEN}Compilation successful!${NC}"

# Simulate
echo -e "${YELLOW}Running simulation...${NC}"
vsim -c -do "do../scripts/simulate.do;quit"

if [ $? -ne 0 ]; then
    echo -e "${RED}Simulation failed!${NC}"
    exit 1
fi

echo -e "${GREEN}Simulation complete!${NC}"
echo -e "${GREEN}===============================================${NC}"

# Check for PASSED in transcript
if grep -q "Test PASSED" transcript; then
    echo -e "${GREEN}✓ TEST PASSED${NC}"
    exit 0
else
    echo -e "${RED}✗ TEST FAILED${NC}"
    exit 1
fi