module

/-
  Round-trip tests for the AT&T printer: `parse (toATT p) = .ok p` for programs
  `p` produced by `parse`.
-/

import Kraken.X64.Parser
meta import Kraken.X64.Parser
import Kraken.X64.PrintATT
meta import Kraken.X64.PrintATT
import Kraken.X64.Semantics
meta import Kraken.X64.Semantics

open Lean Meta Kraken.X64 Kraken.X64.Parser Kraken.Parser

/-- `s` parses, and printing the result then re-parsing gives the same program. -/
def roundtrips (s : String) : MetaM Bool := do
  let p ← Meta.parse s
  let p' ← Meta.parse (toATT p)
  return p' == p

/-- clang `-O2` output for `switch (x) { case 0: return 10; case 1: return 20; case 2: return 30;
default: return 0; }`, with its jump table behind the code. -/
def jumpTable : String :=
  "sel:\n  cmpl $2, %edi\n  ja .Ldefault\n  movl %edi, %eax\n  leaq .LJTI0_0(%rip), %rcx\n  movslq (%rcx,%rax,4), %rax\n  addq %rcx, %rax\n  jmp %rax\n.Lcase0:\n  movl $10, %eax\n  ret\n.Lcase1:\n  movl $20, %eax\n  ret\n.Lcase2:\n  movl $30, %eax\n  ret\n.Ldefault:\n  xorl %eax, %eax\n  ret\n  .align 4\n.LJTI0_0:\n  .long .Lcase0 - .LJTI0_0\n  .long .Lcase1 - .LJTI0_0\n  .long .Lcase2 - .LJTI0_0\n"

