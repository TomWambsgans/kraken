module

import Kraken.Attribute
public import Kraken.Layout
public import Lean.ToExpr
meta import Lean.Elab.Deriving.ToExpr

@[expose] public section

inductive Width | W8 | W16 | W32 | W64 deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

instance : ToString Width where
  toString | .W8 => "w8" | .W16 => "w16" | .W32 => "w32" | .W64 => "w64"

namespace Width
@[kstep, simp, reducible] def bits : Width → Nat | W8 => 8 | W16 => 16 | W32 => 32 | W64 => 64
@[kstep, simp, reducible] def bytes : Width → Nat | W8 => 1 | W16 => 2 | W32 => 4 | W64 => 8
@[kstep] abbrev bytesv (w : Width) {n} : BitVec n := BitVec.ofNat n w.bytes
@[kstep] abbrev type (w : Width) : Type := BitVec w.bits
instance {w : Width} : Coe Bool w.type where coe := fun b : Bool => BitVec.ofNat _ b.toNat
end Width

unif_hint (w : Width) where
  w =?= Width.W8 |- Width.type w =?= BitVec 8

unif_hint (w : Width) where
  w =?= Width.W16 |- Width.type w =?= BitVec 16

unif_hint (w : Width) where
  w =?= Width.W32 |- Width.type w =?= BitVec 32

unif_hint (w : Width) where
  w =?= Width.W64 |- Width.type w =?= BitVec 64

inductive AvxWidth | W128 | W256 | W512 deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

instance : ToString AvxWidth where
  toString |.W128 => "w128" | .W256 => "w256" | .W512 => "w512"

namespace AvxWidth
@[simp, reducible] def bits : AvxWidth → Nat | W128 => 128 | W256 => 256 | W512 => 512
@[simp, reducible] def bytes : AvxWidth → Nat | W128 => 16 | W256 => 32 | W512 => 64
abbrev bytesv (w : AvxWidth) {n} : BitVec n := BitVec.ofNat n w.bytes
abbrev type (w : AvxWidth) : Type := BitVec w.bits
instance {w : AvxWidth} : Coe Bool w.type where coe := fun b : Bool => BitVec.ofNat _ b.toNat
end AvxWidth

unif_hint (w : AvxWidth) where
  w =?= AvxWidth.W128 |- AvxWidth.type w =?= BitVec 128

unif_hint (w : AvxWidth) where
  w =?= AvxWidth.W256 |- AvxWidth.type w =?= BitVec 256

unif_hint (w : AvxWidth) where
  w =?= AvxWidth.W512 |- AvxWidth.type w =?= BitVec 512

inductive RegMm
  | mm0  | mm1  | mm2  | mm3
  | mm4  | mm5  | mm6  | mm7
  | mm8  | mm9  | mm10 | mm11
  | mm12 | mm13 | mm14 | mm15
  | mm16 | mm17 | mm18 | mm19
  | mm20 | mm21 | mm22 | mm23
  | mm24 | mm25 | mm26 | mm27
  | mm28 | mm29 | mm30 | mm31
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

inductive Reg64
  | rax | rbx | rcx | rdx
  | rsi | rdi | rsp | rbp
  | r8  | r9  | r10 | r11
  | r12 | r13 | r14 | r15
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

inductive Reg : Width → Type
  | low (_ : Reg64) (w : Width) : Reg w
  | ah : Reg .W8 | bh : Reg .W8 | ch : Reg .W8| dh : Reg .W8
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

inductive AvxReg : AvxWidth → Type
  | xmm (_ : RegMm) : AvxReg AvxWidth.W128
  | ymm (_ : RegMm) : AvxReg AvxWidth.W256
  | zmm (_ : RegMm) : AvxReg AvxWidth.W512
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

abbrev Label := String

