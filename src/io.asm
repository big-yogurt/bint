;
; Input/Output library
;

include "str.asm"
include "syscalls.asm"

STDIN = 0
STDOUT = 1
STDERR = 2

; flags for open syscall
RDONLY = 0
WRONLY = 1
RDWR = 2

; args:
;   rdi - int fd
;   rsi - const char *str
fprint_str:
    push rdx
    push rax

    ; get string size
    push rdi
    mov rdi, rsi
    call str_len
    mov rdx, rax
    pop rdi

    safe_syscall SC_WRITE

    pop rax
    pop rdx
    ret

; args:
;   rdi - const char *str
print_err:
    push rsi
    push rdi

    mov rsi, rdi
    mov rdi, STDERR
    call fprint_str

    pop rdi
    pop rsi
    ret

; args:
;   rdi - const char *str
print_str:
    push rsi
    push rdi

    mov rsi, rdi
    mov rdi, STDOUT
    call fprint_str

    pop rdi
    pop rsi
    ret

; args:
;   rdi - int fd
;   rsi - char ch
print_char:
    push rdx
    push rax

    mov [rsp], rsi
    mov rsi, rsp
    mov rdx, 1
    safe_syscall SC_WRITE

    pop rax
    pop rdx
    ret

; args:
;   rdi - unsigned long long int num
;print_uint:
;    push rax
;    push rsi
;    push rcx
;
;    mov rax, rdi
;    mov rsi, 10
;    xor rcx, rcx ; counter
;    .loop:
;        xor rdx, rdx
;        div rsi
;        
;        add rdx, '0'
;        push rdx
;        inc rcx
;
;        cmp rax, 0
;        je .print_loop
;        jmp .loop
;    .print_loop:
;        cmp rcx, 0
;        je .end
;
;        mov rdi, STDOUT
;        pop rsi
;        call print_char
;        dec rcx
;
;        jmp .print_loop
;    .end:
;        pop rcx
;        pop rsi
;        pop rax
;        ret