/-- One line per `Operation`/`AvxOperation` constructor and operand form. -/
def corpus : List String := [
  -- data movement, all widths and operand kinds
  "movq $42, %rax", "movl $-1, %r9d", "movw %ax, %r15w", "movb %ah, %sil",
  "movabsq $0xFFFFFFFFFFFFFFFF, %rdx", "movq $-9223372036854775808, %rdx",
  "movq sym, %rax", "movq $sym+8, %rax", "movq sym-4(%rax), %rcx", "addq 16, %rax", "pushq sym",
  "movq 8(%rsp), %rax", "movq %rax, -16(%rbp,%rcx,8)",
  "movb $1, (%eax)", "movl %eax, 4(%r8d,%r9d,2)", "movq (%rax,%rbx), %rcx",
  "movq 8(%rip), %rax", "movsx %al, %ecx", "movzx %bx, %rdx", "movsbq %al, %rax",
  "movzwl %cx, %edx", "movsbl (%rsp), %ecx", "movzwq 8(%rax), %rdx", "movslq (%rax), %rbx",
  "movsxd %eax, %rbx", "pushq %rbx", "pushq $7", "pushw (%rsp)", "popq %rax", "popq 8(%rsp)",
  "sete %al", "setnz 3(%rsp)", "setb %dh", "setae %bl", "seta %cl", "setbe %al",
  "setl %al", "setle %al", "seto %al", "setno %al", "sets %al", "setns %al",
  "setp %al", "setnp %al", "setge %al", "setg %al",
  "cmovz %rax, %rbx", "cmovl (%rsp), %ecx", "cmovge %rax, %rbx", "cmovg (%rsp), %ecx",
  "movsb", "movsq", "rep movsb", "rep movsl", "stosw", "rep stosb", "rep stosq",
  "addr32 movsb", "addr32 rep movsq", "addr32 stosl", "addr32 rep stosw",
  -- arithmetic
  "leaq 8(%rax,%rbx,4), %rcx", "leal (%eax), %ecx", "lea sym(%rip), %rax",
  "leaq 24(,%rcx,8), %rax", "leaq (,%r9,4), %rax", "leal -8(,%ecx,2), %eax",
  "movq sym(,%rdx), %rax", "movb %al, (,%ecx,1)", "leaq (,%ecx,8), %rax",
  "\tmovq\t%rax,\t%r12", "\taddq\t$1,\t%rcx",
  "addq $1, %rax", "addb %al, (%rsp)", "adcl (%rsp), %eax", "adcx %rax, %rbx",
  "adox (%rsp), %ecx", "incq %rax", "incb (%rsp)", "decw %ax", "negl %eax",
  "subq %rax, %rbx", "sbbb $1, %al", "cmpq $0, (%rsp)", "cmpl %eax, %ebx",
  "mulq %rbx", "mulb (%rsp)", "mulx %rax, %rbx, %rcx", "mulxl (%rsp), %eax, %ebx",
  "imulq %rbx", "imulw %ax, %bx", "imulq (%rsp), %rbx", "imulq $3, %rax, %rbx",
  "imull $-3, (%rsp), %eax", "divb %bl", "divw %cx", "divl (%rsp)", "divq %rbx", "divb (%rsp)",
  -- bitwise
  "testq $1, %rax", "testb %al, (%rsp)", "andq %rax, %rbx", "notq %rax",
  "orw $5, %ax", "xorl %eax, %eax",
  "shlq %rax", "shlq $3, %rax", "shlb %cl, (%rsp)", "salq $1, %rax",
  "shrw $2, %ax", "sarl %cl, %eax", "shldq $4, %rax, %rbx", "shrd %cl, %ax, (%rsp)",
  "rolq $1, %rax", "rorb %cl, %al", "rclq $1, %rax", "rcrl %cl, (%rsp)",
  "bswap %eax", "bswapq %rax",
  "bt %rcx, %rax", "btq $63, %r15", "btl %ecx, %eax", "bt $31, %r9d",
  "btw %cx, %ax", "bt $15, %r15w",
  "bts %rax, %rax", "btsq $255, %r15", "btsl %r9d, %eax", "bts $32, %r9d",
  "btsw %cx, %ax", "bts $15, %r15w",
  "btq $sym, %rax", "btsl $sym+8, %eax", "btw $end-start, %ax",
  -- flag control
  "cld", "std",
  "tzcnt %rax, %rbx", "tzcntl (%rsp), %eax", "lzcnt %rcx, %rdx", "bsr %eax, %ecx",
  "popcnt %rax, %rbx", "btcq $3, %rax", "btcl %eax, (%rsp)", "xchgq %rax, (%rsp)",
  "andn %rax, %rbx, %rcx", "andnq (%rsp), %rbx, %rcx", "andnl %eax, %ebx, %ecx",
  "blsr %rax, %rbx", "blsrl (%rsp), %eax", "bzhi %rcx, %rax, %rbx", "bzhiq %rcx, (%rsp), %rbx",
  "movbe (%rsp), %eax", "movbeq %rax, 8(%rsp)", "movbew (%rsp), %ax",
  "cmpxchg %ecx, (%rbx)", "lock cmpxchgq %rcx, 8(%rsp)", "cmpxchg %rcx, %rdx", "ud2",
  "rorx $7, %rax, %rbx", "shlx %rcx, (%rsp), %rax", "shrx %ecx, %eax, %edx", "sarx %rcx, %rax, %rbx",
  -- control flow
  "foo:\n  jmp foo", "je foo", "jne .L1", "jb foo", "jae foo", "ja foo", "jbe foo",
  "jl foo", "jle foo", "call foo", "call %rax", "jmp %rax",
  "jmp 8(%rax)", "call (%rsp)", "ret", "nop", "nop 5", ".align 16", ".align 16, 0x90",
  "movq f@GOTPCREL(%rip), %rax",
  "callq *f@GOTPCREL(%rip)", "jmpq *f@GOTPCREL(%rip)",
  "callq *%rax", "jmpq *%r11", "call *8(%rsp)", "jmp *(%rax)",
  "a:\nb: ret\n\nc:",
  -- AVX
  "movups %xmm0, %xmm1", "vmovups (%rsp), %ymm2", "vmovups %zmm31, 64(%rsp)",
  "movaps %xmm3, %xmm4", "vmovaps %ymm0, %ymm1",
  "vmovdqa %ymm3, %ymm4", "vmovdqu (%rsp), %zmm6",
  "addps (%rax), %xmm5", "subps %xmm6, %xmm7", "vzeroupper",
  "movdqu (%rsp), %xmm0", "movdqa %xmm1, 16(%rsp)", "paddd (%rax), %xmm2", "pshufb %xmm3, %xmm4",
  "pshufd $0x1b, %xmm5, %xmm6", "palignr $8, (%rsp), %xmm7", "pblendw $0xf0, %xmm8, %xmm9",
  "vmovdqu (%rsp), %xmm0", "vmovdqu %ymm1, 32(%rsp)", "vmovdqu %ymm2, %ymm3",
  "vmovd %eax, %xmm4", "vmovd 4(%rsp), %xmm5", "vmovd %xmm6, %r9d", "vmovd %xmm7, (%rsp)",
  "vmovq %rax, %xmm8", "vmovq 8(%rsp), %xmm9", "vmovq %xmm10, %rbx", "vmovq %xmm11, (%rsp)",
  "vmovq %xmm12, %xmm13", "vzeroupper",
  "sha256rnds2 %xmm0, %xmm2, %xmm1", "sha256rnds2 (%rax), %xmm3", "sha256rnds2 %xmm0, %xmm4", "sha256msg1 %xmm4, %xmm5",
  "sha256msg2 16(%rsp), %xmm6",
  "vmovdqu32 (%rsp), %zmm0", "vmovdqa32 %zmm1, 64(%rsp)", "vpaddd %zmm2, %zmm3, %zmm4",
  "vpaddd (%rax), %ymm5, %ymm6", "vprord $7, %zmm7, %zmm8", "vpsrld $3, %xmm9, %xmm10",
  "vpternlogd $0xca, %zmm11, %zmm12, %zmm13", "vpternlogd $0x96, 64(%rsp), %zmm14, %zmm31",
  "vpshufb %zmm0, %zmm1, %zmm2", "vpshufb (%rax), %ymm3, %ymm4", "vshufps $0x44, %zmm5, %zmm6, %zmm7",
  "vshufps $0xdd, 64(%rsp), %xmm8, %xmm9", "vpermi2q %zmm10, %zmm11, %zmm12", "vpermi2d (%rsp), %zmm13, %zmm24",
  "vinserti64x4 $1, %ymm14, %zmm15, %zmm16", "vinserti64x4 $0, 32(%rsp), %zmm17, %zmm18",
  "vpslld $3, %xmm1, %xmm2", "vpslld $10, (%rsp), %ymm3", "vpslld $31, %zmm4, %zmm5",
  "vmovdqa (%rsp), %xmm0", "vmovdqa %ymm1, 32(%rsp)", "vmovdqa %ymm2, %ymm3",
  "vpand %xmm0, %xmm1, %xmm2", "vpandn (%rax), %ymm3, %ymm4", "vpor %ymm5, %ymm6, %ymm7",
  "vpxor 32(%rsp), %xmm8, %xmm15",
  "vpunpckldq %xmm0, %xmm1, %xmm2", "vpunpckhdq (%rax), %ymm3, %ymm4", "vpunpcklqdq %zmm5, %zmm6, %zmm7",
  "vpunpckhqdq 64(%rsp), %zmm8, %zmm25", "vperm2i128 $0x20, %ymm9, %ymm10, %ymm11",
  "vperm2i128 $0x31, 32(%rsp), %ymm12, %ymm13",
  "vxorps %xmm0, %xmm0, %xmm0", "vxorps 32(%rsp), %ymm1, %ymm2", "vpaddq %xmm1, %xmm2, %xmm3",
  "vpaddq (%rax), %ymm4, %ymm5", "vpsllq $3, %xmm2, %xmm3", "vpsllq $63, %ymm2, %ymm3",
  "vpsrlq $1, (%rsp), %ymm4", "vpslldq $8, %xmm5, %xmm5", "vpslldq $4, %ymm6, %ymm7",
  "vpshufd $238, %ymm1, %ymm9", "vpshufd $0x4e, %xmm2, %xmm3", "vpblendw $170, %ymm3, %ymm1, %ymm1",
  "vpblendw $0x0f, (%rsp), %xmm4, %xmm5", "vpblendvb %ymm8, %ymm6, %ymm5, %ymm5",
  "vpblendvb %xmm1, (%rsp), %xmm2, %xmm3", "vpunpcklbw %ymm2, %ymm0, %ymm1",
  "vpunpckhbw %xmm2, %xmm0, %xmm0", "vpclmulqdq $0, %xmm5, %xmm2, %xmm6",
  "vpclmulqdq $17, %ymm5, %ymm2, %ymm6", "vpclmulqdq $0x10, (%rsp), %xmm1, %xmm2",
  "vgf2p8affineqb $0, %ymm0, %ymm12, %ymm0", "vgf2p8affineqb $0x63, (%rax), %xmm1, %xmm2",
  "vpbroadcastq %xmm1, %xmm1", "vpbroadcastq %xmm1, %ymm2", "vpbroadcastq 8(%rsp), %ymm3",
  "vpbroadcastd (%rax), %ymm1", "vpbroadcastw (%rax), %ymm8", "vpbroadcastb %xmm0, %xmm1",
  "vbroadcastsd (%r13,%r15), %ymm0", "vbroadcasti128 (%rax), %ymm9", "vbroadcastf128 (%rax,%rcx), %ymm0",
  "vpmovsxbd (%rax), %ymm6", "vpmovsxbq 4(%rsp), %ymm0", "vpmovzxbq (%rax), %ymm1", "vpmovzxbd %xmm2, %ymm3",
  "vextracti128 $1, %ymm2, %xmm1", "vextracti128 $0, %ymm3, 16(%rsp)", "vinserti128 $1, %xmm0, %ymm1, %ymm0",
  "vinserti128 $0, (%rsp), %ymm2, %ymm3", "vpermq $80, %ymm0, %ymm2", "vpermd (%r10), %ymm11, %ymm0",
  "vpextrq $1, %xmm1, %r11", "vpextrq $0, %xmm2, 8(%rsp)", "vptest %ymm0, %ymm0", "vptest (%rax), %xmm1",
  "vpunpcklwd (%rax), %ymm4, %ymm4", "vpunpckhwd %ymm2, %ymm0, %ymm0",
  "vinsertf128 $1, %xmm0, %ymm1, %ymm0", "vinsertf128 $0, (%rsp), %ymm2, %ymm3", "vmovlhps %xmm1, %xmm2, %xmm3",
  "vmovlhps %xmm15, %xmm0, %xmm8", "vmovsd (%rax), %xmm0", "vmovsd -8(%rsp,%rcx,8), %xmm12",
  -- data words: a label, a difference of labels, a literal
  ".short sym", "a:\nb:\n  .short b - a", ".short 7",
  ".long sym", "a:\nb:\n  .long b-a", ".long -1",
  ".quad sym", "a:\nb:\n  .quad b-a", ".quad 0xFFFFFFFFFFFFFFFF", ".quad sym+8",
  "movq $b-a, %rax",
  -- a jump table: clang -O2 output for a three-case switch
  jumpTable
]

