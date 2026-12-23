# Register and Memory Operations Analyzer

This NASM x86-64 program uses the SASM debugger to trace how instructions change registers, memory and flags. It stores array reads and byte results in memory. The output pane stays empty because the program makes no print calls.

## Register organization

RAX, RBX, RCX and RDX can hold numbers or addresses. The first loads put 100, 250 and 500 into RAX, RBX and RCX. Loading 0x3A into AL replaces the low byte of 100 (0x64). Loading 0x1234 into DX leaves the upper 48 bits of RDX intact.

|64 bits|Low 32|Low 16|Bits 15–8|Bits 7–0|
|---|---|---|---|---|
|RAX|EAX|AX|AH|AL|
|RBX|EBX|BX|BH|BL|
|RCX|ECX|CX|CH|CL|
|RDX|EDX|DX|DH|DL|

Each row describes overlapping views of one register. Initially EAX reads 0x9ABCDEF0, AX reads 0xDEF0, AH reads 0xDE and AL reads 0xF0.

|Last write|RAX in hexadecimal|Effect|
|---|---|---|
|RAX|123456789ABCDEF0|Set all 64 bits|
|AL|123456789ABCDE55|Replace F0 with 55|
|AX|123456789ABC1122|Replace DE55 with 1122|
|EAX|00000000AABBCCDD|Zero the upper half|

In 64-bit mode, x86 defines a 32-bit general-purpose register write as a zero-extended result. This lets the processor determine the full register value independently of its previous contents. Byte and word writes retain the remaining bits. The last screenshot shows the same final value in all four registers before POP restores RBX.

![SASM 01 rax initial](docs/screenshots/01_rax_initial.png)

![SASM 02 rax al](docs/screenshots/02_rax_al.png)

![SASM 03 rax ax](docs/screenshots/03_rax_ax.png)

![SASM 04 rax eax](docs/screenshots/04_rax_eax.png)

![SASM 05 registers](docs/screenshots/05_registers.png)

### Special roles

|Register|Role in 64-bit mode|
|---|---|
|RIP|Points to the next instruction to execute.|
|RFLAGS|Contains status and control bits. SASM displays the relevant low bits as eflags.|
|RSP|Points to the top of the stack. Each 64-bit PUSH subtracts eight and each POP adds eight.|
|RBP|A general-purpose register used here as a stable stack frame reference.|
|CS|Selects the current code segment and carries execution mode information.|
|DS|Default data segment selector for most memory references.|
|SS|Stack segment selector used for stack references.|
|ES|Extra segment selector traditionally used for string destinations.|

CS, DS, SS and ES have zero bases in 64-bit mode. The program leaves them unchanged. At consecutive stops RIP advanced from 0x4011D1 to 0x4011D3 to 0x4011D7 to 0x4011DC. The instructions took 2, 4 and 5 bytes respectively. RSP stayed at 0x7FFFFFFFDCF8 because these MOV instructions did not use the stack.

## Addressing modes

NASM puts the destination first. In `mov rax, rbx`, RAX receives a copy of RBX. In `mov rcx, 100` and `mov rdx, 0x1234`, RCX and RDX receive constants encoded in the instructions.

The array holds five 8-byte integers. LEA puts the address of numbers into RBX. Brackets in a MOV load read the contents at the calculated address. The formula is **base + index × scale + displacement**, with offsets measured in bytes.

|Destination|Source expression|Byte offset|Observed value|
|---|---|---:|---:|
|direct_result|[rel numbers] (label via RIP)|0|10|
|indirect_result|[rbx]|0|10|
|indexed_result|[rbx + rcx*8], RCX = 2|16|30|
|second_element|[rbx + 8]|8|20|
|third_element|[rbx + rcx*8 + 8], RCX = 1|16|30|
|fifth_element|[rbx + rcx*8 + 24], RCX = 1|32|50|

