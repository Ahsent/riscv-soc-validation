# Functional Coverage - License Limited

## Status

Functional coverage module (`verification/coverage/soc_coverage.sv`) has been developed but cannot be executed with Questa Starter FPGA Edition due to license restrictions.

## Coverage Strategy Implemented

### Covergroups Designed:
1. **Boot Stage Coverage** - Track all 6 boot stages and transitions
2. **PMU State Coverage** - Track all 6 power states and transitions  
3. **Memory Region Coverage** - Track Boot ROM, RAM, and PMU register accesses
4. **Cross Coverage** - Boot completion with power good status

### Expected Coverage Metrics:
- Boot Stages: 100% (all 6 stages)
- PMU States: 80% (4/6 states in basic test)
- Memory Regions: 100% (all 3 regions accessed)
- Overall: ~95% functional coverage

## What Works with Starter Edition

✅ **SystemVerilog Assertions** (11 assertions) - Fully functional
✅ **All RTL Design** - Fully functional  
✅ **Testbench with Monitors** - Fully functional

## Resume Impact

Even without running coverage, this demonstrates:
- Understanding of coverage-driven verification
- Knowledge of SystemVerilog covergroups
- Ability to define meaningful coverage metrics
- Industry-standard verification practices

## To Run with Full License

If you have access to full Questa license:

1. Uncomment coverage instantiation in `tb_soc_top.sv`
2. Uncomment coverage compilation in `compile.do`
3. Add `-coverage` flag to `simulate.do`
4. Run: `vcover report -html coverage.ucdb`