# Undefined flags: af, pf
# Test BMI2 bzhi: indices inside, at and past the width, an index register with high bits
# CF, ZF, SF and OF after each tested instruction are bytes of r13, r14, r15 and rbp, in order.

subq $64, %rsp
movq $0, 0(%rsp)
movq $0, 8(%rsp)
movq $0, 16(%rsp)
movq $0, 24(%rsp)

movq $-1, %rax
movq $12, %rcx
bzhiq %rcx, %rax, %r8            # r8 = 0xFFF
setb 0(%rsp)
sete 1(%rsp)
sets 2(%rsp)
seto 3(%rsp)
movq $0x1234, %rcx
bzhiq %rcx, %rax, %r9            # index byte 0x34 = 52: r9 = 2^52 - 1
setb 4(%rsp)
sete 5(%rsp)
sets 6(%rsp)
seto 7(%rsp)
movq $64, %rcx
bzhiq %rcx, %rax, %r10           # index past the width: r10 = rax, CF set
setb 8(%rsp)
sete 9(%rsp)
sets 10(%rsp)
seto 11(%rsp)
movl $40, %ecx
movl $0x89ABCDEF, %eax
movq $-1, %r11
bzhil %ecx, %eax, %r11d          # r11 = 0x89ABCDEF, CF and SF set
setb 12(%rsp)
sete 13(%rsp)
sets 14(%rsp)
seto 15(%rsp)
movq $0, %rcx
bzhiq %rcx, %rax, %r12           # r12 = 0, ZF set
setb 16(%rsp)
sete 17(%rsp)
sets 18(%rsp)
seto 19(%rsp)
movabsq $0x0102030405060708, %rdx
movq %rdx, 32(%rsp)
movq $20, %rcx
bzhiq %rcx, 32(%rsp), %rbx       # memory source: rbx = 0x60708
setb 20(%rsp)
sete 21(%rsp)
sets 22(%rsp)
seto 23(%rsp)

movq 0(%rsp), %r13
movq 8(%rsp), %r14
movq 16(%rsp), %r15
movq 24(%rsp), %rbp
addq $64, %rsp
