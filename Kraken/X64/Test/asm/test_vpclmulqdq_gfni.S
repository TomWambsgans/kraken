# Test vpclmulqdq (every quadword selection) and vgf2p8affineqb, at 128 and 256 bits

subq $192, %rsp
movabsq $0xdda1494c73cf256d, %rcx
movq %rcx, 0(%rsp)
movabsq $0xdb5b5fab8f4d3e27, %rcx
movq %rcx, 8(%rsp)
movabsq $0xc7fde805ec99108d, %rcx
movq %rcx, 16(%rsp)
movabsq $0x73ab48767734d7c1, %rcx
movq %rcx, 24(%rsp)
movabsq $0xdae445508201e2bd, %rcx
movq %rcx, 32(%rsp)
movabsq $0x309d6b79965eda32, %rcx
movq %rcx, 40(%rsp)
movabsq $0xcdcc69292f45e678, %rcx
movq %rcx, 48(%rsp)
movabsq $0x79cb9e86830c71c2, %rcx
movq %rcx, 56(%rsp)
movabsq $0x9d2c67eda13ffe79, %rcx
movq %rcx, 64(%rsp)
movabsq $0x2fa91425cb008853, %rcx
movq %rcx, 72(%rsp)
movabsq $0x7253edc618187993, %rcx
movq %rcx, 80(%rsp)
movabsq $0x244caf9c4dabb481, %rcx
movq %rcx, 88(%rsp)
movabsq $0x89e7d15f17362f25, %rcx
movq %rcx, 96(%rsp)
movabsq $0xe3eff9c0cf44dd3f, %rcx
movq %rcx, 104(%rsp)
movabsq $0xa26b7f62b1852f27, %rcx
movq %rcx, 112(%rsp)
movabsq $0x986e86cb0ab8ab67, %rcx
movq %rcx, 120(%rsp)

vmovdqu 0(%rsp), %ymm0
vmovdqu 32(%rsp), %ymm1
vpclmulqdq $0x00, %ymm1, %ymm0, %ymm2
vpclmulqdq $0x01, %ymm1, %ymm0, %ymm3
vpclmulqdq $0x10, %ymm1, %ymm0, %ymm4
vpclmulqdq $0x11, %ymm1, %ymm0, %ymm5
vpclmulqdq $0x11, %xmm1, %xmm0, %xmm6
vpclmulqdq $0x00, 64(%rsp), %xmm1, %xmm7
vgf2p8affineqb $0, %ymm1, %ymm0, %ymm8
vgf2p8affineqb $0x63, %ymm0, %ymm1, %ymm9
vgf2p8affineqb $0, 64(%rsp), %xmm0, %xmm10
movabsq $0x0102040810204080, %rcx
vmovq %rcx, %xmm11
vpunpcklqdq %xmm11, %xmm11, %xmm11
vgf2p8affineqb $0, %xmm11, %xmm0, %xmm12
addq $192, %rsp
