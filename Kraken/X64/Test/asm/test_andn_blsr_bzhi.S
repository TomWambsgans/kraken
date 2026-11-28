# Undefined flags: af, pf
# Test BMI1 andn and blsr, and BMI2 bzhi; CF, ZF, SF and OF of each go into r15 (r14 is scratch)

movl $0, %r14d
movl $0, %r15d
movq $0xF0F0F0F0F0F0F0F0, %rax
movq $0xFFFF0000FFFF0000, %rbx
andnq %rbx, %rax, %rcx           # flags: rcx = ~rax & rbx = 0x0F0F00000F0F0000
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
movl $0x12345678, %eax
movl $0xFFFFFFFF, %ebx
andnl %ebx, %eax, %edx           # flags: edx = 0xEDCBA987, rdx upper cleared
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
movq $0x00FF00FF00FF00FF, %rsi
pushq %rsi
andnq (%rsp), %rsi, %rdi         # flags: rdi = 0, ZF set
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
popq %rsi

movq $0x8000000000000100, %rax
blsrq %rax, %r8                  # flags: r8 = 0x8000000000000000, SF set
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
movq $0, %rax
blsrq %rax, %r9                  # flags: r9 = 0, CF set (zero source)
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
movl $0xA0, %eax
pushq %rax
blsrl (%rsp), %r10d              # flags: r10 = 0x80
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
popq %rax

movq $0xFFFFFFFFFFFFFFFF, %rax
movq $12, %rcx
bzhiq %rcx, %rax, %r11           # flags: r11 = 0xFFF
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
movq $0x1234, %rcx               # index byte 0x34 = 52
bzhiq %rcx, %rax, %r12           # flags: r12 = 2^52 - 1
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
movq $64, %rcx
bzhiq %rcx, %rax, %r13           # flags: index past the width, r13 = rax, CF set
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
movl $40, %ecx
movl $0x89ABCDEF, %eax
bzhil %ecx, %eax, %ebx           # flags: rbx = 0x89ABCDEF, CF set, SF set
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
movq $0, %rcx
bzhiq %rcx, %rax, %rdx           # flags: rdx = 0, ZF set
setb %r14b
shlq $4, %r15
orq %r14, %r15
sete %r14b
shlq $1, %r14
orq %r14, %r15
sets %r14b
shlq $2, %r14
orq %r14, %r15
seto %r14b
shlq $3, %r14
orq %r14, %r15
movl $0, %r14d
