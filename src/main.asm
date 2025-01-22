format ELF64 executable

include "io.asm"
include "syscalls.asm"

entry _start
_start:
    ; check arguments
    mov rax, [rsp] ; argc
    cmp rax, 2
    jl err_enter_file_name

    mov rax, 60
    mov rdi, 0
    syscall

err_enter_filename:
    mov rdi, msg_enter_file_name
    call print_err

    mov rax, SC_EXIT
    mov rdi, 1
    syscall

msg_enter_file_name: db "Error: enter file name", NL, 0
