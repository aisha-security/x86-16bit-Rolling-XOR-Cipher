# 16-Bit x86 Assembly — Rolling XOR & Bit-Rotate Cipher

![Welcome Banner & Encryption Demo](assets/hello.png)

A terminal-based symmetric encryption and decryption utility written from scratch in **16-bit x86 Assembly (MASM/TASM)** for MS-DOS / DOSBox. Built to explore low-level CPU register manipulation, bitwise obfuscation, hexadecimal memory rendering, and defensive keyboard input sanitization without relying on high-level libraries.

---

## Key Features

* **Alternating Rolling-Key Stream Cipher:** Combines bitwise **`XOR`** and circular bit rotation (**`ROL` / `ROR`**) with an alternating **`+1` / `+2`** key progression (`ADD BL, BH` + `XCHG BH, DL`) on every byte—preventing identical plaintext characters from producing identical ciphertext bytes.
* **Custom Byte-to-Hexadecimal Dump Printer:** Converts raw encrypted bytes into two-character uppercase Hexadecimal (`00`–`FF`) using nibble shifting (`SHR AL, 4`) and bit-masking (`AND AL, 0Fh`), ensuring non-printable control bytes (`0x00`–`0x1F`) or `$` (`0x24`) never corrupt terminal output.
* **Defensive Keyboard Input Sanitization:**
  * Detects and flushes two-byte extended scan codes (`00h` / `E0h` for Arrow and Function keys) to prevent leftover bytes from leaking into subsequent prompts.
  * Enforces printable ASCII boundaries (`20h`–`7Eh`) to block control keys (`Backspace`, `Esc`, `Tab`) while providing custom interactive responses for `Enter` and `Spacebar`.
  * Prevents `LOOP` counter underflows (`65,535`-byte memory overwrites) by guarding against empty message inputs via `JCXZ`.
* **`$`-Safe Decrypted Output & Interactive Replay Loop:** Outputs decrypted characters byte-by-byte via `INT 21h / AH=02h` (so `$` signs inside messages print cleanly) and includes a validated `Y/N` replay loop using a trampoline `JMP` to bypass 8086 short-jump range limits.

---

## How the Cipher Works

```text
[ User Key (1 Byte) ] + [ Plaintext Message (Up to 79 Chars) ]
                               │
                               ▼
    ┌─────────────────────────────────────────────────────┐
    │  ENCRYPTION (Per Byte, i = 0 .. len-1)              │
    │   1. AL = Plaintext[i] XOR RollingKey               │
    │   2. AL = ROL(AL, 1)                                │
    │   3. RollingKey += Step   (Step alternates +1 / +2) │
    └─────────────────────────────────────────────────────┘
                               │
                               ▼
              [ Hexadecimal Ciphertext Display ]
                               │
                               ▼
    ┌─────────────────────────────────────────────────────┐
    │  DECRYPTION (Per Byte, Reset to Initial Key)        │
    │   1. AL = ROR(Ciphertext[i], 1)                     │
    │   2. AL = AL XOR RollingKey                         │
    │   3. RollingKey += Step   (Step alternates +1 / +2) │
    └─────────────────────────────────────────────────────┘
                               │
                               ▼
                 [ Recovered Plaintext Output ]
```

---

## How to Assemble & Run

### Option 1: VS Code (`MASM/TASM` Extension)
1. Open `cipher.asm` in **VS Code** with the **MASM/TASM** extension installed.
2. Right-click anywhere in the editor and select **Run ASM code** to automatically assemble, link, and launch in DOSBox.

### Option 2: DOSBox + TASM / MASM
```dos
tasm cipher.asm
tlink cipher.obj
cipher.exe
```

---

## Closing Output

![Goodbye Banner](assets/goodbye.png)

---

## Tech Stack & Low-Level Concepts
* **Architecture:** 16-Bit x86 Real Mode (`.MODEL SMALL`, `.STACK 100h`)
* **Assembler / Environment:** TASM / MASM, DOSBox
* **Concepts Demonstrated:** Register allocation (`AX`, `BX`, `CX`, `DX`, `SI`, `DI`), stack preservation (`PUSH`/`POP`), DOS interrupts (`INT 21h` functions `01h`, `02h`, `09h`, `0Ah`, `4Ch`), bitwise logic (`XOR`, `ROL`, `ROR`, `SHR`, `AND`), and 8086 short vs. near jump addressing.
