format ELF64 executable
entry _start

_start:
    mov rax, 0x3c
    mov rdi, 0
    syscall
