# Test cmpxchg (matching and not, memory and register destinations), xadd, the lock prefix and pause;
# CF, ZF, SF and OF of each go into r15 (r14 is scratch)

movl $0, %r14d
movl $0, %r15d
subq $32, %rsp
movq $100, (%rsp)
movq $100, %rax
movq $7, %rcx
lock cmpxchgq %rcx, (%rsp)       # flags: match: (%rsp) = 7, ZF set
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
movq (%rsp), %rbx
movq $5, %rax
cmpxchgq %rcx, (%rsp)            # flags: mismatch: rax = 7, (%rsp) kept, ZF clear, CF from 5 - 7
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
movq (%rsp), %rdx

movl $0x11, 8(%rsp)
movq $-1, %rax
movl $0x22, %ecx
lock cmpxchgl %ecx, 8(%rsp)      # flags: mismatch at 32 bits: eax = 0x11, rax upper cleared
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
movl 8(%rsp), %esi

movq $3, %rax
movq $3, %r8
movq $9, %r9
cmpxchgq %r9, %r8                # flags: register destination, match: r8 = 9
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

movq $40, 16(%rsp)
movq $2, %r10
lock xaddq %r10, 16(%rsp)        # flags: r10 = 40, (16(%rsp)) = 42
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
movq 16(%rsp), %r11
movl $0xFFFFFFFF, %r12d
movl $1, %r13d
xaddl %r13d, %r12d               # flags: r13 = 0xFFFFFFFF, r12 = 0, CF and ZF set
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
pause
addq $32, %rsp
