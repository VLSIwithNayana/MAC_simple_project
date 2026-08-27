# 2x2 Matrix Accelerator Verification

This is a lightweight, non-UVM SystemVerilog verification environment.

## Files

- `rtl.sv`: APB-controlled matrix multiplication DUT.
- `apb_if.sv`: APB interface and master read/write tasks.
- `transaction.sv`: Matrix stimulus and observed APB transaction objects.
- `generator.sv`: Random matrix stimulus generation.
- `driver.sv`: APB programming, start, polling, and result reads.
- `monitor.sv`: Passive APB transaction monitor.
- `scoreboard.sv`: Reference calculation and result comparison.
- `environment.sv`: Component construction and execution control.
- `test.sv`: Test configuration and environment launch.
- `tb_top.sv`: DUT, clock/reset, and environment integration.

## Example compilation

With Icarus Verilog:

```text
vlog -sv rtl.sv tb_top.sv
vsim -c tb_top -do "run -all; quit"
```

Compile only `rtl.sv` and `tb_top.sv`. The top-level testbench includes the
interface and class files; compiling those files again separately causes
duplicate-definition errors.

The testbench runs ten randomized matrix multiplications using values from 0 through 20.