inductive ConstExpr
  | label (_ : Label)
  | gotSlot (_ : Label)
  -- A thread-local symbol's offset from the thread pointer (`sym@TPOFF`), as the linker assigns it
  | tpoff (_ : Label)
  | int64 (_ : Int64)
  | before_current_instruction | after_current_instruction
  | add (_ _ : ConstExpr) | sub (_ _ : ConstExpr)
  -- Careful adding operations here! Need to match overflow behavior of all
  -- assemblers we want compatibility with. We assume oversized literals error;
  -- clang and gcc seem to always use 64-bit arithmetic (MCValue has an int64).
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr
instance : Coe Label ConstExpr where coe := .label
instance : Coe Int64 ConstExpr where coe := .int64
attribute [coe] ConstExpr.label
attribute [coe] ConstExpr.int64

structure RegW where (w : Width) (reg : Reg w)
  deriving Repr, DecidableEq, Hashable, Lean.ToExpr, Hashable, Lean.ToExpr

structure AvxRegW where (w : AvxWidth) (reg : AvxReg w)
  deriving Repr, DecidableEq, Hashable, Lean.ToExpr, Hashable, Lean.ToExpr

-- For address expressions, the width of the register is determined only by the
-- instruction-wide address prefix. Concretely:
-- * movb $2 (%eax) denotes moving a single byte (operand width) into the memory
--   location at the 32-bit address stored in %eax (address width) -- note that
--   there is inference here!
-- * addr32 movb $2 (%rax) means the exact same thing, so the `addr32` prefix
--   acts as an instruction-wide override (at least for Clang; GCC rejects this)
--
-- Note that by doing so, we faithfully model two key things
-- * high byte registers cannot appear within memory operands:
--   test.S:1:11: error: invalid base+index expression
--   movb $2, (%ah)
-- * the operand encoding in the instruction encoding does not actually contain
--   a width -- it's all in the instruction-wide address size, modeled via the
--   `AddressSize` type class, below.
--
-- Implementation-wise, this means that our parser *will* have to do some amount
-- of type inference.
-- `fs` is the FS segment's base (`%fs:disp`, thread-local storage), with no base register.
inductive RegOrRip where | reg (_ : Reg64) | rip : RegOrRip | fs : RegOrRip
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

structure AddrIndex where
  reg : Reg64
  scale: Width
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

structure AddrExpr where
  base : Option RegOrRip
  idx : Option AddrIndex
  disp : ConstExpr := .int64 0
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

class AddressSize where address_size : Width
export AddressSize (address_size)

inductive RegOrMem w | reg (r : Reg w) | mem (_ : AddrExpr)
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr
instance {w} : Coe AddrExpr (RegOrMem w) where coe := RegOrMem.mem
attribute [coe] RegOrMem.mem
instance {w} : Coe (Reg w) (RegOrMem w) where coe := .reg
attribute [coe] RegOrMem.reg
abbrev Dst := RegOrMem

inductive AvxRegOrMem (w : AvxWidth) | avx (r : AvxReg w) | mem (_ : AddrExpr)
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr
instance {w} : Coe AddrExpr (AvxRegOrMem w) where coe := AvxRegOrMem.mem
attribute [coe] AvxRegOrMem.mem
instance {w} : Coe (AvxReg w) (AvxRegOrMem w) where coe := .avx
attribute [coe] AvxRegOrMem.avx
abbrev AvxDst := AvxRegOrMem

inductive Operand w | regOrMem (_ : RegOrMem w) | imm (v : ConstExpr)
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr
instance {w} : Coe (RegOrMem w) (Operand w) where coe := .regOrMem
attribute [coe] Operand.regOrMem
instance {w} : Coe ConstExpr (Operand w) where coe := Operand.imm
attribute [coe] Operand.imm
abbrev Operand.reg {w} (r : Reg w) : Operand w := regOrMem (.reg r)
abbrev Operand.mem {w} (m : AddrExpr) : Operand w := regOrMem (.mem m)

-- TODO: We could remove this and use AvxRegOrMem directly.
inductive AvxOperand (w : AvxWidth) | regOrMem (_ : AvxRegOrMem w)
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr
instance {w} : Coe (AvxRegOrMem w) (AvxOperand w) where coe := .regOrMem
attribute [coe] AvxOperand.regOrMem
abbrev AvxOperand.avx {w} (r : AvxReg w) : AvxOperand w := regOrMem (.avx r)
abbrev AvxOperand.mem {w} (m : AddrExpr) : AvxOperand w := regOrMem (.mem m)

