SC_WRITE = 1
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
