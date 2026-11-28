# Test the AVX2 broadcasts, vpmovsx/zx, vextracti128, vinserti128, vpermq, vpermd, vpextrq and vptest;
# vptest's CF and ZF go into r14 and r15

subq $192, %rsp
movabsq $0x4a6f188a424e617b, %rcx
movq %rcx, 0(%rsp)
movabsq $0xe8d79f49af6d114c, %rcx
movq %rcx, 8(%rsp)
movabsq $0xcd502d42af1ffe0d, %rcx
movq %rcx, 16(%rsp)
movabsq $0xe3d6e4b9d96e182d, %rcx
movq %rcx, 24(%rsp)
movabsq $0xa6ea1c0d2f8b9e9d, %rcx
movq %rcx, 32(%rsp)
movabsq $0xaa8b230f3b05e392, %rcx
movq %rcx, 40(%rsp)
movabsq $0xde85eb9025ac45a0, %rcx
movq %rcx, 48(%rsp)
movabsq $0xa415c4c839a44721, %rcx
movq %rcx, 56(%rsp)
movabsq $0x2ff7c0fcbbe8f88d, %rcx
movq %rcx, 64(%rsp)
movabsq $0x1221b5a22155a41c, %rcx
movq %rcx, 72(%rsp)
movabsq $0xd885bbac88043e5f, %rcx
movq %rcx, 80(%rsp)
movabsq $0xbea4256e36c2a4c7, %rcx
movq %rcx, 88(%rsp)
movabsq $0x7ac5fed4b6ea010, %rcx
movq %rcx, 96(%rsp)
movabsq $0x2054fa816e7c0c6a, %rcx
movq %rcx, 104(%rsp)
movabsq $0xaf2529cad670a838, %rcx
movq %rcx, 112(%rsp)
movabsq $0xff7d5ec09bc03e20, %rcx
movq %rcx, 120(%rsp)
movl $0x00000005, 64(%rsp)
movl $0x00000002, 68(%rsp)
movl $0x0000000f, 72(%rsp)
movl $0xfffffff9, 76(%rsp)

vmovdqu 0(%rsp), %ymm0
vmovdqu 32(%rsp), %ymm1
vpbroadcastq %xmm1, %xmm2
vpbroadcastq 8(%rsp), %ymm3
vpbroadcastd 4(%rsp), %ymm4
vpbroadcastw 2(%rsp), %ymm5
vpbroadcastb %xmm1, %ymm6
vbroadcastsd 16(%rsp), %ymm7
vbroadcasti128 32(%rsp), %ymm8
vbroadcastf128 48(%rsp), %ymm9
vpmovsxbd 8(%rsp), %ymm10
vpmovsxbq 12(%rsp), %ymm11
vpmovzxbq %xmm1, %ymm12
vextracti128 $1, %ymm0, %xmm13
vextracti128 $1, %ymm1, 96(%rsp)
vmovdqu 96(%rsp), %xmm14
vinserti128 $1, %xmm0, %ymm1, %ymm15
vinserti128 $0, 16(%rsp), %ymm0, %ymm2
vpermq $0x1b, %ymm0, %ymm3
vpermd 32(%rsp), %ymm0, %ymm4
vmovdqu 64(%rsp), %ymm5
vpermd %ymm1, %ymm5, %ymm6
vpextrq $1, %xmm1, %rax
vpextrq $0, %xmm0, %rbx
vpextrq $1, %xmm0, 104(%rsp)
movq 104(%rsp), %rdx
vptest %ymm1, %ymm0
setb %r14b
sete %r15b
vpxor %xmm7, %xmm7, %xmm7
vptest %ymm1, %ymm7
setb %r8b
sete %r9b
vptest (%rsp), %xmm0
addq $192, %rsp
