format ELF64 executable

include "io.asm"

TAPE_SIZE = 30000

SEEK_SET = 0
SEEK_CUR = 1
SEEK_END = 2

entry _start
_start:
    ; check arguments
    mov rax, [rsp] ; argc
    cmp rax, 2
    jl err_enter_file_name

    ; open file
    mov rdi, [rsp+16] ; first command line argument (file name)
    mov rsi, RDONLY
    safe_syscall SC_OPEN

    ; check descriptor
    cmp eax, 0
    jl err_fd

    ; execute program
    mov rbx, rax ; save fp
    xor rcx, rcx ; cursor
    .exec_iter:
        ; check cursor
        cmp rcx, TAPE_SIZE
        
        ; read byte
        mov rdi, rbx
        mov rsi, rsp
        mov rdx, 1
        safe_syscall SC_READ

        ; check EOF (eax == 0)
        cmp eax, 0
        je .end_exec

        ; exec
        cmp [rsp], byte '.'
        je .output_byte
        cmp [rsp], byte ','
        je .input_byte
        cmp [rsp], byte '+'
        je .inc_cell
        cmp [rsp], byte '-'
        je .dec_cell
        cmp [rsp], byte '<'
        je .prev_cell
        cmp [rsp], byte '>'
        je .next_cell
        cmp [rsp], byte '['
        je .loop_begin
        cmp [rsp], byte ']'
        je .loop_end
        jmp .exec_iter ; ignore unknown symbol

        .output_byte:
            mov rdi, STDOUT
            mov rsi, [tape+rcx]
            call print_char
            jmp .exec_iter

        .input_byte:
            mov rdi, STDIN
            mov rsi, tape
            add rsi, rcx
            mov rdx, 1
            safe_syscall SC_READ
            jmp .exec_iter

        .inc_cell:
            add byte [tape+rcx], 1
            jmp .exec_iter

        .dec_cell:
            sub byte [tape+rcx], 1
            jmp .exec_iter

        .prev_cell:
            cmp rcx, 0
            je err_out_of_tape
            dec rcx
            jmp .exec_iter

        .next_cell:
            cmp rcx, TAPE_SIZE-1
            je err_out_of_tape
            inc rcx
            jmp .exec_iter
        
        .loop_begin:
            cmp byte [tape+rcx], byte 0
            je .skip_loop
            jmp .exec_iter

            .skip_loop:
                mov r8, 1 ; brace counter
                .skip_loop_loop:
                    ; check cell
                    cmp r8, 0
                    je .exec_iter

                    ; read symbol
                    mov rdi, rbx
                    mov rsi, rsp
                    mov rdx, 1
                    safe_syscall SC_READ

                    ; check symbol
                    cmp byte [rsp], byte '['
                    je .one_more_loop_begin
                    cmp byte [rsp], byte ']'
                    je .one_more_loop_end
                    jmp .skip_loop_loop

                    .one_more_loop_begin:
                        inc r8
                        jmp .skip_loop_loop
                    .one_more_loop_end:
                        dec r8
                        jmp .skip_loop_loop

        .loop_end:
            cmp byte [tape+rcx], byte 0
            jne .go_to_loop_begin
            jmp .exec_iter

            .go_to_loop_begin:
                mov r8, 1 ; brace counter
                .go_to_loop_begin_loop:
                    cmp r8, 0
                    je .exec_iter

                    ; move back
                    mov rdi, rbx
                    mov rsi, -2
                    mov rdx, SEEK_CUR
                    safe_syscall SC_LSEEK

                    ; read symbol
                    mov rdi, rbx
                    mov rsi, rsp
                    mov rdx, 1
                    safe_syscall SC_READ

                    ; check symbol
                    cmp byte [rsp], byte '['
                    je .one_more_loop_begin_
                    cmp byte [rsp], byte ']'
                    je .one_more_loop_end_
                    jmp .go_to_loop_begin_loop

                    .one_more_loop_begin_:
                        dec r8
                        jmp .go_to_loop_begin_loop
                    .one_more_loop_end_:
                        inc r8
                        jmp .go_to_loop_begin_loop

    .end_exec:

    ; close file
    mov rdi, rbx
    safe_syscall SC_CLOSE

    mov rdi, 0
    call exit

err_enter_file_name:
    mov rdi, msg_enter_file_name
    call print_err

    mov rdi, 1
    call exit

err_fd:
    mov rdi, msg_no_such_file
    call print_err

    mov rdi, 1
    call exit

err_out_of_tape:
    mov rdi, msg_out_of_tape
    call print_err

    mov rdi, 1
    call exit

msg_enter_file_name: db "Error: enter file name", NL, 0
msg_no_such_file: db "Error: no such file", NL, 0
msg_out_of_tape: db "RuntimeError: cursor out of tape", NL, 0

tape: rb TAPE_SIZE