inductive CondCode | o | no | c | nc | z | nz | be | a | s | ns | p | np | l | ge | le | g
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr
abbrev CondCode.e := CondCode.z
abbrev CondCode.ne := CondCode.nz
abbrev CondCode.b := CondCode.c
abbrev CondCode.ae := CondCode.nc

inductive ShiftCountExpr | cl | imm8 (v : ConstExpr)
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

inductive BitOffset (w : Width) | reg (r : Reg w) | imm (v : ConstExpr)
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

inductive RelRegOrMem | rel (_ : ConstExpr) | reg (r : Reg .W64) | mem (_ : AddrExpr)
  deriving Repr, BEq, DecidableEq, Hashable, Lean.ToExpr

inductive Operation (w : Width)
  -- Data movement
  | mov (_ : Dst w) (src : Operand w)
  | movsx {w'} (_ : Dst w) (src : RegOrMem w') -- {_ : w'.bits < w.bits ∧ w'.bits < 32}
  | movzx {w'} (_ : Dst w) (src : RegOrMem w') -- {_ : w'.bits < w.bits ∧ w'.bits < 32}
  | push (src : Operand w)
  | pop  (_ : Dst w)
  | setcc (_ : CondCode) (_ : Dst w) -- {_ : w = .W8}
  | cmovcc (_ : CondCode) (_ : Reg w) (src : RegOrMem w)
  -- String moves and stores, once or with a `rep` prefix
  | movs (rep : Bool)
  | stos (rep : Bool)
  -- Arithmetic
  | lea (_ : Reg w) (src : AddrExpr) -- {_ : 16 <= w.bits}
  | add  (_ : Dst w) (src : Operand w)
  | adc  (_ : Dst w) (src : Operand w)
  | adcx (_ : Reg w) (src : RegOrMem w) -- {_ : 32 <= w.bits}
  | adox (dst : Reg w) (src : RegOrMem w) -- {_ : 32 <= w.bits}
  | inc  (_ : RegOrMem w)
  | dec  (_ : RegOrMem w)
  -- `lock inc` and `lock dec`: for one thread, `inc` and `dec`
  | lockInc (_ : RegOrMem w)
  | lockDec (_ : RegOrMem w)
  | neg  (_ : RegOrMem w)
  | sub  (_ : Dst w) (src : Operand w)
  | sbb  (_ : Dst w) (src : Operand w)
  | cmp  (a : RegOrMem w) (b : Operand w)
  | mul  (src : RegOrMem w)
  | mulx (hi lo : Reg w) (src : RegOrMem w) -- {_ : 32 <= w.bits}
  -- imul1 and imul collectively describe variants of the same
  -- syntax level `imul` instruction, where imul1 is the 1-operand case
  | imul1 (src : RegOrMem w)
  | imul (_ : Option (Dst w)) (src1 : RegOrMem w) (src2 : Operand w)
  | div  (src : RegOrMem w)
  -- Bitwise
  | test (a : RegOrMem w) (b : Operand w)
  | and  (_ : Dst w) (src : Operand w)
  | not  (_ : Dst w)
  | or   (_ : Dst w) (src : Operand w)
  | xor  (_ : Dst w) (src : Operand w)
  | shl  (_ : Dst w) (_ : ShiftCountExpr)
  | shr  (_ : Dst w) (_ : ShiftCountExpr)
  | sar  (_ : Dst w) (_ : ShiftCountExpr)
  | shld (_ : Dst w) (src : Reg w) (_ : ShiftCountExpr) -- {_ : 16 <= w.bits}
  | shrd (_ : Dst w) (src : Reg w) (_ : ShiftCountExpr) -- {_ : 16 <= w.bits}
  | rol  (_ : Dst w) (_ : ShiftCountExpr)
  | ror  (_ : Dst w) (_ : ShiftCountExpr)
  | rcl  (_ : Dst w) (_ : ShiftCountExpr)
  | rcr  (_ : Dst w) (_ : ShiftCountExpr)
  | bswap  (dst : Reg w) -- (_ : w = .W32 ∨ w = .W64)
  | bt (base : Reg w) (offset : BitOffset w)
  | bts (base : Reg w) (offset : BitOffset w)
  -- Flag control
  | cld
  | std
  | tzcnt (_ : Reg w) (src : RegOrMem w)
  | lzcnt (_ : Reg w) (src : RegOrMem w)
  | bsr (_ : Reg w) (src : RegOrMem w)
  | popcnt (_ : Reg w) (src : RegOrMem w)
  | btc (_ : Dst w) (src : Operand w)
  | xchg (_ : Dst w) (src : Reg w)
  | rorx (_ : Reg w) (src : RegOrMem w) (imm : ConstExpr)
  | shlx (_ : Reg w) (src : RegOrMem w) (cnt : Reg w)
  | shrx (_ : Reg w) (src : RegOrMem w) (cnt : Reg w)
  | sarx (_ : Reg w) (src : RegOrMem w) (cnt : Reg w)
  -- BMI1 and BMI2
  | andn (_ : Reg w) (src1 : Reg w) (src2 : RegOrMem w)
  | blsr (_ : Reg w) (src : RegOrMem w)
  | bzhi (_ : Reg w) (src : RegOrMem w) (index : Reg w)
  -- Move with the bytes reversed; one operand is in memory
  | movbe (_ : RegOrMem w) (src : RegOrMem w)
  -- Compare and exchange; `lock` changes nothing for one thread
  | cmpxchg (lock : Bool) (_ : Dst w) (src : Reg w)
  -- Exchange and add; `lock` changes nothing for one thread
  | xadd (lock : Bool) (_ : Dst w) (src : Reg w)
  -- Spin-wait hint: nothing for one thread
  | pause
  | ud2
  -- Control flow
  | jcc (cc : CondCode) (target : Label)
  | jmp (target : RelRegOrMem)
  | call (target : RelRegOrMem)
  | ret
  | nop (length : Nat)
  -- TODO: optiona third argument, with the caveat that `.align 16,,0` is valid
  -- syntax
  | nopalign (alignment : Nat) (pad : Option Nat)
  deriving Repr, DecidableEq, Hashable, Lean.ToExpr

