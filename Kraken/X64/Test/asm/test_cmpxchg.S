# Test cmpxchg: matching and not, memory and register destinations, 32 and 64 bits, with and without lock
# CF, ZF, SF and OF after each tested instruction are bytes of r13, r14, r15 and rbp, in order.

subq $64, %rsp
movq $0, 0(%rsp)
movq $0, 8(%rsp)
movq $0, 16(%rsp)
movq $0, 24(%rsp)

movq $100, 32(%rsp)
movq $100, %rax
movq $7, %rcx
lock cmpxchgq %rcx, 32(%rsp)     # match: (32(%rsp)) = 7, ZF set
setb 0(%rsp)
sete 1(%rsp)
sets 2(%rsp)
seto 3(%rsp)
movq 32(%rsp), %rbx
movq $5, %rax
cmpxchgq %rcx, 32(%rsp)          # mismatch: rax = 7, memory kept, CF set from 5 - 7
setb 4(%rsp)
sete 5(%rsp)
sets 6(%rsp)
seto 7(%rsp)
movq %rax, %rdx
movq 32(%rsp), %rsi
movl $0x11, 40(%rsp)
movq $-1, %rax
movl $0x22, %ecx
lock cmpxchgl %ecx, 40(%rsp)     # mismatch at 32 bits: eax = 0x11, upper half cleared
setb 8(%rsp)
sete 9(%rsp)
sets 10(%rsp)
seto 11(%rsp)
movq %rax, %rdi
movl 40(%rsp), %r8d
movq $3, %rax
movq $3, %r9
movq $9, %r10
cmpxchgq %r10, %r9               # register destination, match: r9 = 9
setb 12(%rsp)
sete 13(%rsp)
sets 14(%rsp)
seto 15(%rsp)
movabsq $0xFFFFFFFF00000004, %rax
movabsq $0xAAAAAAAA00000006, %r11
movl $1, %r12d
cmpxchgl %r12d, %r11d            # register destination, mismatch: eax = 6, r11 untouched
setb 16(%rsp)
sete 17(%rsp)
sets 18(%rsp)
seto 19(%rsp)

movq 0(%rsp), %r13
movq 8(%rsp), %r14
movq 16(%rsp), %r15
movq 24(%rsp), %rbp
addq $64, %rsp
