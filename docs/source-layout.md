# Source Layout

The original course submission required every module in a single Verilog file. `original-submission/poliriscv32_sc.v` is the historical monolithic file.

For easier navigation, its module blocks were copied without redesign into the following files:

| Original module | Repository location |
|---|---|
| `poliriscv32_sc` | `rtl/core.v` |
| `pc` | `rtl/program_counter.v` |
| `mux21` | `rtl/mux21.v` |
| `immgen` | `rtl/immediate_generator.v` |
| `registerfile` | `rtl/register_file.v` |
| `polirv_sc_fd` | `rtl/datapath.v` |
| `polirv_sc_uc` | `rtl/control_unit.v` |
| `ALU` | `rtl/alu/alu.v` |
| `four_bit_adder`, `adder_subtractor` | `rtl/alu/adder_subtractor.v` |
| `barrel_shifter` | `rtl/alu/barrel_shifter.v` |
| `agtb`, `mag_comparator` | `rtl/alu/magnitude_comparator.v` |

The split files are provided for readability and retain the original module contents and comments; the monolithic submission remains the course source reference.