-- The non-v* variants take SSE registers only.
-- TODO: AVX512 extensions (write-masking, ...)
inductive AvxOperation (w : AvxWidth)
  | movups (_ : AvxDst w) (src : AvxRegOrMem w)
  | vmovups (_ : AvxDst w) (src : AvxRegOrMem w)
  | movaps (_ : AvxDst w) (src : AvxRegOrMem w)
  | vmovaps (_ : AvxDst w) (src : AvxRegOrMem w)
  | subps (_ : AvxDst w) (src : AvxRegOrMem w)
  | addps (_ : AvxDst w) (src : AvxRegOrMem w)
  -- SSE2, SSSE3, and SSE4.1 integer operations
  | movdqu (_ : AvxDst w) (src : AvxRegOrMem w)
  | movdqa (_ : AvxDst w) (src : AvxRegOrMem w)
  | paddd (_ : AvxDst w) (src : AvxRegOrMem w)
  | pshufb (_ : AvxDst w) (src : AvxRegOrMem w)
  | pshufd (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | palignr (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | pblendw (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  -- VEX moves, which clear every bit above what they write
  | vmovdqu (_ : AvxDst w) (src : AvxRegOrMem w)
  -- `vmovd` when `n` is 32 bits, `vmovq` when it is 64
  | vmovIn (n : Width) (_ : AvxReg w) (src : RegOrMem n)
  | vmovOut (n : Width) (_ : Dst n) (src : AvxReg w)
  -- `vmovsd` from memory, which is `vmovIn .W64` from memory
  | vmovsd (_ : AvxReg w) (src : RegOrMem .W64)
  | vmovq (_ : AvxReg w) (src : AvxReg w)
  | vzeroupper
  -- SHA extensions
  | sha256rnds2 (_ : AvxDst w) (src : AvxRegOrMem w)  -- reads xmm0 implicitly
  | sha256msg1 (_ : AvxDst w) (src : AvxRegOrMem w)
  | sha256msg2 (_ : AvxDst w) (src : AvxRegOrMem w)
  -- AVX-512 integer operations, without write-masking
  | vmovdqu32 (_ : AvxDst w) (src : AvxRegOrMem w)
  | vmovdqa32 (_ : AvxDst w) (src : AvxRegOrMem w)
  | vpaddd (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vprord (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | vpsrld (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | vpternlogd (_ : AvxDst w) (src2 src3 : AvxRegOrMem w) (imm : ConstExpr)
  | vpshufb (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vshufps (_ : AvxDst w) (src1 src2 : AvxRegOrMem w) (imm : ConstExpr)
  | vpermi2q (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpermi2d (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vinserti64x4 (_ : AvxDst w) (src1 : AvxRegOrMem w) (src2 : AvxRegOrMem .W256) (imm : ConstExpr)
  | vpslld (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  -- AVX2 operations, at 128 and 256 bits only
  | vmovdqa (_ : AvxDst w) (src : AvxRegOrMem w)
  | vpand (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpandn (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpor (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpxor (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  -- AVX2 and AVX-512 interleaves, within each 128-bit block
  | vpunpckldq (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpunpckhdq (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpunpcklqdq (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpunpckhqdq (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpunpcklbw (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpunpckhbw (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpunpcklwd (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpunpckhwd (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  -- `vpunpcklqdq` at 128 bits, from registers only
  | vmovlhps (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  -- AVX2, 256 bits only
  | vperm2i128 (_ : AvxDst w) (src1 src2 : AvxRegOrMem w) (imm : ConstExpr)
  -- VEX integer and bitwise operations
  | vxorps (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpaddq (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)
  | vpsllq (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | vpsrlq (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | vpslldq (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | vpshufd (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | vpblendw (_ : AvxDst w) (src1 src2 : AvxRegOrMem w) (imm : ConstExpr)
  | vpblendvb (_ : AvxDst w) (src1 src2 : AvxRegOrMem w) (mask : AvxReg w)
  -- Carry-less multiplication (VPCLMULQDQ) and the GF(2) affine map of each byte (GFNI)
  | vpclmulqdq (_ : AvxDst w) (src1 src2 : AvxRegOrMem w) (imm : ConstExpr)
  | vgf2p8affineqb (_ : AvxDst w) (src1 src2 : AvxRegOrMem w) (imm : ConstExpr)
  -- Broadcasts and widening moves: the source is an XMM register or a memory operand of the bits read
  | vpbroadcast (n : Width) (_ : AvxDst w) (src : AvxRegOrMem .W128)
  | vbroadcastsd (_ : AvxDst w) (src : AvxRegOrMem .W128)
  | vbroadcasti128 (_ : AvxDst w) (src : AvxRegOrMem .W128)
  | vbroadcastf128 (_ : AvxDst w) (src : AvxRegOrMem .W128)
  -- Each byte sign- or zero-extended to `n` bits (`vpmovsxb*`, `vpmovzxb*`)
  | vpmovx (signed : Bool) (n : Width) (_ : AvxDst w) (src : AvxRegOrMem .W128)
  -- AVX2 lane moves and permutes, at 256 bits
  | vextracti128 (_ : AvxDst .W128) (src : AvxRegOrMem w) (imm : ConstExpr)
  | vinserti128 (_ : AvxDst w) (src1 : AvxRegOrMem w) (src2 : AvxRegOrMem .W128) (imm : ConstExpr)
  | vinsertf128 (_ : AvxDst w) (src1 : AvxRegOrMem w) (src2 : AvxRegOrMem .W128) (imm : ConstExpr)
  | vpermq (_ : AvxDst w) (src : AvxRegOrMem w) (imm : ConstExpr)
  | vpermd (_ : AvxDst w) (src1 src2 : AvxRegOrMem w)  -- `src1` the indices, `src2` the table
  -- A quadword of an XMM register to a general-purpose register or memory
  | vpextrq (_ : Dst .W64) (src : AvxReg w) (imm : ConstExpr)
  -- The flags of `src1 & src2` and `~src1 & src2` being zero
  | vptest (src1 : AvxReg w) (src2 : AvxRegOrMem w)
  deriving Repr, DecidableEq, Hashable, Lean.ToExpr

inductive Instr
  | regular (address_size : Width) (operation_size : Width) (operation : Operation operation_size)
  | avx (address_size : Width) (operation_size : AvxWidth) (operation : AvxOperation operation_size)
  deriving Repr, DecidableEq, Hashable, Lean.ToExpr

def ConstExpr.hasSlot : ConstExpr → Bool
  | .gotSlot _ => true
  | .add a b | .sub a b => a.hasSlot || b.hasSlot
  | .label _ | .tpoff _ | .int64 _ | .before_current_instruction | .after_current_instruction => false

def RegOrMem.hasSlot {w} : RegOrMem w → Bool
  | .reg _ => false
  | .mem a => a.disp.hasSlot

def Operand.hasSlot {w} : Operand w → Bool
  | .regOrMem rm => rm.hasSlot
  | .imm c => c.hasSlot

def ShiftCountExpr.hasSlot : ShiftCountExpr → Bool
  | .cl => false
  | .imm8 c => c.hasSlot

def BitOffset.hasSlot {w} : BitOffset w → Bool
  | .reg _ => false
  | .imm c => c.hasSlot

def RelRegOrMem.hasSlot : RelRegOrMem → Bool
  | .rel c => c.hasSlot
  | .reg _ => false
  | .mem a => a.disp.hasSlot

def Operation.hasSlot {w} : Operation w → Bool
  | .mov dst src | .add dst src | .adc dst src | .sub dst src | .sbb dst src
  | .cmp dst src | .test dst src | .and dst src | .or dst src | .xor dst src =>
    dst.hasSlot || src.hasSlot
  | .movsx dst src | .movzx dst src => dst.hasSlot || src.hasSlot
  | .push src => src.hasSlot
  | .pop dst | .inc dst | .dec dst | .lockInc dst | .lockDec dst | .neg dst | .not dst | .mul dst | .div dst
  | .imul1 dst =>
    dst.hasSlot
  | .setcc _ dst => dst.hasSlot
  | .tzcnt _ src | .lzcnt _ src | .bsr _ src | .popcnt _ src | .shlx _ src _ | .shrx _ src _
  | .sarx _ src _ => src.hasSlot
  | .rorx _ src imm => src.hasSlot || imm.hasSlot
  | .btc dst src => dst.hasSlot || src.hasSlot
  | .xchg dst _ | .cmpxchg _ dst _ | .xadd _ dst _ => dst.hasSlot
  | .andn _ _ src | .blsr _ src | .bzhi _ src _ => src.hasSlot
  | .movbe dst src => dst.hasSlot || src.hasSlot
  | .cmovcc _ _ src | .adcx _ src | .adox _ src | .mulx _ _ src => src.hasSlot
  | .lea _ src => src.disp.hasSlot
  | .imul dst src1 src2 => dst.any RegOrMem.hasSlot || src1.hasSlot || src2.hasSlot
  | .shl dst count | .shr dst count | .sar dst count | .rol dst count
  | .ror dst count | .rcl dst count | .rcr dst count
  | .shld dst _ count | .shrd dst _ count => dst.hasSlot || count.hasSlot
  | .bt _ offset | .bts _ offset => offset.hasSlot
  | .jmp target | .call target => target.hasSlot
  | .movs _ | .stos _ | .bswap _ | .cld | .std | .pause | .ud2 | .jcc _ _ | .ret | .nop _ | .nopalign _ _ =>
    false

def AvxRegOrMem.hasSlot {w} : AvxRegOrMem w → Bool
  | .avx _ => false
  | .mem a => a.disp.hasSlot

def AvxOperation.hasSlot {w} : AvxOperation w → Bool
  | .movups dst src | .vmovups dst src | .movaps dst src | .subps dst src | .addps dst src
  | .movdqu dst src | .movdqa dst src | .paddd dst src | .pshufb dst src | .vmovdqu dst src
  | .sha256rnds2 dst src | .sha256msg1 dst src | .sha256msg2 dst src
  | .vmovdqu32 dst src | .vmovdqa32 dst src | .vmovdqa dst src | .vmovaps dst src =>
    dst.hasSlot || src.hasSlot
  | .pshufd dst src imm | .palignr dst src imm | .pblendw dst src imm
  | .vprord dst src imm | .vpsrld dst src imm | .vpslld dst src imm =>
    dst.hasSlot || src.hasSlot || imm.hasSlot
  | .vmovIn _ _ src => src.hasSlot
  | .vmovsd _ src => src.hasSlot
  | .vmovOut _ dst _ => dst.hasSlot
  | .vpaddd dst src1 src2 | .vpshufb dst src1 src2 | .vpermi2q dst src1 src2
  | .vpermi2d dst src1 src2 | .vpand dst src1 src2 | .vpandn dst src1 src2 | .vpor dst src1 src2
  | .vpxor dst src1 src2 | .vpunpckldq dst src1 src2 | .vpunpckhdq dst src1 src2
  | .vpunpcklqdq dst src1 src2 | .vpunpckhqdq dst src1 src2 | .vxorps dst src1 src2
  | .vpaddq dst src1 src2 | .vpunpcklbw dst src1 src2 | .vpunpckhbw dst src1 src2
  | .vpunpcklwd dst src1 src2 | .vpunpckhwd dst src1 src2 | .vpblendvb dst src1 src2 _
  | .vpermd dst src1 src2 | .vmovlhps dst src1 src2 =>
    dst.hasSlot || src1.hasSlot || src2.hasSlot
  | .vpsllq dst src imm | .vpsrlq dst src imm | .vpslldq dst src imm | .vpshufd dst src imm
  | .vpermq dst src imm =>
    dst.hasSlot || src.hasSlot || imm.hasSlot
  | .vshufps dst src1 src2 imm | .vinserti64x4 dst src1 src2 imm | .vperm2i128 dst src1 src2 imm
  | .vpblendw dst src1 src2 imm | .vpclmulqdq dst src1 src2 imm | .vgf2p8affineqb dst src1 src2 imm =>
    dst.hasSlot || src1.hasSlot || src2.hasSlot || imm.hasSlot
  | .vpternlogd dst src2 src3 imm =>
    dst.hasSlot || src2.hasSlot || src3.hasSlot || imm.hasSlot
  | .vpbroadcast _ dst src | .vbroadcastsd dst src | .vbroadcasti128 dst src | .vbroadcastf128 dst src
  | .vpmovx _ _ dst src => dst.hasSlot || src.hasSlot
  | .vextracti128 dst src imm => dst.hasSlot || src.hasSlot || imm.hasSlot
  | .vinserti128 dst src1 src2 imm | .vinsertf128 dst src1 src2 imm =>
    dst.hasSlot || src1.hasSlot || src2.hasSlot || imm.hasSlot
  | .vpextrq dst _ imm => dst.hasSlot || imm.hasSlot
  | .vptest _ src => src.hasSlot
  | .vmovq _ _ | .vzeroupper => false

def Instr.hasSlot : Instr → Bool
  | .regular _ _ op => op.hasSlot
  | .avx _ _ op => op.hasSlot

instance [AddressSize] {w : Width} : CoeOut (Operation w) Instr where
  coe op := Instr.regular address_size w op

instance [AddressSize] {w : AvxWidth} : CoeOut (AvxOperation w) Instr where
  coe op := Instr.avx address_size w op

abbrev Directive := Kraken.Directive Instr ConstExpr

abbrev Program := List Directive

abbrev Executable := Kraken.Executable Instr ConstExpr

namespace Reg
@[match_pattern] abbrev rax := low .rax .W64
@[match_pattern] abbrev rbx := low .rbx .W64
@[match_pattern] abbrev rcx := low .rcx .W64
@[match_pattern] abbrev rdx := low .rdx .W64
@[match_pattern] abbrev rsi := low .rsi .W64
@[match_pattern] abbrev rdi := low .rdi .W64
@[match_pattern] abbrev rsp := low .rsp .W64
@[match_pattern] abbrev rbp := low .rbp .W64
@[match_pattern] abbrev r8  := low .r8  .W64
@[match_pattern] abbrev r9  := low .r9  .W64
@[match_pattern] abbrev r10 := low .r10 .W64
@[match_pattern] abbrev r11 := low .r11 .W64
@[match_pattern] abbrev r12 := low .r12 .W64
@[match_pattern] abbrev r13 := low .r13 .W64
@[match_pattern] abbrev r14 := low .r14 .W64
@[match_pattern] abbrev r15 := low .r15 .W64

@[match_pattern] abbrev eax  := low .rax .W32
@[match_pattern] abbrev ebx  := low .rbx .W32
@[match_pattern] abbrev ecx  := low .rcx .W32
@[match_pattern] abbrev edx  := low .rdx .W32
@[match_pattern] abbrev esi  := low .rsi .W32
@[match_pattern] abbrev edi  := low .rdi .W32
@[match_pattern] abbrev esp  := low .rsp .W32
@[match_pattern] abbrev ebp  := low .rbp .W32
@[match_pattern] abbrev r8d  := low .r8  .W32
@[match_pattern] abbrev r9d  := low .r9  .W32
@[match_pattern] abbrev r10d := low .r10 .W32
@[match_pattern] abbrev r11d := low .r11 .W32
@[match_pattern] abbrev r12d := low .r12 .W32
@[match_pattern] abbrev r13d := low .r13 .W32
@[match_pattern] abbrev r14d := low .r14 .W32
@[match_pattern] abbrev r15d := low .r15 .W32

@[match_pattern] abbrev ax   := low .rax .W16
@[match_pattern] abbrev bx   := low .rbx .W16
@[match_pattern] abbrev cx   := low .rcx .W16
@[match_pattern] abbrev dx   := low .rdx .W16
@[match_pattern] abbrev si   := low .rsi .W16
@[match_pattern] abbrev di   := low .rdi .W16
@[match_pattern] abbrev sp   := low .rsp .W16
@[match_pattern] abbrev bp   := low .rbp .W16
@[match_pattern] abbrev r8w  := low .r8  .W16
@[match_pattern] abbrev r9w  := low .r9  .W16
@[match_pattern] abbrev r10w := low .r10 .W16
@[match_pattern] abbrev r11w := low .r11 .W16
@[match_pattern] abbrev r12w := low .r12 .W16
@[match_pattern] abbrev r13w := low .r13 .W16
@[match_pattern] abbrev r14w := low .r14 .W16
@[match_pattern] abbrev r15w := low .r15 .W16

@[match_pattern] abbrev al   := low .rax .W8
@[match_pattern] abbrev bl   := low .rbx .W8
@[match_pattern] abbrev cl   := low .rcx .W8
@[match_pattern] abbrev dl   := low .rdx .W8
@[match_pattern] abbrev sil  := low .rsi .W8
@[match_pattern] abbrev dil  := low .rdi .W8
@[match_pattern] abbrev spl  := low .rsp .W8
@[match_pattern] abbrev bpl  := low .rbp .W8
@[match_pattern] abbrev r8b  := low .r8  .W8
@[match_pattern] abbrev r9b  := low .r9  .W8
@[match_pattern] abbrev r10b := low .r10 .W8
@[match_pattern] abbrev r11b := low .r11 .W8
@[match_pattern] abbrev r12b := low .r12 .W8
@[match_pattern] abbrev r13b := low .r13 .W8
@[match_pattern] abbrev r14b := low .r14 .W8
@[match_pattern] abbrev r15b := low .r15 .W8
end Reg
