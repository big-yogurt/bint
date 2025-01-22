NL = 10 ; new line char
NCH = 0 ; null character

; args:
;   rdi - const char *str
; return:
;   rax - size_t len
str_len:
    xor rax, rax ; len
    .loop:
        cmp [rdi+rax], byte NCH ; check end of string
        je .end
        inc rax
        jmp .loop
    .end:
        ret
