# Test VEX vpblendw, vpblendvb and the byte and word interleaves

subq $192, %rsp
movabsq $0x5ed34fe53a096533, %rcx
movq %rcx, 0(%rsp)
movabsq $0x6018366cf658f7a7, %rcx
movq %rcx, 8(%rsp)
movabsq $0x317017a6205738d1, %rcx
movq %rcx, 16(%rsp)
movabsq $0xb3510b0b46ee1da, %rcx
movq %rcx, 24(%rsp)
movabsq $0x230824d215ceb3a1, %rcx
movq %rcx, 32(%rsp)
movabsq $0xcfaf00103f584ad4, %rcx
movq %rcx, 40(%rsp)
movabsq $0x81a0d5b3ffc6e35c, %rcx
movq %rcx, 48(%rsp)
movabsq $0x6694f229359b1548, %rcx
movq %rcx, 56(%rsp)
movabsq $0x7c15471a4517d6c, %rcx
movq %rcx, 64(%rsp)
movabsq $0x7cc661e97589ca4a, %rcx
movq %rcx, 72(%rsp)
movabsq $0x63f65da874007cb4, %rcx
movq %rcx, 80(%rsp)
movabsq $0x92b850ad7eb72f82, %rcx
movq %rcx, 88(%rsp)
movabsq $0xe5b8063831360a40, %rcx
movq %rcx, 96(%rsp)
movabsq $0x67164890d49d0ac1, %rcx
movq %rcx, 104(%rsp)
movabsq $0x7c2f7ad016edc5d4, %rcx
movq %rcx, 112(%rsp)
movabsq $0xc24f6aa83bf36a14, %rcx
movq %rcx, 120(%rsp)

vmovdqu 0(%rsp), %ymm0
vmovdqu 32(%rsp), %ymm1
vpblendw $0xaa, %ymm1, %ymm0, %ymm2
vpblendw $0x96, 64(%rsp), %xmm0, %xmm3
vpblendvb %ymm1, %ymm0, %ymm2, %ymm4
vpblendvb %xmm0, 96(%rsp), %xmm1, %xmm5
vpunpcklbw %ymm1, %ymm0, %ymm6
vpunpckhbw %xmm1, %xmm0, %xmm7
vpunpcklwd %ymm1, %ymm0, %ymm8
vpunpckhwd 64(%rsp), %ymm0, %ymm9
vpunpcklbw 64(%rsp), %xmm1, %xmm10
vpunpckhwd %xmm0, %xmm1, %xmm11
addq $192, %rsp
