# AssilDOS

AssilDOS is a minimal 16-bit real-mode Disk Operating System kernel inspired by the foundational architecture of FreeDOS. Written entirely in x86 Assembly, it manages low-level CPU state initialization, implements a custom interactive command line interface (CLI), and exposes the standard `int 0x21` system service multiplexer vector for user-space automation.

## activity 
AssilDOS v1.0 is no longer active and replaced by AssilOS 1.2

## 🧠 System Architecture Overview

AssilDOS structures real-mode conventional memory boundaries safely to maximize transient program execution space while providing core operating services.

* **Memory Address `0x0000:0x0000`**: Real-mode Interrupt Vector Table (IVT) - hooked to handle native system calls.
* **Memory Address `0x0000:0x7C00`**: AssilDOS Kernel Base execution space (512-byte monolithic boot block layout).
* **Memory Address `0x0000:0x7C00` downwards**: Managed internal hardware stack framework.

## 🛠️ Features Implemented

* **Monolithic Interrupt Binding**: Hooks software vector handler `int 0x21` to process API subsystem executions.
* **Command Line Subsystem**: Built-in CLI supporting system state queries (`ver`), screen refresh operations (`cls`), and strict invalid instruction fallback handling.
* **Character Streaming Layer**: Real-time TTY character processing and echo management supporting destructive string backspacing boundaries.
* **DOS String Interoperability**: Implements internal byte streaming handlers supporting both modern null-terminated blocks and legacy `$` dollar-sign terminated streams (`AH=0x09`).

## 🚀 Building and Running

### Prerequisites
You will need the Netwide Assembler (NASM) to compile the source code and an emulator like QEMU or VirtualBox to execute the binary.

### Compilation
Open your terminal window inside the project directory and assemble the raw sector distribution image:

```bash
nasm -f bin kernel.asm -o assildos.img
