# Test movbe loads and stores at 16, 32 and 64 bits

subq $32, %rsp
movq $0x0102030405060708, %rax
movq %rax, (%rsp)
movbeq (%rsp), %rbx              # rbx = 0x0807060504030201
movbel 4(%rsp), %ecx             # ecx = 0x04030201 (bytes 4..7 = 04 03 02 01), upper cleared
movq $-1, %rdx
movbew (%rsp), %dx               # dx = 0x0807, rest of rdx kept
movq $0x1122334455667788, %rsi
movbeq %rsi, 8(%rsp)
movq 8(%rsp), %rdi               # rdi = 0x8877665544332211
movl $0xAABBCCDD, %r8d
movbel %r8d, 16(%rsp)
movl 16(%rsp), %r9d              # r9 = 0xDDCCBBAA
addq $32, %rsp
