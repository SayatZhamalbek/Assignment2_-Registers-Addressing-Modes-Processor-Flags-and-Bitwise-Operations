# Assignment 2: Registers, Addressing Modes, Processor Flags, and Bitwise Operations

## A. Project Overview
This project is an x86-64 NASM assembly program (`register_analyzer.asm`) developed and debugged in **SASM**. It demonstrates:
- General-purpose register sizes, aliasing, and special-purpose registers.
- Register, immediate, and memory addressing modes (direct, indirect, based-indexed, and displacement).
- Processor flags (`ZF`, `CF`, `SF`, `OF`) after arithmetic operations.
- Bitwise operations (`AND`, `OR`, `XOR`, `NOT`) on 8-bit values.

## B. Register Organization

### General-Purpose Registers & Sub-register Experiment
In x86-64, 64-bit general-purpose registers (`RAX`, `RBX`, `RCX`, `RDX`) overlap with their 32-bit (`EAX`), 16-bit (`AX`), and 8-bit (`AH`, `AL`) sub-registers.

Experiment results starting with `RAX = 0x123456789ABCDEF0`:
1. `mov al, 0x55` -> `RAX = 0x123456789ABCDE55` (only the lowest 8 bits change).
2. `mov ax, 0x1122` -> `RAX = 0x123456789ABC1122` (only the lowest 16 bits change).
3. `mov eax, 0xAABBCCDD` -> `RAX = 0x00000000AABBCCDD` (upper 32 bits are cleared).

**Why writing to `EAX` clears the upper 32 bits of `RAX`:**
In the x86-64 architecture, writing to any 32-bit general-purpose register automatically zero-extends the value into the full 64-bit register. This design avoids false data dependencies on the previous upper 32 bits during out-of-order CPU execution and simplifies 32-bit-to-64-bit migration.

### Special-Purpose and Segment Registers
- **RIP (Instruction Pointer):** Holds the memory address of the next instruction to execute. It automatically increments by the length of the executed instruction (or jumps to a target address on branches/calls).
- **RFLAGS:** Stores CPU status and control flags (such as `ZF`, `CF`, `SF`, `OF`).
- **RSP (Stack Pointer):** Points to the top of the current stack.
- **RBP (Base Pointer):** Serves as a fixed reference point for the current stack frame.
- **CS, DS, SS, ES (Segment Registers):** Legacy segment selectors (Code, Data, Stack, Extra). In 64-bit flat memory mode, CS/DS/SS/ES base addresses are generally ignored (treated as 0) and should not be modified directly.

![REGISTERS](docs/screenshots/registers.png)

## C. Addressing Modes

### Register & Immediate Addressing
- `mov rax, rbx` — Register addressing (Source: `RBX`, Destination: `RAX`). Copies data between two CPU registers.
- `mov rcx, 100` — Immediate addressing (Source: constant `100`, Destination: `RCX`).
- `mov rdx, 0x1234` — Immediate addressing (Source: constant `0x1234`, Destination: `RDX`).

### Memory Addressing Modes
Effective address formula in x86-64:
`Effective Address = Base + (Index × Scale) + Displacement`

Since each element in `numbers dq 10, 20, 30, 40, 50` is a 64-bit integer (8 bytes), `Scale = 8`:
- **Direct Memory Addressing:** `mov rax, [numbers]` reads `numbers[0]` (`10`).
- **Register Indirect Addressing:** `lea rbx, [numbers]` followed by `mov rax, [rbx]` reads `numbers[0]` (`10`).
- **Based-Indexed Addressing:** `mov rax, [rbx + rcx*8]` with `rcx = 2` reads `numbers[2]` (`30`).
- **Displacement & Indexed Addressing:**
  - `numbers[1]`: `[rbx + 8]` -> `20`
  - `numbers[2]`: `[rbx + rcx*8 + 8]` (where `rcx = 1`) -> `30`
  - `numbers[4]`: `[rbx + 32]` -> `50`