/-- info: [] -/
#guard_msgs in
#eval corpus.filterM (fun s => (!·) <$> roundtrips s)

-- Data words keep their symbolic value.
run_meta do
  let p ← Meta.parse ".LJT:\n  .long .Lcase0 - .LJT\n  .quad 5"
  assert! p == [.label ".LJT", .word 4 (.sub (.label ".Lcase0") (.label ".LJT")),
      .word 8 (.int64 5)]


-- The jump-table entries are label differences, kept symbolic, so a jump table round-trips
-- without fixing the layout.
run_meta do
  let p ← Meta.parse jumpTable
  let table := p.drop (p.length - 3)
  assert! table == [0, 1, 2].map (fun k => .word 4 (.sub (.label s!".Lcase{k}") (.label ".LJTI0_0"))) &&
    (table.map (Directive.fakeSize 0 ·)).sum == 12

-- Data words print with the directive of their size.
#guard toATT [.word 1 (.label "a"), .word 2 (.label "a"), .word 4 (.int64 3),
    .word 8 (.sub (.label "b") (.label "a"))] == ".byte a\n.short a\n.long 3\n.quad b-a"

run_meta do
  assert! ← ["cmove %ax, %bx", "cmovzl %eax, %ebx", "cmovnew %ax, %bx", "cmovnel %eax, %ebx", "cmovneq %rax, %rbx"].allM roundtrips

