# Architecture

## Top level

`poliriscv32_sc` connects the datapath and control unit to separate instruction- and data-memory interfaces. Address widths are parameterized, as is the reset address.

The processor is single-cycle: instruction decode, operand selection, ALU work, memory access control, next-PC generation, and register write-back are determined for the current instruction within one cycle.

## Datapath

`polirv_sc_fd` contains the main state and data movement:

- program counter;
- register file;
- immediate generation;
- operand multiplexing;
- 32-bit ALU;
- branch comparison inputs and decisions;
- memory address/data interface;
- register write-back selection;
- next-PC generation for sequential execution, branches, `jal`, and `jalr`.

The `halt_i` input prevents architectural state from advancing by freezing the program counter, suppressing register-file writes, and suppressing data-memory operations.

## Control unit

`polirv_sc_uc` decodes the opcode, `funct3`, and relevant `funct7` fields and generates the control signals required by the datapath. For ALU-register and ALU-immediate instructions, the control derives an `ALUOP` from the instruction function fields; other instruction classes force the arithmetic behavior needed for address/target calculation.

## Immediate generation

`immgen` supports the immediate layouts needed for I-, S-, B-, U-, and J-type instructions.

## Register file

The register file contains 32 architectural registers. Register `x0` is kept at zero, while the normal write path is gated by the register-write control and processor halt state.

## ALU

The integrated ALU provides:

- add/subtract;
- logical operations;
- left and right shifts;
- signed and unsigned magnitude comparison;
- equality and greater-than signals for branch decisions.

The ALU originated as a separate independent project and was later reused in this processor.

## Jumps and branches

The datapath supports PC-relative branch and `jal` targets and register-relative `jalr`. The `jalr` target clears bit 0 in accordance with the instruction's alignment rule.
