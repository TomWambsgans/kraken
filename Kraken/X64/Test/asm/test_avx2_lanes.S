# Test vextracti128, vinserti128, vpermq, vpermd, vpextrq and vptest; vptest's CF and ZF are bytes of r14 and r15

subq $192, %rsp
movabsq $0x6a06e9ab85a0bcc1, %rcx
movq %rcx, 0(%rsp)
movabsq $0x4dad2986ce834960, %rcx
movq %rcx, 8(%rsp)
movabsq $0x5d998017f5e2fc57, %rcx
movq %rcx, 16(%rsp)
movabsq $0x2cb85f3f4a24e39a, %rcx
movq %rcx, 24(%rsp)
movabsq $0xb48438b5c41f9dfd, %rcx
movq %rcx, 32(%rsp)
movabsq $0x8a4996efb447c0ce, %rcx
movq %rcx, 40(%rsp)
movabsq $0x473d212ba950666d, %rcx
movq %rcx, 48(%rsp)
movabsq $0xeae0d2c11c339464, %rcx
movq %rcx, 56(%rsp)
movabsq $0x3fb81d2706e55426, %rcx
movq %rcx, 64(%rsp)
movabsq $0xd0b0090d62590992, %rcx
movq %rcx, 72(%rsp)
movabsq $0x6b68b48ebf13c171, %rcx
movq %rcx, 80(%rsp)
movabsq $0xdc159e6a409c38f2, %rcx
movq %rcx, 88(%rsp)
movabsq $0xcd68615c80690847, %rcx
movq %rcx, 96(%rsp)
movabsq $0xa3f96f0e51436d1f, %rcx
movq %rcx, 104(%rsp)
movabsq $0xaf371d87d8a8f065, %rcx
movq %rcx, 112(%rsp)
movabsq $0xb969ec07f1f83a79, %rcx
movq %rcx, 120(%rsp)
movl $5, 64(%rsp)
movl $2, 68(%rsp)
movl $15, 72(%rsp)
movl $0xfffffff9, 76(%rsp)
movq $0, %r8
movq $0, %r9
movq $0, %r10
movq $0, %r11
movq $0, %r12
movq $0, %r13

vmovdqu 0(%rsp), %ymm0
vmovdqu 32(%rsp), %ymm1
vextracti128 $1, %ymm0, %xmm2
vextracti128 $0xff, %ymm1, 96(%rsp)
vmovdqu 96(%rsp), %xmm3
vinserti128 $1, %xmm0, %ymm1, %ymm4
vinserti128 $2, 16(%rsp), %ymm0, %ymm5
vpermq $0x1b, %ymm0, %ymm6
vpermq $0xd8, 32(%rsp), %ymm7
vpermd 32(%rsp), %ymm0, %ymm8
vmovdqu 64(%rsp), %ymm9
vpermd %ymm1, %ymm9, %ymm10
vpextrq $1, %xmm1, %rax
vpextrq $0, %xmm0, %rbx
vpextrq $3, %xmm0, 104(%rsp)
movq 104(%rsp), %rdx
movl $0, %r14d
movl $0, %r15d
vptest %ymm1, %ymm0
setb %r14b
sete %r15b
vpxor %xmm11, %xmm11, %xmm11
vptest %ymm1, %ymm11
setb %r8b
sete %r9b
vptest %ymm0, %ymm0
setb %r10b
sete %r11b
sets %r12b
seto %r13b
vptest (%rsp), %xmm0