-- Forms that do not exist are rejected.
run_meta do
  for s in ["vperm2i128 $0x20, %xmm9, %xmm10, %xmm11", "vperm2i128 $0x20, %zmm9, %zmm10, %zmm11",
      "vpermq $0, %xmm0, %xmm1", "vpermd %xmm0, %xmm1, %xmm2", "vptest %zmm0, %zmm1",
      "vpblendvb %zmm0, %zmm1, %zmm2, %zmm3", "vpblendw $1, %zmm0, %zmm1, %zmm2", "vbroadcastsd (%rax), %xmm0",
      "vbroadcasti128 %xmm0, %ymm1", "vbroadcasti128 (%rax), %xmm1", "lock cmpxchgl %ecx, %ebx",
      "andn %ax, %bx, %cx", "blsr %ax, %bx", "bzhi %ax, %cx, %ax", "shlx %ax, %bx, %cx", "tzcnt %al, %bl",
      "movbe %al, (%rax)", "vmovdqu64 (%rax), %zmm0", "vinsertf128 $1, %xmm0, %xmm1, %xmm2",
      "vinsertf128 $1, %ymm0, %ymm1, %ymm2", "vmovlhps (%rax), %xmm1, %xmm2", "vmovlhps %ymm0, %ymm1, %ymm2",
      "vmovlhps %xmm0, %xmm1", "vmovsd %xmm0, %xmm1", "vmovsd %xmm0, %xmm1, %xmm2", "vmovsd %xmm0, (%rax)",
      "vmovsd (%rax), %ymm0", "vmovsd (%rax), (%rbx)"] do
    assert! ← (try discard <| Meta.parse s; pure false catch _ => pure true)

