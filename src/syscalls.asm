; whence (for seek syscall)
SEEK_SET = 0
SEEK_CUR = 1
SEEK_END = 2

; flags for open syscall
RDONLY = 0
WRONLY = 1
RDWR = 2

; syscalls
SC_READ = 0
SC_WRITE = 1
SC_OPEN = 2
SC_CLOSE = 3
SC_LSEEK = 8
SC_EXIT = 60

; this is needed because syscall modifies rcx and r11
macro safe_syscall syscall_num {
    push rcx
    push r11

    mov rax, syscall_num
    syscall

    pop r11
    pop rcx
}

; args:
;   rdi - int status
; no return
exit:
    mov rax, SC_EXIT
    syscall
