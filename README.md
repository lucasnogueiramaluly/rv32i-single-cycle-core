# RV32I Single-Cycle Processor

A 32-bit RV32I single-cycle processor implemented in Verilog as a **three-person Digital Systems II project** at Poli-USP in **June 2026**.

The core executes the required arithmetic, logical, memory, branch, and jump instructions in one cycle and exposes separate instruction- and data-memory interfaces.

## Project context

- **Course:** Digital Systems II (PCS3225), Poli-USP
- **Period:** June 2026
- **Team:** 3 students
- **Verification:** course automated test environment

The datapath reuses the 32-bit ALU I had developed independently in January 2026 before taking Digital Systems II.

## Supported instructions

| Category | Instructions |
|---|---|
| Memory | `lw`, `sw` |
| Arithmetic / comparison | `add`, `addi`, `sub`, `sra`, `srai`, `slt`, `slti`, `sltu`, `sltiu` |
| Logic / shifts | `and`, `andi`, `or`, `ori`, `xor`, `xori`, `sll`, `slli`, `srl`, `srli`, `lui` |
| Control flow | `auipc`, `beq`, `bge`, `bgeu`, `blt`, `bltu`, `bne`, `jal`, `jalr` |

CSR, fence, `ecall`, and `ebreak` behavior follows the simplified course specification and is treated as no-op behavior.

## Architecture

The datapath contains:

- program counter;
- register file with `x0` held at zero;
- immediate generation for I/S/B/U/J formats;
- operand selection and write-back muxes;
- the reused 32-bit ALU;
- branch decision logic;
- memory interface;
- next-PC generation for sequential execution, branches, `jal`, and `jalr`.

`halt_i` freezes the PC and suppresses register and data-memory writes.

More detail: [`docs/architecture.md`](docs/architecture.md).

## Verification

The submitted processor was validated with the automated test environment provided by the course.

## Source layout

The course required all modules in a single Verilog submission. That file is preserved unchanged as:

```text
original-submission/poliriscv32_sc.v
```

For easier reading, the same module blocks are also separated under `rtl/`. The split keeps the original module contents and comments; no architectural redesign is introduced.

See [`docs/source-layout.md`](docs/source-layout.md).
