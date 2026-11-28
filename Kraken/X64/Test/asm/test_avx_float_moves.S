# Test vinsertf128, vmovlhps and vmovsd; each destination is first filled to check the bits they clear

subq $192, %rsp
movabsq $0x1d52490575ffc53d, %rcx
movq %rcx, 0(%rsp)
movabsq $0xe2a214e8bbe9c675, %rcx
movq %rcx, 8(%rsp)
movabsq $0x186c39e8c7bb69f6, %rcx
movq %rcx, 16(%rsp)
movabsq $0x3aa3897fcf4c6b6, %rcx
movq %rcx, 24(%rsp)
movabsq $0x64d4748ca3c77ebf, %rcx
movq %rcx, 32(%rsp)
movabsq $0x5c22c46963e968fd, %rcx
movq %rcx, 40(%rsp)
movabsq $0x8c656018eee38dc1, %rcx
movq %rcx, 48(%rsp)
movabsq $0xb2609a0bdd2b7550, %rcx
movq %rcx, 56(%rsp)
movabsq $0x3b9be05d0e8e2329, %rcx
movq %rcx, 64(%rsp)
movabsq $0x5bd0f521be84762b, %rcx
movq %rcx, 72(%rsp)
movabsq $0xa4e0689e1888df20, %rcx
movq %rcx, 80(%rsp)
movabsq $0x7ea3ef27e2e90528, %rcx
movq %rcx, 88(%rsp)
movabsq $0x7b81e5e0309e6043, %rcx
movq %rcx, 96(%rsp)
movabsq $0x5c3981a844ab26d8, %rcx
movq %rcx, 104(%rsp)
movabsq $0x99ba695ab78d8387, %rcx
movq %rcx, 112(%rsp)
movabsq $0xbcc0d1cd5a93145, %rcx
movq %rcx, 120(%rsp)
movq $3, %rcx

vmovdqu 0(%rsp), %ymm0
vmovdqu 32(%rsp), %ymm1
vinsertf128 $1, %xmm0, %ymm1, %ymm2
vinsertf128 $0, %xmm1, %ymm0, %ymm3
vinsertf128 $0xff, 16(%rsp), %ymm0, %ymm4
vinsertf128 $2, 72(%rsp), %ymm1, %ymm5
vmovdqu 64(%rsp), %ymm6
vmovlhps %xmm1, %xmm0, %xmm6
vmovdqu 96(%rsp), %ymm7
vmovlhps %xmm0, %xmm1, %xmm7
vmovdqu 32(%rsp), %ymm8
vmovlhps %xmm8, %xmm8, %xmm8
vmovdqu 0(%rsp), %ymm9
vmovsd 8(%rsp), %xmm9
vmovdqu 64(%rsp), %ymm10
vmovsd 40(%rsp,%rcx,8), %xmm10
vmovdqu 96(%rsp), %ymm11
vmovsd 3(%rsp), %xmm11
vmovsd 120(%rsp), %xmm12
vmovdqu 32(%rsp), %ymm13
vinsertf128 $1, %xmm13, %ymm13, %ymm13
addq $192, %rsp