-- Printed form is canonical AT&T.
run_meta do
  let p ← Meta.parse "movq %rax, -16(%rbp,%rcx,8)\nfoo: imul $3, 8(%eax), %ebx\njne foo\nnop"
  assert! toATT p == "movq %rax, -16(%rbp,%rcx,8)\nfoo:\nimull $3, 8(%eax), %ebx\njne foo\nnop"

run_meta do
  let p ← Meta.parse "movq f@GOTPCREL(%rip), %rax\ncallq *f@GOTPCREL(%rip)\njmpq *%r11"
  assert! toATT p == "movq f@GOTPCREL(%rip), %rax\ncall *f@GOTPCREL(%rip)\njmp *%r11"
  assert! p == (⸨prog|
    movq f@GOTPCREL(%rip), %rax
    callq *f@GOTPCREL(%rip)
    jmpq *%r11
  ⸩ : Program)

#guard (⸨mem| f@GOTPCREL(%rip) ⸩ : AddrExpr).toStr == "[rip+f@GOTPCREL]"
#guard (RelRegOrMem.mem ⸨mem| f@GOTPCREL(%rip) ⸩).toStr ==
  "QWORD PTR [rip+f@GOTPCREL]"
#guard (RelRegOrMem.reg ⸨reg| %r11 ⸩).toStr == "r11"

#guard
  let a := AddrExpr.mk (some .rip) (some ⟨.rcx, .W64⟩)
    (.sub (.gotSlot "f") .after_current_instruction)
  ATT.addr .W64 a == "slot(f)(%rip,%rcx,8)" && a.toStr == "[rip+rcx*8+slot(f)]"

#guard Kraken.X64.ATT.const (.gotSlot "f") == "slot(f)"
#guard (ConstExpr.gotSlot "f").toStr == "slot(f)"
#guard Kraken.X64.ATT.operand .W64 (.imm (.gotSlot "f") : Operand .W64) == "$slot(f)"
#guard (Operand.imm (.gotSlot "f") : Operand .W64).toStr == "OFFSET slot(f)"
#guard Kraken.X64.ATT.addr .W64
  { base := some (.reg .rax), idx := none, disp := .gotSlot "f" } == "slot(f)(%rax)"
#guard (AddrExpr.mk (some (.reg .rax)) none (.gotSlot "f")).toStr == "[rax+slot(f)]"
#guard Kraken.X64.ATT.addr .W64
  { base := some .rip, idx := none, disp := .gotSlot "f" } == "slot(f)(%rip)"
#guard (AddrExpr.mk (some .rip) none (.gotSlot "f")).toStr == "[rip+slot(f)]"

-- Every program in the hardware test corpus round-trips.
run_meta do
  for f in ← System.FilePath.readDir "Kraken/X64/Test/asm" do
    if f.path.extension == some "S" then
      unless ← roundtrips (stripDirectives (← IO.FS.readFile f.path)) do
        throwError s!"{f.path} does not round-trip"

run_meta do
  let p ← Meta.parse "btq %rcx, %rax\nbtsl $31, %eax\nbtw $sym, %ax"
  assert! toATT p == "bt %rcx, %rax\nbts $31, %eax\nbt $sym, %ax"

#guard (Operation.bt (.low .rax .W64) (.reg (.low .rcx .W64))).toStr ==
  "bt rax, rcx"
#guard (Operation.bts (.low .rax .W32) (.imm (.int64 31))).toStr ==
  "bts eax, 31"
#guard (Operation.bt (.low .rax .W16) (.imm (.label "sym"))).toStr ==
  "bt ax, OFFSET sym"
#guard (Operation.bts (.low .r15 .W64) (.imm (.int64 255))).toStr ==
  "bts r15, 255"

#guard stripDirectives ".text\n.L0:\tretq\n\t.ascii \"a:b\"\n\t.file \"path:source\"\n\t.size f, 8 # note:\n" ==
  ".L0:\tretq\n"