![ADRESSING](docs/screenshots/adressing.png)

## D. Processor Flags

| Operation | Result | ZF | CF | SF | OF |
| :--- | :--- | :---: | :---: | :---: | :---: |
| `25 - 25` | `0` | 1 | 0 | 0 | 0 |
| `3 - 5` (16-bit) | `0xFFFE` | 0 | 1 | 1 | 0 |
| `127 + 1` (8-bit) | `0x80` | 0 | 0 | 1 | 1 |

- **Zero Flag (ZF):** Becomes `1` when `25 - 25 = 0`.
- **Carry Flag (CF):** Becomes `1` on `3 - 5` because in unsigned arithmetic, subtracting a larger number from a smaller one requires a borrow.
- **Sign Flag (SF):** Mirrors the most significant bit (MSB) of the result. For `0xFFFE` (bit 15 = 1) and `0x80` (bit 7 = 1), `SF = 1`.
- **Overflow Flag (OF):** Becomes `1` on `127 + 1` (8-bit) because `127` is the maximum positive signed 8-bit integer (`0x7F`). Adding `1` wraps around to `-128` (`0x80`), changing the sign unexpectedly.
- **Signed Overflow vs. Unsigned Carry:** `CF` tracks out-of-range conditions for *unsigned* numbers, while `OF` tracks sign errors / out-of-range conditions for *signed* two's complement numbers.

![FLAGS](docs/screenshots/flags.png)

## E. Bitwise Operations

Operands: `bit_a = 0x3C (0011 1100)`, `bit_b = 0x0F (0000 1111)`.

| Operation | Operand A (Hex / Bin) | Operand B (Hex / Bin) | Result (Hex / Bin) |
| :--- | :--- | :--- | :--- |
| **AND** | `0x3C` / `0011 1100` | `0x0F` / `0000 1111` | `0x0C` / `0000 1100` |
| **OR** | `0x3C` / `0011 1100` | `0x0F` / `0000 1111` | `0x3F` / `0011 1111` |
| **XOR** | `0x3C` / `0011 1100` | `0x0F` / `0000 1111` | `0x33` / `0011 0011` |
| **NOT** | `0x3C` / `0011 1100` | — | `0xC3` / `1100 0011` |

- **AND:** Outputs `1` only when both bits are `1` (bits 2 and 3 remain set).
- **OR:** Outputs `1` when at least one bit is `1` (bits 0–5 are set).
- **XOR:** Outputs `1` when bits differ (bits 0, 1, 4, and 5 differ).
- **NOT:** Inverts every bit (`0 -> 1`, `1 -> 0`). Unlike `AND`/`OR`/`XOR`, `NOT` **does not modify processor flags** because it is classified as a one's-complement bit-flipping operation without arithmetic comparison semantics.

![BITWISE](docs/screenshots/bitwise.png)

## F. Instructions to Compile and Run
1. Install **SASM** (SimpleASM) and configure it for **NASM** in **x64** mode.
2. Open `src/register_analyzer.asm` in SASM.
3. Click **Build and run** (`F9`) to verify execution, or **Debug** (`F5`) with breakpoints placed at the `nop` lines to inspect `RAX`, `RIP`, `RSP`, `RFLAGS`, and memory variables.

## G. Reflection
Working on this assignment deepened my understanding of how x86-64 registers are structured internally and why 32-bit operations zero-extend into 64-bit registers. Practicing direct, indirect, based-indexed, and displacement addressing modes made array traversal in memory clear—especially accounting for the 8-byte scale factor for 64-bit integers.

Observing `ZF`, `CF`, `SF`, and `OF` directly in the SASM debugger clarified the crucial distinction between signed overflow and unsigned carry/borrow. Finally, implementing bitwise operations reinforced how individual bits are masked, set, toggled, and inverted, which is essential for low-level systems programming.
