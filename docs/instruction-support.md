# Instruction Support

| Category | Instructions |
|---|---|
| Memory | `lw`, `sw` |
| Arithmetic | `add`, `addi`, `sub`, `sra`, `srai`, `slt`, `slti`, `sltu`, `sltiu` |
| Logical / shifts | `and`, `andi`, `or`, `ori`, `xor`, `xori`, `sll`, `slli`, `srl`, `srli`, `lui` |
| Control flow | `auipc`, `beq`, `bge`, `bgeu`, `blt`, `bltu`, `bne`, `jal`, `jalr` |

The target for the assignment was RV32I without the M extension or floating-point instructions. Load/store variants narrower than 32 bits were outside the required implementation. CSR, fence, `ecall`, and `ebreak` instructions were specified to behave as no-ops for this project.