For the fifth element, 0x40406B + 32 gives 0x40408B. Both ways of reading the third element reach the same address. GDB displayed the six consecutive results in declaration order.

![SASM 06 addressing](docs/screenshots/06_addressing.png)

## Processor flags

ZF indicates zero. CF indicates an unsigned carry on addition or borrow on subtraction. SF copies the highest bit of the result at the selected width. OF indicates that the exact signed result falls outside that width’s signed range.

|Operation|Result|EFLAGS|ZF|CF|SF|OF|
|---|---|---|---:|---:|---:|---:|
|25 − 25|RAX = 0|0x246|1|0|0|0|
|3 − 5|AX = 0xFFFE|0x293|0|1|1|0|
|127 + 1|AL = 0x80|0xA92|0|0|1|1|

Equal operands subtract to zero. Subtracting 5 from 3 requires a borrow. The 16-bit pattern represents 65534 unsigned or −2 signed, which fits in a signed word. Adding one to 127 exceeds the signed byte maximum but still fits in an unsigned byte. The resulting high bit is set. RAX shows 0xFF80 because AH retains 0xFF from the subtraction.

![SASM 07 zero](docs/screenshots/07_zero.png)

![SASM 08 borrow sign](docs/screenshots/08_borrow_sign.png)

![SASM 09 overflow](docs/screenshots/09_overflow.png)

## Bitwise operations

Bit positions start at zero on the right. Each operation reloads A into AL.

|Operation|A (hex / binary)|B (hex / binary)|Result (hex / binary)|Set bits|
|---|---|---|---|---|
|AND|3C / 00111100|0F / 00001111|0C / 00001100|2, 3|
|OR|3C / 00111100|0F / 00001111|3F / 00111111|0–5|
|XOR|3C / 00111100|0F / 00001111|33 / 00110011|0, 1, 4, 5|
|NOT|3C / 00111100|—|C3 / 11000011|0, 1, 6, 7|

AND keeps positions where both bits are one. OR keeps positions where either bit is one. XOR marks positions where the bits differ. These three operations clear CF and OF and set SF and ZF according to the result. NOT flips every bit in AL. Its x86 instruction definition leaves flags untouched, so EFLAGS stayed at 0x206 even though the high bit of AL became one.

![SASM 10 and](docs/screenshots/10_and.png)

![SASM 11 or](docs/screenshots/11_or.png)

![SASM 12 xor](docs/screenshots/12_xor.png)

![SASM 13 not](docs/screenshots/13_not.png)

The four bytes starting at 0x4040C5 match the register results in order.

![SASM 14 bit memory](docs/screenshots/14_bit_memory.png)

## Build and run

1. On x86-64 Ubuntu, open [register_analyzer.asm](src/register_analyzer.asm) in SASM. Select x64, NASM with ELF64 output and GCC with -m64 and -no-pie. Use GDB for debugging.
2. Build and run with the green Run button. For inspection, start debugging and continue to each breakpoint. The highlighted instruction has yet to execute. Earlier screenshots show shorter versions of the file, so locate instructions by name.
3. Break on the writes to AL, AX, EAX and then the first full-width RBX constant load. Break on the register copy at the start of addressing to inspect all four final values.
4. Break on the first MOV of the flags section. Use `x/5gd &numbers` for the input array and `x/6gd &direct_result` for the six stored results.
5. Break on the seven NOP instructions to inspect the three arithmetic results and four byte operations. At the last stop use `x/4xb &and_result`. Continue to return from main.

## Reflection

The most useful example for me was seeing 0xFF80 after the byte addition. Looking at AL separately explained why the result was 0x80. The flags also helped distinguish two cases that both set the sign bit. Only the addition caused signed overflow.

The memory watch rejected the expression I entered. Reading six 8-byte values with GDB made it easier to check the array offsets and compare two ways to reach the same element. I could apply the same bit operations to permissions, using AND to test a permission, OR to enable it and XOR to toggle it.
