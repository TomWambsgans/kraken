# Test VEX vxorps, vpaddq, vpsllq, vpsrlq, vpslldq and vpshufd, register and memory sources

subq $192, %rsp
movabsq $0xf2a74de452e6b438, %rcx
movq %rcx, 0(%rsp)
movabsq $0x6513270e269e0d37, %rcx
movq %rcx, 8(%rsp)
movabsq $0xc5c7fd0a6a3a450, %rcx
movq %rcx, 16(%rsp)
movabsq $0xd23f0824128b2f33, %rcx
movq %rcx, 24(%rsp)
movabsq $0x1818e811892f902b, %rcx
movq %rcx, 32(%rsp)
movabsq $0x9531985d5d9dc9f8, %rcx
movq %rcx, 40(%rsp)
movabsq $0xe8e25d940ed90475, %rcx
movq %rcx, 48(%rsp)
movabsq $0x36f675cc81e74ef5, %rcx
movq %rcx, 56(%rsp)
movabsq $0x1600a35a099950d8, %rcx
movq %rcx, 64(%rsp)
movabsq $0x6b0d549b6f03675a, %rcx
movq %rcx, 72(%rsp)
movabsq $0x3d9c172411e20b8f, %rcx
movq %rcx, 80(%rsp)
movabsq $0x8d116ece1738f7d9, %rcx
movq %rcx, 88(%rsp)
movabsq $0xf21ddb66cad4a26, %rcx
movq %rcx, 96(%rsp)
movabsq $0x90c192cfd3ac94af, %rcx
movq %rcx, 104(%rsp)
movabsq $0xf28c105d1fb17c23, %rcx
movq %rcx, 112(%rsp)
movabsq $0xa170b33839263059, %rcx
movq %rcx, 120(%rsp)

vmovdqu 0(%rsp), %ymm0
vmovdqu 32(%rsp), %ymm1
vxorps %ymm1, %ymm0, %ymm2
vxorps 64(%rsp), %xmm0, %xmm3
vpaddq %ymm1, %ymm0, %ymm4
vpaddq 64(%rsp), %xmm0, %xmm5
vpsllq $3, %ymm0, %ymm6
vpsrlq $63, %xmm1, %xmm7
vpsrlq $64, %ymm1, %ymm8
vpslldq $8, %xmm0, %xmm9
vpslldq $5, %ymm1, %ymm10
vpslldq $16, %ymm1, %ymm11
vpshufd $0xee, %ymm1, %ymm12
vpshufd $0x1b, 64(%rsp), %ymm13
vpsllq $1, %xmm1, %xmm14
vpsrlq $17, %ymm0, %ymm15
addq $192, %rsp
