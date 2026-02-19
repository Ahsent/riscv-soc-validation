# RISC-V SoC Pre-Silicon Validation Platform

## Project Overview
A complete SoC design and validation project demonstrating pre-silicon validation methodologies used in industry.

### Features
- RISC-V CPU core (PicoRV32)
- Boot ROM with staged initialization
- Power Management Unit (PMU)
- Comprehensive validation testbench

### Project Structure
```
riscv-soc-validation/
├── rtl/                  # RTL source files
│   ├── core/            # CPU core files
│   ├── boot/            # Boot ROM
│   ├── pmu/             # Power Management Unit
│   └── integration/     # Top-level SoC
├── verification/        # Testbench and validation
├── software/           # Bare-metal software
└── docs/              # Documentation
```

### Setup Instructions (Windows)
1. Install Intel Questa (ModelSim)
2. Clone/download this repository
3. Open PowerShell in project directory
4. Run: `.\verification\scripts\run_sim.ps1`

### Simulation
```powershell
cd verification
.\scripts\run_sim.ps1
```

## Author
[Hussin Abdullah]
Focus: Digital Design & Pre-Silicon Validation

## Platform
Windows 10/11 with Intel Questa
