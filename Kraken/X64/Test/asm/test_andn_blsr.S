# Undefined flags: af, pf
# Test BMI1 andn and blsr, at 32 and 64 bits, with register and memory sources
# CF, ZF, SF and OF after each tested instruction are bytes of r13, r14, r15 and rbp, in order.

subq $64, %rsp
movq $0, 0(%rsp)
movq $0, 8(%rsp)
movq $0, 16(%rsp)
movq $0, 24(%rsp)

movabsq $0xF0F0F0F0F0F0F0F0, %rax
movabsq $0xFFFF0000FFFF0000, %rbx
andnq %rbx, %rax, %rcx           # rcx = 0x0F0F00000F0F0000
setb 0(%rsp)
sete 1(%rsp)
sets 2(%rsp)
seto 3(%rsp)
movabsq $0xFFFFFFFF12345678, %rax
movl $0xFFFFFFFF, %ebx
andnl %ebx, %eax, %edx           # edx = 0xEDCBA987, SF set, upper half cleared
setb 4(%rsp)
sete 5(%rsp)
sets 6(%rsp)
seto 7(%rsp)
movabsq $0x00FF00FF00FF00FF, %rsi
movq %rsi, 32(%rsp)
andnq 32(%rsp), %rsi, %rdi       # rdi = 0, ZF set
setb 8(%rsp)
sete 9(%rsp)
sets 10(%rsp)
seto 11(%rsp)
movabsq $0x8000000000000100, %rax
blsrq %rax, %r8                  # r8 = 0x8000000000000000, SF set
setb 12(%rsp)
sete 13(%rsp)
sets 14(%rsp)
seto 15(%rsp)
movq $0, %rax
blsrq %rax, %r9                  # r9 = 0, CF set (zero source)
setb 16(%rsp)
sete 17(%rsp)
sets 18(%rsp)
seto 19(%rsp)
movl $0xA0, 40(%rsp)
movq $-1, %r10
blsrl 40(%rsp), %r10d            # r10 = 0x80
setb 20(%rsp)
sete 21(%rsp)
sets 22(%rsp)
seto 23(%rsp)

movq 0(%rsp), %r13
movq 8(%rsp), %r14
movq 16(%rsp), %r15
movq 24(%rsp), %rbp
addq $64, %rsp
