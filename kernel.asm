;
        ; AssilDOS Operating System Kernel Core
        ; Inspired by FreeDOS Architecture
        ;
        ; Licensed under GNU General Public License v3.0 (GPL-3.0)
        ; by Assil Kerr
        ;

        cpu 8086
        org 0x7c00              ; Loaded at standard boot sector address

start:
        cli                     ; Disable interrupts during segment alignment
        xor ax, ax
        mov ds, ax
        mov es, ax
        mov ss, ax
        mov sp, 0x7c00          ; Secure stack location safely below code
        sti                     ; Re-enable interrupts

        ; -------------------------------------------------------------
        ; Register custom Int 0x21 System Service Call Handler
        ; -------------------------------------------------------------
        mov word [0x21 * 4], int21_handler
        mov word [0x21 * 4 + 2], 0x0000

        ; Print active configuration splash screen
        mov si, welcome_msg
        mov ah, 0x09
        int 0x21

shell_prompt:
        ; Display standard command line path locator
        mov si, prompt_str
        mov ah, 0x09
        int 0x21

        ; Read interactive keyboard string input
        mov di, input_buffer
        call read_string

        ; Basic command evaluation
        mov si, input_buffer
        cmp byte [si], 0
        je shell_prompt         ; Empty line loopback

        ; Check for 'ver' command
        mov di, cmd_ver
        call strcmp
        jc show_version

        ; Check for 'cls' command
        mov di, cmd_cls
        call strcmp
        jc clear_screen

        ; Unknown command display route
        mov si, bad_command
        mov ah, 0x09
        int 0x21
        jmp shell_prompt

show_version:
        mov si, version_msg
        mov ah, 0x09
        int 0x21
        jmp shell_prompt

clear_screen:
        mov ax, 0x0003          ; Reset to text mode 80x25 (clears screen)
        int 0x10
        jmp shell_prompt

; -------------------------------------------------------------
; Int 0x21 - AssilDOS System Call Multiplexer
; -------------------------------------------------------------
int21_handler:
        push bp
        push bx
        push cx
        push dx
        push si
        push di
        push ds
        push es

        xor bx, bx
        mov ds, bx              ; Ensure clean data segment addressing

        cmp ah, 0x4C            ; AH = 0x4C: Terminate Program Route
        je .terminate
        cmp ah, 0x09            ; AH = 0x09: Print Dollar-Terminated String
        je .print_str
        cmp ah, 0x02            ; AH = 0x02: Character Output Routine
        je .char_out
        iret

.terminate:
        pop es
        pop ds
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop bp
        jmp shell_prompt        ; Return safely back to command shell loop

.print_str:
        lodsb
        cmp al, 0               ; Null terminator protection
        je .done
        cmp al, '$'             ; DOS legacy string terminator support
        je .done
        mov ah, 0x0E
        mov bx, 0x0007
        int 0x10
        jmp .print_str
.done:
        jmp .exit

.char_out:
        mov al, dl
        mov ah, 0x0E
        mov bx, 0x0007
        int 0x10
        jmp .exit

.exit:
        pop es
        pop ds
        pop di
        pop si
        pop dx
        pop cx
        pop bx
        pop bp
        iret

; --- Subroutines ---

read_string:
        xor cx, cx
.loop:
        mov ah, 0x00
        int 0x16                ; Read raw keystroke
        cmp al, 0x0D            ; Enter key pressed?
        je .end
        cmp al, 0x08            ; Backspace pressed?
        je .backspace
        cmp cx, 64              ; Max string boundary limit
        jae .loop
        
        stosb                   ; Store key down character
        inc cx
        mov ah, 0x0E
        mov bx, 0x0007
        int 0x10                ; Echo on-screen
        jmp .loop

.backspace:
        jcxz .loop              ; Buffer empty trap
        dec di
        dec cx
        ; Visual backspace formatting sequence
        mov ah, 0x0E
        mov al, 0x08
        int 0x10
        mov al, ' '
        int 0x10
        mov al, 0x08
        int 0x10
        jmp .loop
.end:
        mov byte [di], 0        ; Append null terminator
        ; Carriage return newline line-feed expansion sequence
        mov ah, 0x0E
        mov al, 0x0D
        int 0x10
        mov al, 0x0A
        int 0x10
        ret

strcmp:
.loop:
        mov al, [si]
        mov bl, [di]
        cmp al, bl
        jne .not_equal
        cmp al, 0
        je .equal
        inc si
        inc di
        jmp .loop
.not_equal:
        clc
        ret
.equal:
        stc
        ret

; --- Data Segment Configuration ---
welcome_msg     db "AssilDOS Kernel v1.0", 0x0D, 0x0A, 0
prompt_str      db "A:\>", 0
version_msg     db "AssilDOS Core Revision 2026.06", 0x0D, 0x0A, 0
bad_command     db "Bad command or file name", 0x0D, 0x0A, 0

cmd_ver         db "ver", 0
cmd_cls         db "cls", 0

input_buffer    times 64 db 0

        ; Signature padding block alignment configuration
        times 510-($-$$) db 0
        dw 0xAA55               ; Standard boot sector footprint verification