# Test cmpxchg storing through an address built from the accumulator, which it may also write

subq $32, %rsp
leaq 0(%rsp), %rax
movq %rax, 0(%rsp)
movq $9, %rcx
cmpxchgq %rcx, (%rax)            # match: (%rsp) = 9, rax unchanged
movq 0(%rsp), %rbx
leaq 8(%rsp), %rax
movq $5, 8(%rsp)
cmpxchgq %rcx, (%rax)            # mismatch: rax = 5, the old value written back at the old rax
movq 8(%rsp), %rdx
xorl %esi, %esi
addq $32, %rsp
