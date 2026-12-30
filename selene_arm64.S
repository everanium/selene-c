/*
 * SELENE ARM64 (AArch64 ASIMD/NEON + Base A64) constant-time assembly kernels.
 * Stackless AAPCS64 ABI ($0 frame, never touches v8..v15, x18..x30, or sp),
 * zero DIV, zero FP, zero fmov GPR<->NEON ping-pong, zero secret-indexed lookups,
 * complete register & scratch zeroization before RET.
 */

#if !defined(SELENE_PUREC_ONLY) && !defined(SELENE_FORCE_PORTABLE) && \
    (defined(__aarch64__) || defined(__arm64__) || defined(_M_ARM64))
#include "asm_abi.h"

#if !defined(__APPLE__)
.arch armv8-a
#endif

#if defined(__ELF__)
.section .rodata,"a",%progbits
#elif defined(__APPLE__)
.const_data
#else
.section .rdata,"dr"
#endif
.p2align 6
SELENE_SYM(selene_arm64_consts):
.Lselene_arm64_consts:
    .quad 0x0000000000000001, 0x0000000000008082, 0x800000000000808a, 0x8000000080008000
    .quad 0x000000000000808b, 0x0000000080000001, 0x8000000080008081, 0x8000000000008009
    .quad 0x000000000000008a, 0x0000000000000088, 0x0000000080008009, 0x000000008000000a
    .quad 0x000000008000808b, 0x800000000000008b, 0x8000000000008089, 0x8000000000008003
    .quad 0x8000000000008002, 0x8000000000000080, 0x000000000000800a, 0x800000008000000a
    .quad 0x8000000080008081, 0x8000000000008080, 0x0000000080000001, 0x8000000080008008
    .quad 0x0d810d810d810d81, 0x0d810d810d810d81, 0x3281328132813281, 0x3281328132813281
    .quad 0x0001000100010001, 0x0001000100010001, 0x0363036303630363, 0x0363036303630363
    .quad 0x0376037603760376, 0x0376037603760376, 0x0409040904090409, 0x0409040904090409
    .quad 0x0d500d500d500d50, 0x0d500d500d500d50, 0x0681068106810681, 0x0681068106810681
    .quad 0x0791079107910791, 0x0791079107910791, 0x075e075e075e075e, 0x075e075e075e075e
    .quad 0x0270027002700270, 0x0270027002700270, 0x0000000004ad04ad, 0x000000000b820b82
    .quad 0x00000bab00000a09, 0x0000040f00000aa8, 0x0616083a0a610119, 0x017306f8084e0d41
    .quad 0x06b10a04033406d0, 0x00d80b260bfe0ca9, 0x04300b58068d0c34, 0x0b0d053f01740cce
    .quad 0x04a90b8404cf07e3, 0x0bd506c2079d03ff, 0x076402b0037309d9, 0x0afd08e80cd80acf
    .quad 0x0d1909e1038909bb, 0x07cd074806850c78, 0x028203ae035e0c63, 0x040b00c208d60b53
    .quad 0x09f803c603a00025, 0x06fc0109063907be, 0x02c002c002c002c0, 0x02c002c002c002c0
    .quad 0x000000000b2f0b2f, 0x0000000008cf08cf, 0x00000a7a000003c3, 0x0000096c00000d43
    .quad 0x0a3f0276024c02a3, 0x01b40cb403c103f7, 0x015c02f504510c25, 0x095f03a90d080422
    .quad 0x0d3f0d690d3a0395, 0x047c0416067604ce, 0x0d3e060b0a90029d, 0x0a480c5503490b04
    .quad 0x074e02a80c5c020a, 0x037b01440a7f0c69, 0x08b404f206d9092a, 0x09fe0b4107510a3b
    .quad 0x057c086d0d0b0a6e, 0x097909bc0d440739, 0x06a80457088f0194, 0x063003460240026b
    .quad 0x06ce06ce06ce06ce, 0x06ce06ce06ce06ce, 0x0000000009c409c4, 0x000000000d710d71
    .quad 0x0000073e0000097d, 0x00000981000003d2, 0x02950cd105a9050d, 0x09fc025e04e90665
    .quad 0x0b5b005f0bba0226, 0x027f04d907580b02, 0x05d50708074c016d, 0x0145042501920441
    .quad 0x062005e9048b0690, 0x0c2206de0a300b12, 0x05cf035704d1091e, 0x090b0d1c09860102
    .quad 0x036b0cd704ed0371, 0x02cc0a6a0862063e, 0x06b009d00d7b0606, 0x0ac80b060a0f07b1
    .quad 0x08940a1000aa04e3, 0x051f0743031702a4, 0x032d032d032d032d, 0x032d032d032d032d
    .quad 0x0000000000890089, 0x000000000cb90cb9, 0x0000007300000775, 0x00000c5e00000570
    .quad 0x0032078707ed033e, 0x0b4c0004065103e0, 0x0ac6028f0d5502bb, 0x00270b640b8b0d5a
    .quad 0x086f0ba90c8d0bee, 0x02ab08560a080d78, 0x03db065009ac0ae2, 0x042403f601970094
    .quad 0x0d1f073a09000d18, 0x00ee0b630cde00ff, 0x05340d3009420aef, 0x08a407810a820046
    .quad 0x011f08f707c600ce, 0x02c107f4085e0a42, 0x043f029200510d36, 0x02ff0d3b06000af3
    .quad 0x09d209d209d209d2, 0x09d209d209d209d2, 0x02f802f802f802f8, 0x02f802f802f802f8
    .quad 0x030304e80a990583, 0x0452052100670b3c, 0x0937087604310166, 0x0a81054104a1029a
    .quad 0x08790d2c031f0535, 0x014700230c380698, 0x065a0c960ab700da, 0x0a8408a101e90019
    .quad 0x0200019f05800115, 0x001b0bc50a6b08bc, 0x02ca0ca700eb0469, 0x0b980d6804e009dc
    .quad 0x0b6603b009bd053e, 0x01dc077108f006f2, 0x03d909b5000d09a8, 0x08f203a60c98048f
    .quad 0x00000ac900000752, 0x0000030600000687, 0x0000000000640064, 0x00000000067c067c
    .quad 0x052a052a052a052a, 0x052a052a052a052a, 0x00300084008e0847, 0x03e5009505550489
    .quad 0x05d4028605fd0657, 0x0be60c770711094e, 0x011b0d2b007504a2, 0x077d0a7706f60c64
    .quad 0x055409e90126039f, 0x013b06c600020be0, 0x0588081201b501f0, 0x04b907dd02dc0b7f
    .quad 0x0c5b09e2039806ec, 0x0d7f01a106bb07db, 0x0bde04ff0a2d0af7, 0x0b9e0d4d03a40c6a
    .quad 0x06f3076300d5068e, 0x086908e103c90518, 0x00000b9800000200, 0x00000202000009e2
    .quad 0x0000000000080008, 0x00000000089f089f, 0x0a1a0a1a0a1a0a1a, 0x0a1a0a1a0a1a0a1a
    .quad 0x0705092d05930bf4, 0x083b05c108080895, 0x058105020c5806f0, 0x04e206ad0211090f
    .quad 0x0368095e01130d15, 0x00fb0cd30917081e, 0x05c20158091503b2, 0x0ab20bad0928087a
    .quad 0x00c005ac02100218, 0x0bdb061a02380a07, 0x046c09cf0c290a18, 0x0459050701d40a73
    .quad 0x0340001203ef082b, 0x0cbd001d011601e8, 0x0458034807a00929, 0x0a71038400740310
    .quad 0x0000001f000008cb, 0x000004df00000844, 0x0000000002590259, 0x0000000001290129
    .quad 0x0c210c210c210c21, 0x0c210c210c210c21, 0x01620a8e00b70c18, 0x036705fb00800160
    .quad 0x093901bb05570b4f, 0x035a0277068a0b3b, 0x067700e6050f0a89, 0x02e601380773039b
    .quad 0x08c00c280a8f066c, 0x0c470cab03610474, 0x02130667025400ba, 0x0a3604a307d30960
    .quad 0x02f2071501590959, 0x0a20090d00d60142, 0x063c0aa7088501d7, 0x058b0a6902790537
    .quad 0x0d0000c900480081, 0x0a1205aa023b036f, 0x0000082d000004b9, 0x000001bc000000eb
    .quad 0x0000000007c007c0, 0x00000000046a046a, 0x0c490c490c490c49, 0x0c490c490c490c49
    .quad 0x5555555555555555, 0x5555555555555555, 0x0303030303030303, 0x0303030303030303
    .quad 0x0fff0fff0fff0fff, 0x0fff0fff0fff0fff, 0x000f000f000f000f, 0x000f000f000f000f
    .quad 0x0d800d800d800d80, 0x0d800d800d800d80, 0x00001b0200001b02, 0x00001b0200001b02
    .quad 0x0000360400003604, 0x0000360400003604, 0x00000d8100000d81, 0x00000d8100000d81
    .quad 0x000097a9000097a9, 0x000097a9000097a9, 0x00000dec00000dec, 0x00000dec00000dec
    .quad 0x0000000100000001, 0x0000000100000001, 0x5800000058000000, 0x5800000058000000
    .quad 0x000003e7000003e7, 0x000003e7000003e7, 0xff000000ff000000, 0xff000000ff000000
    .quad 0x1fffffff1fffffff, 0x1fffffff1fffffff, 0x00ffffff00ffffff, 0x00ffffff00ffffff
    .quad 0x0000000000000000, 0x0000000000000000, 0x0000000200000002, 0x0000000200000002
    .quad 0x0000000300000003, 0x0000000300000003, 0x0000000c00000000, 0x000000060000000a
    .quad 0x000000030000000f, 0x0000000900000005, 0x0000000000000000, 0x0000000000000000
    .quad 0x0000000000000000, 0xffffffffffffffff, 0xffffffff00000000, 0xffffffff00000000
    .quad 0xffffffff00000000, 0x00000000ffffffff, 0xffffffffffffffff, 0xffffffffffffffff
    .quad 0xffffffffffffffff, 0x0000000000000000, 0x00000000ffffffff, 0x00000000ffffffff
    .quad 0x00000000ffffffff, 0xffffffff00000000, 0x000000020000000e, 0x0000000800000004
    .quad 0x0000000d00000001, 0x000000070000000b, 0x0000000000000000, 0x0000000000000000
    .quad 0xffffffffffffffff, 0x0000000000000000, 0x00000000ffffffff, 0x00000000ffffffff
    .quad 0x00000000ffffffff, 0xffffffff00000000, 0xffffffffffffffff, 0xffffffffffffffff
    .quad 0x0000000000000000, 0xffffffffffffffff, 0xffffffff00000000, 0xffffffff00000000
    .quad 0xffffffff00000000, 0x00000000ffffffff, 0x0302010003020100, 0x0302010003020100
    .quad 0x0302010003020100, 0x0302010003020100, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0302010003020100, 0x0302010003020100
    .quad 0x0706050407060504, 0x0706050407060504, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0b0a09080f0e0d0c, 0x0302010007060504
    .quad 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0302010003020100, 0x0302010003020100
    .quad 0x0b0a09080b0a0908, 0x0b0a09080b0a0908, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0302010007060504, 0x0b0a09080f0e0d0c
    .quad 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0302010003020100, 0x0302010003020100
    .quad 0x0f0e0d0c0f0e0d0c, 0x0f0e0d0c0f0e0d0c, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0f0e0d0c0b0a0908, 0x0706050403020100
    .quad 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0706050407060504, 0x0706050407060504
    .quad 0x0302010003020100, 0x0302010003020100, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0f0e0d0c0b0a0908, 0x0706050403020100
    .quad 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0706050407060504, 0x0706050407060504
    .quad 0x0706050407060504, 0x0706050407060504, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0302010007060504, 0x0b0a09080f0e0d0c
    .quad 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0706050407060504, 0x0706050407060504
    .quad 0x0b0a09080b0a0908, 0x0b0a09080b0a0908, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0302010007060504
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0706050407060504, 0x0706050407060504
    .quad 0x0f0e0d0c0f0e0d0c, 0x0f0e0d0c0f0e0d0c, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0b0a09080b0a0908, 0x0b0a09080b0a0908
    .quad 0x0302010003020100, 0x0302010003020100, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0b0a09080f0e0d0c, 0x0302010007060504
    .quad 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0b0a09080b0a0908, 0x0b0a09080b0a0908
    .quad 0x0706050407060504, 0x0706050407060504, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0b0a09080b0a0908, 0x0b0a09080b0a0908
    .quad 0x0b0a09080b0a0908, 0x0b0a09080b0a0908, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0f0e0d0c0b0a0908, 0x0706050403020100
    .quad 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0b0a09080b0a0908, 0x0b0a09080b0a0908
    .quad 0x0f0e0d0c0f0e0d0c, 0x0f0e0d0c0f0e0d0c, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0b0a09080f0e0d0c
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0f0e0d0c0f0e0d0c, 0x0f0e0d0c0f0e0d0c
    .quad 0x0302010003020100, 0x0302010003020100, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0302010007060504, 0x0b0a09080f0e0d0c
    .quad 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0f0e0d0c0f0e0d0c, 0x0f0e0d0c0f0e0d0c
    .quad 0x0706050407060504, 0x0706050407060504, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0f0e0d0c0b0a0908, 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0706050403020100
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0f0e0d0c0f0e0d0c, 0x0f0e0d0c0f0e0d0c
    .quad 0x0b0a09080b0a0908, 0x0b0a09080b0a0908, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0302010007060504, 0x0b0a09080f0e0d0c, 0x0f0e0d0c0f0e0d0c, 0x0f0e0d0c0f0e0d0c
    .quad 0x0f0e0d0c0f0e0d0c, 0x0f0e0d0c0f0e0d0c, 0x0706050403020100, 0x0f0e0d0c0b0a0908
    .quad 0x0706050403020100, 0x0f0e0d0c0b0a0908, 0x0b0a09080f0e0d0c, 0x0302010007060504
    .quad 0x0b0a09080f0e0d0c, 0x0302010007060504, 0x0000000200000000, 0x0000000600000004

.text

SELENE_FUNC_START(selene_keccak_f1600_arm64)
    SELENE_ARM64_ADR(x1, selene_arm64_consts)
    mov x2, #24
.Lselene_keccak_f1600_arm64_loop:
    ldr x3, [x0, #0]
    ldr x8, [x0, #40]
    eor x3, x3, x8
    ldr x8, [x0, #80]
    eor x3, x3, x8
    ldr x8, [x0, #120]
    eor x3, x3, x8
    ldr x8, [x0, #160]
    eor x3, x3, x8
    ldr x4, [x0, #8]
    ldr x8, [x0, #48]
    eor x4, x4, x8
    ldr x8, [x0, #88]
    eor x4, x4, x8
    ldr x8, [x0, #128]
    eor x4, x4, x8
    ldr x8, [x0, #168]
    eor x4, x4, x8
    ldr x5, [x0, #16]
    ldr x8, [x0, #56]
    eor x5, x5, x8
    ldr x8, [x0, #96]
    eor x5, x5, x8
    ldr x8, [x0, #136]
    eor x5, x5, x8
    ldr x8, [x0, #176]
    eor x5, x5, x8
    ldr x6, [x0, #24]
    ldr x8, [x0, #64]
    eor x6, x6, x8
    ldr x8, [x0, #104]
    eor x6, x6, x8
    ldr x8, [x0, #144]
    eor x6, x6, x8
    ldr x8, [x0, #184]
    eor x6, x6, x8
    ldr x7, [x0, #32]
    ldr x8, [x0, #72]
    eor x7, x7, x8
    ldr x8, [x0, #112]
    eor x7, x7, x8
    ldr x8, [x0, #152]
    eor x7, x7, x8
    ldr x8, [x0, #192]
    eor x7, x7, x8
    eor x8, x7, x4, ror #63
    ldr x13, [x0, #0]
    eor x13, x13, x8
    str x13, [x0, #0]
    ldr x13, [x0, #40]
    eor x13, x13, x8
    str x13, [x0, #40]
    ldr x13, [x0, #80]
    eor x13, x13, x8
    str x13, [x0, #80]
    ldr x13, [x0, #120]
    eor x13, x13, x8
    str x13, [x0, #120]
    ldr x13, [x0, #160]
    eor x13, x13, x8
    str x13, [x0, #160]
    eor x9, x3, x5, ror #63
    ldr x13, [x0, #8]
    eor x13, x13, x9
    str x13, [x0, #8]
    ldr x13, [x0, #48]
    eor x13, x13, x9
    str x13, [x0, #48]
    ldr x13, [x0, #88]
    eor x13, x13, x9
    str x13, [x0, #88]
    ldr x13, [x0, #128]
    eor x13, x13, x9
    str x13, [x0, #128]
    ldr x13, [x0, #168]
    eor x13, x13, x9
    str x13, [x0, #168]
    eor x10, x4, x6, ror #63
    ldr x13, [x0, #16]
    eor x13, x13, x10
    str x13, [x0, #16]
    ldr x13, [x0, #56]
    eor x13, x13, x10
    str x13, [x0, #56]
    ldr x13, [x0, #96]
    eor x13, x13, x10
    str x13, [x0, #96]
    ldr x13, [x0, #136]
    eor x13, x13, x10
    str x13, [x0, #136]
    ldr x13, [x0, #176]
    eor x13, x13, x10
    str x13, [x0, #176]
    eor x11, x5, x7, ror #63
    ldr x13, [x0, #24]
    eor x13, x13, x11
    str x13, [x0, #24]
    ldr x13, [x0, #64]
    eor x13, x13, x11
    str x13, [x0, #64]
    ldr x13, [x0, #104]
    eor x13, x13, x11
    str x13, [x0, #104]
    ldr x13, [x0, #144]
    eor x13, x13, x11
    str x13, [x0, #144]
    ldr x13, [x0, #184]
    eor x13, x13, x11
    str x13, [x0, #184]
    eor x12, x6, x3, ror #63
    ldr x13, [x0, #32]
    eor x13, x13, x12
    str x13, [x0, #32]
    ldr x13, [x0, #72]
    eor x13, x13, x12
    str x13, [x0, #72]
    ldr x13, [x0, #112]
    eor x13, x13, x12
    str x13, [x0, #112]
    ldr x13, [x0, #152]
    eor x13, x13, x12
    str x13, [x0, #152]
    ldr x13, [x0, #192]
    eor x13, x13, x12
    str x13, [x0, #192]
    ldr x3, [x0, #8]
    ldr x4, [x0, #80]
    ror x3, x3, #63
    str x3, [x0, #80]
    mov x3, x4
    ldr x4, [x0, #56]
    ror x3, x3, #61
    str x3, [x0, #56]
    mov x3, x4
    ldr x4, [x0, #88]
    ror x3, x3, #58
    str x3, [x0, #88]
    mov x3, x4
    ldr x4, [x0, #136]
    ror x3, x3, #54
    str x3, [x0, #136]
    mov x3, x4
    ldr x4, [x0, #144]
    ror x3, x3, #49
    str x3, [x0, #144]
    mov x3, x4
    ldr x4, [x0, #24]
    ror x3, x3, #43
    str x3, [x0, #24]
    mov x3, x4
    ldr x4, [x0, #40]
    ror x3, x3, #36
    str x3, [x0, #40]
    mov x3, x4
    ldr x4, [x0, #128]
    ror x3, x3, #28
    str x3, [x0, #128]
    mov x3, x4
    ldr x4, [x0, #64]
    ror x3, x3, #19
    str x3, [x0, #64]
    mov x3, x4
    ldr x4, [x0, #168]
    ror x3, x3, #9
    str x3, [x0, #168]
    mov x3, x4
    ldr x4, [x0, #192]
    ror x3, x3, #62
    str x3, [x0, #192]
    mov x3, x4
    ldr x4, [x0, #32]
    ror x3, x3, #50
    str x3, [x0, #32]
    mov x3, x4
    ldr x4, [x0, #120]
    ror x3, x3, #37
    str x3, [x0, #120]
    mov x3, x4
    ldr x4, [x0, #184]
    ror x3, x3, #23
    str x3, [x0, #184]
    mov x3, x4
    ldr x4, [x0, #152]
    ror x3, x3, #8
    str x3, [x0, #152]
    mov x3, x4
    ldr x4, [x0, #104]
    ror x3, x3, #56
    str x3, [x0, #104]
    mov x3, x4
    ldr x4, [x0, #96]
    ror x3, x3, #39
    str x3, [x0, #96]
    mov x3, x4
    ldr x4, [x0, #16]
    ror x3, x3, #21
    str x3, [x0, #16]
    mov x3, x4
    ldr x4, [x0, #160]
    ror x3, x3, #2
    str x3, [x0, #160]
    mov x3, x4
    ldr x4, [x0, #112]
    ror x3, x3, #46
    str x3, [x0, #112]
    mov x3, x4
    ldr x4, [x0, #176]
    ror x3, x3, #25
    str x3, [x0, #176]
    mov x3, x4
    ldr x4, [x0, #72]
    ror x3, x3, #3
    str x3, [x0, #72]
    mov x3, x4
    ldr x4, [x0, #48]
    ror x3, x3, #44
    str x3, [x0, #48]
    mov x3, x4
    ldr x4, [x0, #8]
    ror x3, x3, #20
    str x3, [x0, #8]
    ldr x8, [x0, #0]
    ldr x9, [x0, #8]
    ldr x10, [x0, #16]
    ldr x11, [x0, #24]
    ldr x12, [x0, #32]
    bic x3, x10, x9
    eor x3, x8, x3
    str x3, [x0, #0]
    bic x3, x11, x10
    eor x3, x9, x3
    str x3, [x0, #8]
    bic x3, x12, x11
    eor x3, x10, x3
    str x3, [x0, #16]
    bic x3, x8, x12
    eor x3, x11, x3
    str x3, [x0, #24]
    bic x3, x9, x8
    eor x3, x12, x3
    str x3, [x0, #32]
    ldr x8, [x0, #40]
    ldr x9, [x0, #48]
    ldr x10, [x0, #56]
    ldr x11, [x0, #64]
    ldr x12, [x0, #72]
    bic x3, x10, x9
    eor x3, x8, x3
    str x3, [x0, #40]
    bic x3, x11, x10
    eor x3, x9, x3
    str x3, [x0, #48]
    bic x3, x12, x11
    eor x3, x10, x3
    str x3, [x0, #56]
    bic x3, x8, x12
    eor x3, x11, x3
    str x3, [x0, #64]
    bic x3, x9, x8
    eor x3, x12, x3
    str x3, [x0, #72]
    ldr x8, [x0, #80]
    ldr x9, [x0, #88]
    ldr x10, [x0, #96]
    ldr x11, [x0, #104]
    ldr x12, [x0, #112]
    bic x3, x10, x9
    eor x3, x8, x3
    str x3, [x0, #80]
    bic x3, x11, x10
    eor x3, x9, x3
    str x3, [x0, #88]
    bic x3, x12, x11
    eor x3, x10, x3
    str x3, [x0, #96]
    bic x3, x8, x12
    eor x3, x11, x3
    str x3, [x0, #104]
    bic x3, x9, x8
    eor x3, x12, x3
    str x3, [x0, #112]
    ldr x8, [x0, #120]
    ldr x9, [x0, #128]
    ldr x10, [x0, #136]
    ldr x11, [x0, #144]
    ldr x12, [x0, #152]
    bic x3, x10, x9
    eor x3, x8, x3
    str x3, [x0, #120]
    bic x3, x11, x10
    eor x3, x9, x3
    str x3, [x0, #128]
    bic x3, x12, x11
    eor x3, x10, x3
    str x3, [x0, #136]
    bic x3, x8, x12
    eor x3, x11, x3
    str x3, [x0, #144]
    bic x3, x9, x8
    eor x3, x12, x3
    str x3, [x0, #152]
    ldr x8, [x0, #160]
    ldr x9, [x0, #168]
    ldr x10, [x0, #176]
    ldr x11, [x0, #184]
    ldr x12, [x0, #192]
    bic x3, x10, x9
    eor x3, x8, x3
    str x3, [x0, #160]
    bic x3, x11, x10
    eor x3, x9, x3
    str x3, [x0, #168]
    bic x3, x12, x11
    eor x3, x10, x3
    str x3, [x0, #176]
    bic x3, x8, x12
    eor x3, x11, x3
    str x3, [x0, #184]
    bic x3, x9, x8
    eor x3, x12, x3
    str x3, [x0, #192]
    ldr x3, [x1], #8
    ldr x4, [x0, #0]
    eor x4, x4, x3
    str x4, [x0, #0]
    subs x2, x2, #1
    b.ne .Lselene_keccak_f1600_arm64_loop
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    mov x9, xzr
    mov x10, xzr
    mov x11, xzr
    mov x12, xzr
    mov x13, xzr
    ret
SELENE_FUNC_END(selene_keccak_f1600_arm64)

SELENE_FUNC_START(selene_keccak_f1600_x2_arm64)
    SELENE_ARM64_ADR(x1, selene_arm64_consts)
    mov x2, #24
.Lselene_keccak_f1600_x2_arm64_loop:
    ld1 { v0.16b }, [x0]
    add x3, x0, #16
    ld1 { v1.16b }, [x3]
    add x3, x0, #32
    ld1 { v2.16b }, [x3]
    add x3, x0, #48
    ld1 { v3.16b }, [x3]
    add x3, x0, #64
    ld1 { v4.16b }, [x3]
    add x3, x0, #80
    ld1 { v18.16b }, [x3]
    eor v0.16b, v0.16b, v18.16b
    add x3, x0, #96
    ld1 { v18.16b }, [x3]
    eor v1.16b, v1.16b, v18.16b
    add x3, x0, #112
    ld1 { v18.16b }, [x3]
    eor v2.16b, v2.16b, v18.16b
    add x3, x0, #128
    ld1 { v18.16b }, [x3]
    eor v3.16b, v3.16b, v18.16b
    add x3, x0, #144
    ld1 { v18.16b }, [x3]
    eor v4.16b, v4.16b, v18.16b
    add x3, x0, #160
    ld1 { v18.16b }, [x3]
    eor v0.16b, v0.16b, v18.16b
    add x3, x0, #176
    ld1 { v18.16b }, [x3]
    eor v1.16b, v1.16b, v18.16b
    add x3, x0, #192
    ld1 { v18.16b }, [x3]
    eor v2.16b, v2.16b, v18.16b
    add x3, x0, #208
    ld1 { v18.16b }, [x3]
    eor v3.16b, v3.16b, v18.16b
    add x3, x0, #224
    ld1 { v18.16b }, [x3]
    eor v4.16b, v4.16b, v18.16b
    add x3, x0, #240
    ld1 { v18.16b }, [x3]
    eor v0.16b, v0.16b, v18.16b
    add x3, x0, #256
    ld1 { v18.16b }, [x3]
    eor v1.16b, v1.16b, v18.16b
    add x3, x0, #272
    ld1 { v18.16b }, [x3]
    eor v2.16b, v2.16b, v18.16b
    add x3, x0, #288
    ld1 { v18.16b }, [x3]
    eor v3.16b, v3.16b, v18.16b
    add x3, x0, #304
    ld1 { v18.16b }, [x3]
    eor v4.16b, v4.16b, v18.16b
    add x3, x0, #320
    ld1 { v18.16b }, [x3]
    eor v0.16b, v0.16b, v18.16b
    add x3, x0, #336
    ld1 { v18.16b }, [x3]
    eor v1.16b, v1.16b, v18.16b
    add x3, x0, #352
    ld1 { v18.16b }, [x3]
    eor v2.16b, v2.16b, v18.16b
    add x3, x0, #368
    ld1 { v18.16b }, [x3]
    eor v3.16b, v3.16b, v18.16b
    add x3, x0, #384
    ld1 { v18.16b }, [x3]
    eor v4.16b, v4.16b, v18.16b
    shl v18.2d, v1.2d, #1
    ushr v19.2d, v1.2d, #63
    orr v5.16b, v18.16b, v19.16b
    eor v5.16b, v5.16b, v4.16b
    shl v18.2d, v2.2d, #1
    ushr v19.2d, v2.2d, #63
    orr v6.16b, v18.16b, v19.16b
    eor v6.16b, v6.16b, v0.16b
    shl v18.2d, v3.2d, #1
    ushr v19.2d, v3.2d, #63
    orr v7.16b, v18.16b, v19.16b
    eor v7.16b, v7.16b, v1.16b
    shl v18.2d, v4.2d, #1
    ushr v19.2d, v4.2d, #63
    orr v16.16b, v18.16b, v19.16b
    eor v16.16b, v16.16b, v2.16b
    shl v18.2d, v0.2d, #1
    ushr v19.2d, v0.2d, #63
    orr v17.16b, v18.16b, v19.16b
    eor v17.16b, v17.16b, v3.16b
    ld1 { v0.16b }, [x0]
    eor v0.16b, v0.16b, v5.16b
    st1 { v0.16b }, [x0]
    add x3, x0, #16
    ld1 { v18.16b }, [x3]
    eor v18.16b, v18.16b, v6.16b
    shl v19.2d, v18.2d, #1
    ushr v18.2d, v18.2d, #63
    orr v18.16b, v18.16b, v19.16b
    add x3, x0, #96
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v6.16b
    shl v20.2d, v19.2d, #44
    ushr v19.2d, v19.2d, #20
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #16
    st1 { v19.16b }, [x3]
    add x3, x0, #144
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v17.16b
    shl v20.2d, v19.2d, #20
    ushr v19.2d, v19.2d, #44
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #96
    st1 { v19.16b }, [x3]
    add x3, x0, #352
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v7.16b
    shl v20.2d, v19.2d, #61
    ushr v19.2d, v19.2d, #3
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #144
    st1 { v19.16b }, [x3]
    add x3, x0, #224
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v17.16b
    shl v20.2d, v19.2d, #39
    ushr v19.2d, v19.2d, #25
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #352
    st1 { v19.16b }, [x3]
    add x3, x0, #320
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v5.16b
    shl v20.2d, v19.2d, #18
    ushr v19.2d, v19.2d, #46
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #224
    st1 { v19.16b }, [x3]
    add x3, x0, #32
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v7.16b
    shl v20.2d, v19.2d, #62
    ushr v19.2d, v19.2d, #2
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #320
    st1 { v19.16b }, [x3]
    add x3, x0, #192
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v7.16b
    shl v20.2d, v19.2d, #43
    ushr v19.2d, v19.2d, #21
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #32
    st1 { v19.16b }, [x3]
    add x3, x0, #208
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v16.16b
    shl v20.2d, v19.2d, #25
    ushr v19.2d, v19.2d, #39
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #192
    st1 { v19.16b }, [x3]
    add x3, x0, #304
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v17.16b
    shl v20.2d, v19.2d, #8
    ushr v19.2d, v19.2d, #56
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #208
    st1 { v19.16b }, [x3]
    add x3, x0, #368
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v16.16b
    shl v20.2d, v19.2d, #56
    ushr v19.2d, v19.2d, #8
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #304
    st1 { v19.16b }, [x3]
    add x3, x0, #240
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v5.16b
    shl v20.2d, v19.2d, #41
    ushr v19.2d, v19.2d, #23
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #368
    st1 { v19.16b }, [x3]
    add x3, x0, #64
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v17.16b
    shl v20.2d, v19.2d, #27
    ushr v19.2d, v19.2d, #37
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #240
    st1 { v19.16b }, [x3]
    add x3, x0, #384
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v17.16b
    shl v20.2d, v19.2d, #14
    ushr v19.2d, v19.2d, #50
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #64
    st1 { v19.16b }, [x3]
    add x3, x0, #336
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v6.16b
    shl v20.2d, v19.2d, #2
    ushr v19.2d, v19.2d, #62
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #384
    st1 { v19.16b }, [x3]
    add x3, x0, #128
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v16.16b
    shl v20.2d, v19.2d, #55
    ushr v19.2d, v19.2d, #9
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #336
    st1 { v19.16b }, [x3]
    add x3, x0, #256
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v6.16b
    shl v20.2d, v19.2d, #45
    ushr v19.2d, v19.2d, #19
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #128
    st1 { v19.16b }, [x3]
    add x3, x0, #80
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v5.16b
    shl v20.2d, v19.2d, #36
    ushr v19.2d, v19.2d, #28
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #256
    st1 { v19.16b }, [x3]
    add x3, x0, #48
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v16.16b
    shl v20.2d, v19.2d, #28
    ushr v19.2d, v19.2d, #36
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #80
    st1 { v19.16b }, [x3]
    add x3, x0, #288
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v16.16b
    shl v20.2d, v19.2d, #21
    ushr v19.2d, v19.2d, #43
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #48
    st1 { v19.16b }, [x3]
    add x3, x0, #272
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v7.16b
    shl v20.2d, v19.2d, #15
    ushr v19.2d, v19.2d, #49
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #288
    st1 { v19.16b }, [x3]
    add x3, x0, #176
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v6.16b
    shl v20.2d, v19.2d, #10
    ushr v19.2d, v19.2d, #54
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #272
    st1 { v19.16b }, [x3]
    add x3, x0, #112
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v7.16b
    shl v20.2d, v19.2d, #6
    ushr v19.2d, v19.2d, #58
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #176
    st1 { v19.16b }, [x3]
    add x3, x0, #160
    ld1 { v19.16b }, [x3]
    eor v19.16b, v19.16b, v5.16b
    shl v20.2d, v19.2d, #3
    ushr v19.2d, v19.2d, #61
    orr v19.16b, v19.16b, v20.16b
    add x3, x0, #112
    st1 { v19.16b }, [x3]
    add x3, x0, #160
    st1 { v18.16b }, [x3]
    ld1 { v0.16b }, [x0]
    add x3, x0, #16
    ld1 { v1.16b }, [x3]
    add x3, x0, #32
    ld1 { v2.16b }, [x3]
    add x3, x0, #48
    ld1 { v3.16b }, [x3]
    add x3, x0, #64
    ld1 { v4.16b }, [x3]
    bic v18.16b, v2.16b, v1.16b
    eor v5.16b, v0.16b, v18.16b
    bic v18.16b, v3.16b, v2.16b
    eor v6.16b, v1.16b, v18.16b
    bic v18.16b, v4.16b, v3.16b
    eor v7.16b, v2.16b, v18.16b
    bic v18.16b, v0.16b, v4.16b
    eor v16.16b, v3.16b, v18.16b
    bic v18.16b, v1.16b, v0.16b
    eor v17.16b, v4.16b, v18.16b
    ld1r { v18.2d }, [x1], #8
    eor v5.16b, v5.16b, v18.16b
    st1 { v5.16b }, [x0]
    add x3, x0, #16
    st1 { v6.16b }, [x3]
    add x3, x0, #32
    st1 { v7.16b }, [x3]
    add x3, x0, #48
    st1 { v16.16b }, [x3]
    add x3, x0, #64
    st1 { v17.16b }, [x3]
    add x3, x0, #80
    ld1 { v0.16b }, [x3]
    add x3, x0, #96
    ld1 { v1.16b }, [x3]
    add x3, x0, #112
    ld1 { v2.16b }, [x3]
    add x3, x0, #128
    ld1 { v3.16b }, [x3]
    add x3, x0, #144
    ld1 { v4.16b }, [x3]
    bic v18.16b, v2.16b, v1.16b
    eor v5.16b, v0.16b, v18.16b
    bic v18.16b, v3.16b, v2.16b
    eor v6.16b, v1.16b, v18.16b
    bic v18.16b, v4.16b, v3.16b
    eor v7.16b, v2.16b, v18.16b
    bic v18.16b, v0.16b, v4.16b
    eor v16.16b, v3.16b, v18.16b
    bic v18.16b, v1.16b, v0.16b
    eor v17.16b, v4.16b, v18.16b
    add x3, x0, #80
    st1 { v5.16b }, [x3]
    add x3, x0, #96
    st1 { v6.16b }, [x3]
    add x3, x0, #112
    st1 { v7.16b }, [x3]
    add x3, x0, #128
    st1 { v16.16b }, [x3]
    add x3, x0, #144
    st1 { v17.16b }, [x3]
    add x3, x0, #160
    ld1 { v0.16b }, [x3]
    add x3, x0, #176
    ld1 { v1.16b }, [x3]
    add x3, x0, #192
    ld1 { v2.16b }, [x3]
    add x3, x0, #208
    ld1 { v3.16b }, [x3]
    add x3, x0, #224
    ld1 { v4.16b }, [x3]
    bic v18.16b, v2.16b, v1.16b
    eor v5.16b, v0.16b, v18.16b
    bic v18.16b, v3.16b, v2.16b
    eor v6.16b, v1.16b, v18.16b
    bic v18.16b, v4.16b, v3.16b
    eor v7.16b, v2.16b, v18.16b
    bic v18.16b, v0.16b, v4.16b
    eor v16.16b, v3.16b, v18.16b
    bic v18.16b, v1.16b, v0.16b
    eor v17.16b, v4.16b, v18.16b
    add x3, x0, #160
    st1 { v5.16b }, [x3]
    add x3, x0, #176
    st1 { v6.16b }, [x3]
    add x3, x0, #192
    st1 { v7.16b }, [x3]
    add x3, x0, #208
    st1 { v16.16b }, [x3]
    add x3, x0, #224
    st1 { v17.16b }, [x3]
    add x3, x0, #240
    ld1 { v0.16b }, [x3]
    add x3, x0, #256
    ld1 { v1.16b }, [x3]
    add x3, x0, #272
    ld1 { v2.16b }, [x3]
    add x3, x0, #288
    ld1 { v3.16b }, [x3]
    add x3, x0, #304
    ld1 { v4.16b }, [x3]
    bic v18.16b, v2.16b, v1.16b
    eor v5.16b, v0.16b, v18.16b
    bic v18.16b, v3.16b, v2.16b
    eor v6.16b, v1.16b, v18.16b
    bic v18.16b, v4.16b, v3.16b
    eor v7.16b, v2.16b, v18.16b
    bic v18.16b, v0.16b, v4.16b
    eor v16.16b, v3.16b, v18.16b
    bic v18.16b, v1.16b, v0.16b
    eor v17.16b, v4.16b, v18.16b
    add x3, x0, #240
    st1 { v5.16b }, [x3]
    add x3, x0, #256
    st1 { v6.16b }, [x3]
    add x3, x0, #272
    st1 { v7.16b }, [x3]
    add x3, x0, #288
    st1 { v16.16b }, [x3]
    add x3, x0, #304
    st1 { v17.16b }, [x3]
    add x3, x0, #320
    ld1 { v0.16b }, [x3]
    add x3, x0, #336
    ld1 { v1.16b }, [x3]
    add x3, x0, #352
    ld1 { v2.16b }, [x3]
    add x3, x0, #368
    ld1 { v3.16b }, [x3]
    add x3, x0, #384
    ld1 { v4.16b }, [x3]
    bic v18.16b, v2.16b, v1.16b
    eor v5.16b, v0.16b, v18.16b
    bic v18.16b, v3.16b, v2.16b
    eor v6.16b, v1.16b, v18.16b
    bic v18.16b, v4.16b, v3.16b
    eor v7.16b, v2.16b, v18.16b
    bic v18.16b, v0.16b, v4.16b
    eor v16.16b, v3.16b, v18.16b
    bic v18.16b, v1.16b, v0.16b
    eor v17.16b, v4.16b, v18.16b
    add x3, x0, #320
    st1 { v5.16b }, [x3]
    add x3, x0, #336
    st1 { v6.16b }, [x3]
    add x3, x0, #352
    st1 { v7.16b }, [x3]
    add x3, x0, #368
    st1 { v16.16b }, [x3]
    add x3, x0, #384
    st1 { v17.16b }, [x3]
    subs x2, x2, #1
    b.ne .Lselene_keccak_f1600_x2_arm64_loop
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    ret
SELENE_FUNC_END(selene_keccak_f1600_x2_arm64)

SELENE_FUNC_START(selene_ntt288_arm64)
    SELENE_ARM64_ADR(x10, selene_arm64_consts)
    add x3, x10, #192
    ld1 { v22.16b }, [x3]
    add x3, x10, #208
    ld1 { v23.16b }, [x3]
    add x3, x10, #256
    ld1 { v24.16b }, [x3]
    ld1 { v0.16b }, [x1]
    add x3, x1, #288
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    st1 { v5.16b }, [x0]
    add x3, x0, #288
    st1 { v6.16b }, [x3]
    add x3, x1, #16
    ld1 { v0.16b }, [x3]
    add x3, x1, #304
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #16
    st1 { v5.16b }, [x3]
    add x3, x0, #304
    st1 { v6.16b }, [x3]
    add x3, x1, #32
    ld1 { v0.16b }, [x3]
    add x3, x1, #320
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #32
    st1 { v5.16b }, [x3]
    add x3, x0, #320
    st1 { v6.16b }, [x3]
    add x3, x1, #48
    ld1 { v0.16b }, [x3]
    add x3, x1, #336
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #48
    st1 { v5.16b }, [x3]
    add x3, x0, #336
    st1 { v6.16b }, [x3]
    add x3, x1, #64
    ld1 { v0.16b }, [x3]
    add x3, x1, #352
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #64
    st1 { v5.16b }, [x3]
    add x3, x0, #352
    st1 { v6.16b }, [x3]
    add x3, x1, #80
    ld1 { v0.16b }, [x3]
    add x3, x1, #368
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #80
    st1 { v5.16b }, [x3]
    add x3, x0, #368
    st1 { v6.16b }, [x3]
    add x3, x1, #96
    ld1 { v0.16b }, [x3]
    add x3, x1, #384
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #96
    st1 { v5.16b }, [x3]
    add x3, x0, #384
    st1 { v6.16b }, [x3]
    add x3, x1, #112
    ld1 { v0.16b }, [x3]
    add x3, x1, #400
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #112
    st1 { v5.16b }, [x3]
    add x3, x0, #400
    st1 { v6.16b }, [x3]
    add x3, x1, #128
    ld1 { v0.16b }, [x3]
    add x3, x1, #416
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #128
    st1 { v5.16b }, [x3]
    add x3, x0, #416
    st1 { v6.16b }, [x3]
    add x3, x1, #144
    ld1 { v0.16b }, [x3]
    add x3, x1, #432
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #144
    st1 { v5.16b }, [x3]
    add x3, x0, #432
    st1 { v6.16b }, [x3]
    add x3, x1, #160
    ld1 { v0.16b }, [x3]
    add x3, x1, #448
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #160
    st1 { v5.16b }, [x3]
    add x3, x0, #448
    st1 { v6.16b }, [x3]
    add x3, x1, #176
    ld1 { v0.16b }, [x3]
    add x3, x1, #464
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #176
    st1 { v5.16b }, [x3]
    add x3, x0, #464
    st1 { v6.16b }, [x3]
    add x3, x1, #192
    ld1 { v0.16b }, [x3]
    add x3, x1, #480
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #192
    st1 { v5.16b }, [x3]
    add x3, x0, #480
    st1 { v6.16b }, [x3]
    add x3, x1, #208
    ld1 { v0.16b }, [x3]
    add x3, x1, #496
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #208
    st1 { v5.16b }, [x3]
    add x3, x0, #496
    st1 { v6.16b }, [x3]
    add x3, x1, #224
    ld1 { v0.16b }, [x3]
    add x3, x1, #512
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #224
    st1 { v5.16b }, [x3]
    add x3, x0, #512
    st1 { v6.16b }, [x3]
    add x3, x1, #240
    ld1 { v0.16b }, [x3]
    add x3, x1, #528
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #240
    st1 { v5.16b }, [x3]
    add x3, x0, #528
    st1 { v6.16b }, [x3]
    add x3, x1, #256
    ld1 { v0.16b }, [x3]
    add x3, x1, #544
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #256
    st1 { v5.16b }, [x3]
    add x3, x0, #544
    st1 { v6.16b }, [x3]
    add x3, x1, #272
    ld1 { v0.16b }, [x3]
    add x3, x1, #560
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    add v5.8h, v0.8h, v2.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v3.8h, v5.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v5.8h, v5.8h, v3.8h
    add v6.8h, v0.8h, v1.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    sub v6.8h, v6.8h, v2.8h
    sshr v3.8h, v6.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v6.8h, v6.8h, v3.8h
    add x3, x0, #272
    st1 { v5.16b }, [x3]
    add x3, x0, #560
    st1 { v6.16b }, [x3]
    add x3, x10, #320
    ld1 { v24.16b }, [x3]
    ld1 { v0.16b }, [x0]
    add x3, x0, #144
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    st1 { v2.16b }, [x0]
    add x3, x0, #144
    st1 { v1.16b }, [x3]
    add x3, x0, #16
    ld1 { v0.16b }, [x3]
    add x3, x0, #160
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #16
    st1 { v2.16b }, [x3]
    add x3, x0, #160
    st1 { v1.16b }, [x3]
    add x3, x0, #32
    ld1 { v0.16b }, [x3]
    add x3, x0, #176
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #32
    st1 { v2.16b }, [x3]
    add x3, x0, #176
    st1 { v1.16b }, [x3]
    add x3, x0, #48
    ld1 { v0.16b }, [x3]
    add x3, x0, #192
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #48
    st1 { v2.16b }, [x3]
    add x3, x0, #192
    st1 { v1.16b }, [x3]
    add x3, x0, #64
    ld1 { v0.16b }, [x3]
    add x3, x0, #208
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #64
    st1 { v2.16b }, [x3]
    add x3, x0, #208
    st1 { v1.16b }, [x3]
    add x3, x0, #80
    ld1 { v0.16b }, [x3]
    add x3, x0, #224
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #80
    st1 { v2.16b }, [x3]
    add x3, x0, #224
    st1 { v1.16b }, [x3]
    add x3, x0, #96
    ld1 { v0.16b }, [x3]
    add x3, x0, #240
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #96
    st1 { v2.16b }, [x3]
    add x3, x0, #240
    st1 { v1.16b }, [x3]
    add x3, x0, #112
    ld1 { v0.16b }, [x3]
    add x3, x0, #256
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #112
    st1 { v2.16b }, [x3]
    add x3, x0, #256
    st1 { v1.16b }, [x3]
    add x3, x0, #128
    ld1 { v0.16b }, [x3]
    add x3, x0, #272
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #128
    st1 { v2.16b }, [x3]
    add x3, x0, #272
    st1 { v1.16b }, [x3]
    ld1 { v0.16b }, [x0]
    add x3, x0, #16
    ld1 { v16.h }[0], [x3]
    add x3, x0, #18
    ld1 { v1.16b }, [x3]
    add x3, x0, #34
    ld1 { v16.h }[1], [x3]
    add x3, x0, #36
    ld1 { v2.16b }, [x3]
    add x3, x0, #52
    ld1 { v16.h }[2], [x3]
    add x3, x0, #54
    ld1 { v3.16b }, [x3]
    add x3, x0, #70
    ld1 { v16.h }[3], [x3]
    add x3, x0, #72
    ld1 { v4.16b }, [x3]
    add x3, x0, #88
    ld1 { v16.h }[4], [x3]
    add x3, x0, #90
    ld1 { v5.16b }, [x3]
    add x3, x0, #106
    ld1 { v16.h }[5], [x3]
    add x3, x0, #108
    ld1 { v6.16b }, [x3]
    add x3, x0, #124
    ld1 { v16.h }[6], [x3]
    add x3, x0, #126
    ld1 { v7.16b }, [x3]
    add x3, x0, #142
    ld1 { v16.h }[7], [x3]
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x10, #352
    ld1 { v17.16b }, [x3]
    ext v18.16b, v0.16b, v0.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v0.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.2d, v21.2d, v18.2d
    ext v18.16b, v1.16b, v1.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v1.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.2d, v21.2d, v18.2d
    ext v18.16b, v2.16b, v2.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v2.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.2d, v21.2d, v18.2d
    ext v18.16b, v3.16b, v3.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v3.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.2d, v21.2d, v18.2d
    ext v18.16b, v4.16b, v4.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v4.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v4.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.2d, v21.2d, v18.2d
    ext v18.16b, v5.16b, v5.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v5.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v5.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.2d, v21.2d, v18.2d
    ext v18.16b, v6.16b, v6.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v6.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.2d, v21.2d, v18.2d
    ext v18.16b, v7.16b, v7.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v7.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v7.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.2d, v21.2d, v18.2d
    ext v18.16b, v16.16b, v16.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v16.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v16.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.2d, v21.2d, v18.2d
    add x3, x10, #368
    ld1 { v17.16b }, [x3]
    trn1 v21.4s, v0.4s, v0.4s
    trn2 v18.4s, v0.4s, v0.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.4s, v0.4s, v18.4s
    trn1 v21.4s, v1.4s, v1.4s
    trn2 v18.4s, v1.4s, v1.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.4s, v1.4s, v18.4s
    trn1 v21.4s, v2.4s, v2.4s
    trn2 v18.4s, v2.4s, v2.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.4s, v2.4s, v18.4s
    trn1 v21.4s, v3.4s, v3.4s
    trn2 v18.4s, v3.4s, v3.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.4s, v3.4s, v18.4s
    trn1 v21.4s, v4.4s, v4.4s
    trn2 v18.4s, v4.4s, v4.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.4s, v4.4s, v18.4s
    trn1 v21.4s, v5.4s, v5.4s
    trn2 v18.4s, v5.4s, v5.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.4s, v5.4s, v18.4s
    trn1 v21.4s, v6.4s, v6.4s
    trn2 v18.4s, v6.4s, v6.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.4s, v6.4s, v18.4s
    trn1 v21.4s, v7.4s, v7.4s
    trn2 v18.4s, v7.4s, v7.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.4s, v7.4s, v18.4s
    trn1 v21.4s, v16.4s, v16.4s
    trn2 v18.4s, v16.4s, v16.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.4s, v16.4s, v18.4s
    add x3, x10, #384
    ld1 { v17.16b }, [x3]
    trn1 v21.8h, v0.8h, v0.8h
    trn2 v18.8h, v0.8h, v0.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.8h, v0.8h, v18.8h
    trn1 v21.8h, v1.8h, v1.8h
    trn2 v18.8h, v1.8h, v1.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.8h, v1.8h, v18.8h
    trn1 v21.8h, v2.8h, v2.8h
    trn2 v18.8h, v2.8h, v2.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.8h, v2.8h, v18.8h
    trn1 v21.8h, v3.8h, v3.8h
    trn2 v18.8h, v3.8h, v3.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.8h, v3.8h, v18.8h
    trn1 v21.8h, v4.8h, v4.8h
    trn2 v18.8h, v4.8h, v4.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.8h, v4.8h, v18.8h
    trn1 v21.8h, v5.8h, v5.8h
    trn2 v18.8h, v5.8h, v5.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.8h, v5.8h, v18.8h
    trn1 v21.8h, v6.8h, v6.8h
    trn2 v18.8h, v6.8h, v6.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.8h, v6.8h, v18.8h
    trn1 v21.8h, v7.8h, v7.8h
    trn2 v18.8h, v7.8h, v7.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.8h, v7.8h, v18.8h
    trn1 v21.8h, v16.8h, v16.8h
    trn2 v18.8h, v16.8h, v16.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.8h, v16.8h, v18.8h
    add x3, x10, #400
    ld1 { v17.16b }, [x3]
    mul v19.8h, v3.8h, v17.8h
    sqdmulh v20.8h, v3.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v3.8h, v20.8h, v19.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add x3, x10, #416
    ld1 { v17.16b }, [x3]
    mul v19.8h, v6.8h, v17.8h
    sqdmulh v20.8h, v6.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v6.8h, v20.8h, v19.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v3.8h, v6.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v3.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v6.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v0.8h, v6.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v6.8h, v0.8h, v3.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add v3.8h, v17.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v6.8h, v6.8h, v18.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    add x3, x10, #400
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #416
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v4.8h, v7.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v1.8h, v7.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v7.8h, v1.8h, v4.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    orr v1.16b, v21.16b, v21.16b
    add v4.8h, v17.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v7.8h, v7.8h, v18.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #400
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #416
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v5.8h, v16.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v2.8h, v16.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v16.8h, v2.8h, v5.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v2.16b, v21.16b, v21.16b
    add v5.8h, v17.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    add x3, x10, #432
    ld1 { v17.16b }, [x3]
    mul v19.8h, v1.8h, v17.8h
    sqdmulh v20.8h, v1.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v1.8h, v20.8h, v19.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add x3, x10, #480
    ld1 { v17.16b }, [x3]
    mul v19.8h, v2.8h, v17.8h
    sqdmulh v20.8h, v2.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v2.8h, v20.8h, v19.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v1.8h, v2.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v1.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v2.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v0.8h, v2.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v2.8h, v0.8h, v1.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add v1.8h, v17.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v2.8h, v2.8h, v18.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    add x3, x10, #448
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #496
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v4.8h, v5.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v3.8h, v5.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v5.8h, v3.8h, v4.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    orr v3.16b, v21.16b, v21.16b
    add v4.8h, v17.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v5.8h, v5.8h, v18.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #464
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #512
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v7.8h, v16.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v6.8h, v16.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v16.8h, v6.8h, v7.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v6.16b, v21.16b, v21.16b
    add v7.8h, v17.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    st1 { v0.16b }, [x0]
    add x3, x0, #16
    st1 { v16.h }[0], [x3]
    add x3, x0, #18
    st1 { v1.16b }, [x3]
    add x3, x0, #34
    st1 { v16.h }[1], [x3]
    add x3, x0, #36
    st1 { v2.16b }, [x3]
    add x3, x0, #52
    st1 { v16.h }[2], [x3]
    add x3, x0, #54
    st1 { v3.16b }, [x3]
    add x3, x0, #70
    st1 { v16.h }[3], [x3]
    add x3, x0, #72
    st1 { v4.16b }, [x3]
    add x3, x0, #88
    st1 { v16.h }[4], [x3]
    add x3, x0, #90
    st1 { v5.16b }, [x3]
    add x3, x0, #106
    st1 { v16.h }[5], [x3]
    add x3, x0, #108
    st1 { v6.16b }, [x3]
    add x3, x0, #124
    st1 { v16.h }[6], [x3]
    add x3, x0, #126
    st1 { v7.16b }, [x3]
    add x3, x0, #142
    st1 { v16.h }[7], [x3]
    add x3, x0, #144
    ld1 { v0.16b }, [x3]
    add x3, x0, #160
    ld1 { v16.h }[0], [x3]
    add x3, x0, #162
    ld1 { v1.16b }, [x3]
    add x3, x0, #178
    ld1 { v16.h }[1], [x3]
    add x3, x0, #180
    ld1 { v2.16b }, [x3]
    add x3, x0, #196
    ld1 { v16.h }[2], [x3]
    add x3, x0, #198
    ld1 { v3.16b }, [x3]
    add x3, x0, #214
    ld1 { v16.h }[3], [x3]
    add x3, x0, #216
    ld1 { v4.16b }, [x3]
    add x3, x0, #232
    ld1 { v16.h }[4], [x3]
    add x3, x0, #234
    ld1 { v5.16b }, [x3]
    add x3, x0, #250
    ld1 { v16.h }[5], [x3]
    add x3, x0, #252
    ld1 { v6.16b }, [x3]
    add x3, x0, #268
    ld1 { v16.h }[6], [x3]
    add x3, x0, #270
    ld1 { v7.16b }, [x3]
    add x3, x0, #286
    ld1 { v16.h }[7], [x3]
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x10, #528
    ld1 { v17.16b }, [x3]
    ext v18.16b, v0.16b, v0.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v0.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.2d, v21.2d, v18.2d
    ext v18.16b, v1.16b, v1.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v1.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.2d, v21.2d, v18.2d
    ext v18.16b, v2.16b, v2.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v2.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.2d, v21.2d, v18.2d
    ext v18.16b, v3.16b, v3.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v3.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.2d, v21.2d, v18.2d
    ext v18.16b, v4.16b, v4.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v4.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v4.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.2d, v21.2d, v18.2d
    ext v18.16b, v5.16b, v5.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v5.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v5.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.2d, v21.2d, v18.2d
    ext v18.16b, v6.16b, v6.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v6.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.2d, v21.2d, v18.2d
    ext v18.16b, v7.16b, v7.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v7.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v7.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.2d, v21.2d, v18.2d
    ext v18.16b, v16.16b, v16.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v16.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v16.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.2d, v21.2d, v18.2d
    add x3, x10, #544
    ld1 { v17.16b }, [x3]
    trn1 v21.4s, v0.4s, v0.4s
    trn2 v18.4s, v0.4s, v0.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.4s, v0.4s, v18.4s
    trn1 v21.4s, v1.4s, v1.4s
    trn2 v18.4s, v1.4s, v1.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.4s, v1.4s, v18.4s
    trn1 v21.4s, v2.4s, v2.4s
    trn2 v18.4s, v2.4s, v2.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.4s, v2.4s, v18.4s
    trn1 v21.4s, v3.4s, v3.4s
    trn2 v18.4s, v3.4s, v3.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.4s, v3.4s, v18.4s
    trn1 v21.4s, v4.4s, v4.4s
    trn2 v18.4s, v4.4s, v4.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.4s, v4.4s, v18.4s
    trn1 v21.4s, v5.4s, v5.4s
    trn2 v18.4s, v5.4s, v5.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.4s, v5.4s, v18.4s
    trn1 v21.4s, v6.4s, v6.4s
    trn2 v18.4s, v6.4s, v6.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.4s, v6.4s, v18.4s
    trn1 v21.4s, v7.4s, v7.4s
    trn2 v18.4s, v7.4s, v7.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.4s, v7.4s, v18.4s
    trn1 v21.4s, v16.4s, v16.4s
    trn2 v18.4s, v16.4s, v16.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.4s, v16.4s, v18.4s
    add x3, x10, #560
    ld1 { v17.16b }, [x3]
    trn1 v21.8h, v0.8h, v0.8h
    trn2 v18.8h, v0.8h, v0.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.8h, v0.8h, v18.8h
    trn1 v21.8h, v1.8h, v1.8h
    trn2 v18.8h, v1.8h, v1.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.8h, v1.8h, v18.8h
    trn1 v21.8h, v2.8h, v2.8h
    trn2 v18.8h, v2.8h, v2.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.8h, v2.8h, v18.8h
    trn1 v21.8h, v3.8h, v3.8h
    trn2 v18.8h, v3.8h, v3.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.8h, v3.8h, v18.8h
    trn1 v21.8h, v4.8h, v4.8h
    trn2 v18.8h, v4.8h, v4.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.8h, v4.8h, v18.8h
    trn1 v21.8h, v5.8h, v5.8h
    trn2 v18.8h, v5.8h, v5.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.8h, v5.8h, v18.8h
    trn1 v21.8h, v6.8h, v6.8h
    trn2 v18.8h, v6.8h, v6.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.8h, v6.8h, v18.8h
    trn1 v21.8h, v7.8h, v7.8h
    trn2 v18.8h, v7.8h, v7.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.8h, v7.8h, v18.8h
    trn1 v21.8h, v16.8h, v16.8h
    trn2 v18.8h, v16.8h, v16.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.8h, v16.8h, v18.8h
    add x3, x10, #576
    ld1 { v17.16b }, [x3]
    mul v19.8h, v3.8h, v17.8h
    sqdmulh v20.8h, v3.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v3.8h, v20.8h, v19.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add x3, x10, #592
    ld1 { v17.16b }, [x3]
    mul v19.8h, v6.8h, v17.8h
    sqdmulh v20.8h, v6.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v6.8h, v20.8h, v19.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v3.8h, v6.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v3.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v6.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v0.8h, v6.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v6.8h, v0.8h, v3.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add v3.8h, v17.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v6.8h, v6.8h, v18.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    add x3, x10, #576
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #592
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v4.8h, v7.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v1.8h, v7.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v7.8h, v1.8h, v4.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    orr v1.16b, v21.16b, v21.16b
    add v4.8h, v17.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v7.8h, v7.8h, v18.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #576
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #592
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v5.8h, v16.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v2.8h, v16.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v16.8h, v2.8h, v5.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v2.16b, v21.16b, v21.16b
    add v5.8h, v17.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    add x3, x10, #608
    ld1 { v17.16b }, [x3]
    mul v19.8h, v1.8h, v17.8h
    sqdmulh v20.8h, v1.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v1.8h, v20.8h, v19.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add x3, x10, #656
    ld1 { v17.16b }, [x3]
    mul v19.8h, v2.8h, v17.8h
    sqdmulh v20.8h, v2.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v2.8h, v20.8h, v19.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v1.8h, v2.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v1.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v2.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v0.8h, v2.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v2.8h, v0.8h, v1.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add v1.8h, v17.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v2.8h, v2.8h, v18.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    add x3, x10, #624
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #672
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v4.8h, v5.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v3.8h, v5.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v5.8h, v3.8h, v4.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    orr v3.16b, v21.16b, v21.16b
    add v4.8h, v17.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v5.8h, v5.8h, v18.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #640
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #688
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v7.8h, v16.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v6.8h, v16.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v16.8h, v6.8h, v7.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v6.16b, v21.16b, v21.16b
    add v7.8h, v17.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x0, #144
    st1 { v0.16b }, [x3]
    add x3, x0, #160
    st1 { v16.h }[0], [x3]
    add x3, x0, #162
    st1 { v1.16b }, [x3]
    add x3, x0, #178
    st1 { v16.h }[1], [x3]
    add x3, x0, #180
    st1 { v2.16b }, [x3]
    add x3, x0, #196
    st1 { v16.h }[2], [x3]
    add x3, x0, #198
    st1 { v3.16b }, [x3]
    add x3, x0, #214
    st1 { v16.h }[3], [x3]
    add x3, x0, #216
    st1 { v4.16b }, [x3]
    add x3, x0, #232
    st1 { v16.h }[4], [x3]
    add x3, x0, #234
    st1 { v5.16b }, [x3]
    add x3, x0, #250
    st1 { v16.h }[5], [x3]
    add x3, x0, #252
    st1 { v6.16b }, [x3]
    add x3, x0, #268
    st1 { v16.h }[6], [x3]
    add x3, x0, #270
    st1 { v7.16b }, [x3]
    add x3, x0, #286
    st1 { v16.h }[7], [x3]
    add x3, x10, #336
    ld1 { v24.16b }, [x3]
    add x3, x0, #288
    ld1 { v0.16b }, [x3]
    add x3, x0, #432
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #288
    st1 { v2.16b }, [x3]
    add x3, x0, #432
    st1 { v1.16b }, [x3]
    add x3, x0, #304
    ld1 { v0.16b }, [x3]
    add x3, x0, #448
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #304
    st1 { v2.16b }, [x3]
    add x3, x0, #448
    st1 { v1.16b }, [x3]
    add x3, x0, #320
    ld1 { v0.16b }, [x3]
    add x3, x0, #464
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #320
    st1 { v2.16b }, [x3]
    add x3, x0, #464
    st1 { v1.16b }, [x3]
    add x3, x0, #336
    ld1 { v0.16b }, [x3]
    add x3, x0, #480
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #336
    st1 { v2.16b }, [x3]
    add x3, x0, #480
    st1 { v1.16b }, [x3]
    add x3, x0, #352
    ld1 { v0.16b }, [x3]
    add x3, x0, #496
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #352
    st1 { v2.16b }, [x3]
    add x3, x0, #496
    st1 { v1.16b }, [x3]
    add x3, x0, #368
    ld1 { v0.16b }, [x3]
    add x3, x0, #512
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #368
    st1 { v2.16b }, [x3]
    add x3, x0, #512
    st1 { v1.16b }, [x3]
    add x3, x0, #384
    ld1 { v0.16b }, [x3]
    add x3, x0, #528
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #384
    st1 { v2.16b }, [x3]
    add x3, x0, #528
    st1 { v1.16b }, [x3]
    add x3, x0, #400
    ld1 { v0.16b }, [x3]
    add x3, x0, #544
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #400
    st1 { v2.16b }, [x3]
    add x3, x0, #544
    st1 { v1.16b }, [x3]
    add x3, x0, #416
    ld1 { v0.16b }, [x3]
    add x3, x0, #560
    ld1 { v1.16b }, [x3]
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #416
    st1 { v2.16b }, [x3]
    add x3, x0, #560
    st1 { v1.16b }, [x3]
    add x3, x0, #288
    ld1 { v0.16b }, [x3]
    add x3, x0, #304
    ld1 { v16.h }[0], [x3]
    add x3, x0, #306
    ld1 { v1.16b }, [x3]
    add x3, x0, #322
    ld1 { v16.h }[1], [x3]
    add x3, x0, #324
    ld1 { v2.16b }, [x3]
    add x3, x0, #340
    ld1 { v16.h }[2], [x3]
    add x3, x0, #342
    ld1 { v3.16b }, [x3]
    add x3, x0, #358
    ld1 { v16.h }[3], [x3]
    add x3, x0, #360
    ld1 { v4.16b }, [x3]
    add x3, x0, #376
    ld1 { v16.h }[4], [x3]
    add x3, x0, #378
    ld1 { v5.16b }, [x3]
    add x3, x0, #394
    ld1 { v16.h }[5], [x3]
    add x3, x0, #396
    ld1 { v6.16b }, [x3]
    add x3, x0, #412
    ld1 { v16.h }[6], [x3]
    add x3, x0, #414
    ld1 { v7.16b }, [x3]
    add x3, x0, #430
    ld1 { v16.h }[7], [x3]
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x10, #704
    ld1 { v17.16b }, [x3]
    ext v18.16b, v0.16b, v0.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v0.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.2d, v21.2d, v18.2d
    ext v18.16b, v1.16b, v1.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v1.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.2d, v21.2d, v18.2d
    ext v18.16b, v2.16b, v2.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v2.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.2d, v21.2d, v18.2d
    ext v18.16b, v3.16b, v3.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v3.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.2d, v21.2d, v18.2d
    ext v18.16b, v4.16b, v4.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v4.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v4.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.2d, v21.2d, v18.2d
    ext v18.16b, v5.16b, v5.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v5.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v5.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.2d, v21.2d, v18.2d
    ext v18.16b, v6.16b, v6.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v6.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.2d, v21.2d, v18.2d
    ext v18.16b, v7.16b, v7.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v7.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v7.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.2d, v21.2d, v18.2d
    ext v18.16b, v16.16b, v16.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v16.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v16.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.2d, v21.2d, v18.2d
    add x3, x10, #720
    ld1 { v17.16b }, [x3]
    trn1 v21.4s, v0.4s, v0.4s
    trn2 v18.4s, v0.4s, v0.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.4s, v0.4s, v18.4s
    trn1 v21.4s, v1.4s, v1.4s
    trn2 v18.4s, v1.4s, v1.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.4s, v1.4s, v18.4s
    trn1 v21.4s, v2.4s, v2.4s
    trn2 v18.4s, v2.4s, v2.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.4s, v2.4s, v18.4s
    trn1 v21.4s, v3.4s, v3.4s
    trn2 v18.4s, v3.4s, v3.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.4s, v3.4s, v18.4s
    trn1 v21.4s, v4.4s, v4.4s
    trn2 v18.4s, v4.4s, v4.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.4s, v4.4s, v18.4s
    trn1 v21.4s, v5.4s, v5.4s
    trn2 v18.4s, v5.4s, v5.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.4s, v5.4s, v18.4s
    trn1 v21.4s, v6.4s, v6.4s
    trn2 v18.4s, v6.4s, v6.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.4s, v6.4s, v18.4s
    trn1 v21.4s, v7.4s, v7.4s
    trn2 v18.4s, v7.4s, v7.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.4s, v7.4s, v18.4s
    trn1 v21.4s, v16.4s, v16.4s
    trn2 v18.4s, v16.4s, v16.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.4s, v16.4s, v18.4s
    add x3, x10, #736
    ld1 { v17.16b }, [x3]
    trn1 v21.8h, v0.8h, v0.8h
    trn2 v18.8h, v0.8h, v0.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.8h, v0.8h, v18.8h
    trn1 v21.8h, v1.8h, v1.8h
    trn2 v18.8h, v1.8h, v1.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.8h, v1.8h, v18.8h
    trn1 v21.8h, v2.8h, v2.8h
    trn2 v18.8h, v2.8h, v2.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.8h, v2.8h, v18.8h
    trn1 v21.8h, v3.8h, v3.8h
    trn2 v18.8h, v3.8h, v3.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.8h, v3.8h, v18.8h
    trn1 v21.8h, v4.8h, v4.8h
    trn2 v18.8h, v4.8h, v4.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.8h, v4.8h, v18.8h
    trn1 v21.8h, v5.8h, v5.8h
    trn2 v18.8h, v5.8h, v5.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.8h, v5.8h, v18.8h
    trn1 v21.8h, v6.8h, v6.8h
    trn2 v18.8h, v6.8h, v6.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.8h, v6.8h, v18.8h
    trn1 v21.8h, v7.8h, v7.8h
    trn2 v18.8h, v7.8h, v7.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.8h, v7.8h, v18.8h
    trn1 v21.8h, v16.8h, v16.8h
    trn2 v18.8h, v16.8h, v16.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.8h, v16.8h, v18.8h
    add x3, x10, #752
    ld1 { v17.16b }, [x3]
    mul v19.8h, v3.8h, v17.8h
    sqdmulh v20.8h, v3.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v3.8h, v20.8h, v19.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add x3, x10, #768
    ld1 { v17.16b }, [x3]
    mul v19.8h, v6.8h, v17.8h
    sqdmulh v20.8h, v6.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v6.8h, v20.8h, v19.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v3.8h, v6.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v3.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v6.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v0.8h, v6.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v6.8h, v0.8h, v3.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add v3.8h, v17.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v6.8h, v6.8h, v18.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    add x3, x10, #752
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #768
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v4.8h, v7.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v1.8h, v7.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v7.8h, v1.8h, v4.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    orr v1.16b, v21.16b, v21.16b
    add v4.8h, v17.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v7.8h, v7.8h, v18.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #752
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #768
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v5.8h, v16.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v2.8h, v16.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v16.8h, v2.8h, v5.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v2.16b, v21.16b, v21.16b
    add v5.8h, v17.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    add x3, x10, #784
    ld1 { v17.16b }, [x3]
    mul v19.8h, v1.8h, v17.8h
    sqdmulh v20.8h, v1.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v1.8h, v20.8h, v19.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add x3, x10, #832
    ld1 { v17.16b }, [x3]
    mul v19.8h, v2.8h, v17.8h
    sqdmulh v20.8h, v2.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v2.8h, v20.8h, v19.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v1.8h, v2.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v1.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v2.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v0.8h, v2.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v2.8h, v0.8h, v1.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add v1.8h, v17.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v2.8h, v2.8h, v18.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    add x3, x10, #800
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #848
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v4.8h, v5.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v3.8h, v5.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v5.8h, v3.8h, v4.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    orr v3.16b, v21.16b, v21.16b
    add v4.8h, v17.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v5.8h, v5.8h, v18.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #816
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #864
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v7.8h, v16.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v6.8h, v16.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v16.8h, v6.8h, v7.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v6.16b, v21.16b, v21.16b
    add v7.8h, v17.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x0, #288
    st1 { v0.16b }, [x3]
    add x3, x0, #304
    st1 { v16.h }[0], [x3]
    add x3, x0, #306
    st1 { v1.16b }, [x3]
    add x3, x0, #322
    st1 { v16.h }[1], [x3]
    add x3, x0, #324
    st1 { v2.16b }, [x3]
    add x3, x0, #340
    st1 { v16.h }[2], [x3]
    add x3, x0, #342
    st1 { v3.16b }, [x3]
    add x3, x0, #358
    st1 { v16.h }[3], [x3]
    add x3, x0, #360
    st1 { v4.16b }, [x3]
    add x3, x0, #376
    st1 { v16.h }[4], [x3]
    add x3, x0, #378
    st1 { v5.16b }, [x3]
    add x3, x0, #394
    st1 { v16.h }[5], [x3]
    add x3, x0, #396
    st1 { v6.16b }, [x3]
    add x3, x0, #412
    st1 { v16.h }[6], [x3]
    add x3, x0, #414
    st1 { v7.16b }, [x3]
    add x3, x0, #430
    st1 { v16.h }[7], [x3]
    add x3, x0, #432
    ld1 { v0.16b }, [x3]
    add x3, x0, #448
    ld1 { v16.h }[0], [x3]
    add x3, x0, #450
    ld1 { v1.16b }, [x3]
    add x3, x0, #466
    ld1 { v16.h }[1], [x3]
    add x3, x0, #468
    ld1 { v2.16b }, [x3]
    add x3, x0, #484
    ld1 { v16.h }[2], [x3]
    add x3, x0, #486
    ld1 { v3.16b }, [x3]
    add x3, x0, #502
    ld1 { v16.h }[3], [x3]
    add x3, x0, #504
    ld1 { v4.16b }, [x3]
    add x3, x0, #520
    ld1 { v16.h }[4], [x3]
    add x3, x0, #522
    ld1 { v5.16b }, [x3]
    add x3, x0, #538
    ld1 { v16.h }[5], [x3]
    add x3, x0, #540
    ld1 { v6.16b }, [x3]
    add x3, x0, #556
    ld1 { v16.h }[6], [x3]
    add x3, x0, #558
    ld1 { v7.16b }, [x3]
    add x3, x0, #574
    ld1 { v16.h }[7], [x3]
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x10, #880
    ld1 { v17.16b }, [x3]
    ext v18.16b, v0.16b, v0.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v0.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.2d, v21.2d, v18.2d
    ext v18.16b, v1.16b, v1.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v1.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.2d, v21.2d, v18.2d
    ext v18.16b, v2.16b, v2.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v2.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.2d, v21.2d, v18.2d
    ext v18.16b, v3.16b, v3.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v3.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.2d, v21.2d, v18.2d
    ext v18.16b, v4.16b, v4.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v4.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v4.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.2d, v21.2d, v18.2d
    ext v18.16b, v5.16b, v5.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v5.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v5.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.2d, v21.2d, v18.2d
    ext v18.16b, v6.16b, v6.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v6.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.2d, v21.2d, v18.2d
    ext v18.16b, v7.16b, v7.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v7.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v7.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.2d, v21.2d, v18.2d
    ext v18.16b, v16.16b, v16.16b, #8
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v16.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v18.8h, v16.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.2d, v21.2d, v18.2d
    add x3, x10, #896
    ld1 { v17.16b }, [x3]
    trn1 v21.4s, v0.4s, v0.4s
    trn2 v18.4s, v0.4s, v0.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.4s, v0.4s, v18.4s
    trn1 v21.4s, v1.4s, v1.4s
    trn2 v18.4s, v1.4s, v1.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.4s, v1.4s, v18.4s
    trn1 v21.4s, v2.4s, v2.4s
    trn2 v18.4s, v2.4s, v2.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.4s, v2.4s, v18.4s
    trn1 v21.4s, v3.4s, v3.4s
    trn2 v18.4s, v3.4s, v3.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.4s, v3.4s, v18.4s
    trn1 v21.4s, v4.4s, v4.4s
    trn2 v18.4s, v4.4s, v4.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.4s, v4.4s, v18.4s
    trn1 v21.4s, v5.4s, v5.4s
    trn2 v18.4s, v5.4s, v5.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.4s, v5.4s, v18.4s
    trn1 v21.4s, v6.4s, v6.4s
    trn2 v18.4s, v6.4s, v6.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.4s, v6.4s, v18.4s
    trn1 v21.4s, v7.4s, v7.4s
    trn2 v18.4s, v7.4s, v7.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.4s, v7.4s, v18.4s
    trn1 v21.4s, v16.4s, v16.4s
    trn2 v18.4s, v16.4s, v16.4s
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.4s, v16.4s, v18.4s
    add x3, x10, #912
    ld1 { v17.16b }, [x3]
    trn1 v21.8h, v0.8h, v0.8h
    trn2 v18.8h, v0.8h, v0.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.8h, v0.8h, v18.8h
    trn1 v21.8h, v1.8h, v1.8h
    trn2 v18.8h, v1.8h, v1.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.8h, v1.8h, v18.8h
    trn1 v21.8h, v2.8h, v2.8h
    trn2 v18.8h, v2.8h, v2.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.8h, v2.8h, v18.8h
    trn1 v21.8h, v3.8h, v3.8h
    trn2 v18.8h, v3.8h, v3.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.8h, v3.8h, v18.8h
    trn1 v21.8h, v4.8h, v4.8h
    trn2 v18.8h, v4.8h, v4.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.8h, v4.8h, v18.8h
    trn1 v21.8h, v5.8h, v5.8h
    trn2 v18.8h, v5.8h, v5.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.8h, v5.8h, v18.8h
    trn1 v21.8h, v6.8h, v6.8h
    trn2 v18.8h, v6.8h, v6.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.8h, v6.8h, v18.8h
    trn1 v21.8h, v7.8h, v7.8h
    trn2 v18.8h, v7.8h, v7.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.8h, v7.8h, v18.8h
    trn1 v21.8h, v16.8h, v16.8h
    trn2 v18.8h, v16.8h, v16.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.8h, v16.8h, v18.8h
    add x3, x10, #928
    ld1 { v17.16b }, [x3]
    mul v19.8h, v3.8h, v17.8h
    sqdmulh v20.8h, v3.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v3.8h, v20.8h, v19.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add x3, x10, #944
    ld1 { v17.16b }, [x3]
    mul v19.8h, v6.8h, v17.8h
    sqdmulh v20.8h, v6.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v6.8h, v20.8h, v19.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v3.8h, v6.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v3.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v6.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v0.8h, v6.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v6.8h, v0.8h, v3.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add v3.8h, v17.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v6.8h, v6.8h, v18.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    add x3, x10, #928
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #944
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v4.8h, v7.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v1.8h, v7.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v7.8h, v1.8h, v4.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    orr v1.16b, v21.16b, v21.16b
    add v4.8h, v17.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v7.8h, v7.8h, v18.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #928
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #944
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v5.8h, v16.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v2.8h, v16.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v16.8h, v2.8h, v5.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v2.16b, v21.16b, v21.16b
    add v5.8h, v17.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    add x3, x10, #960
    ld1 { v17.16b }, [x3]
    mul v19.8h, v1.8h, v17.8h
    sqdmulh v20.8h, v1.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v1.8h, v20.8h, v19.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add x3, x10, #1008
    ld1 { v17.16b }, [x3]
    mul v19.8h, v2.8h, v17.8h
    sqdmulh v20.8h, v2.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v2.8h, v20.8h, v19.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v1.8h, v2.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v1.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v2.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v0.8h, v2.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v2.8h, v0.8h, v1.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add v1.8h, v17.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v2.8h, v2.8h, v18.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    add x3, x10, #976
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1024
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v4.8h, v5.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v3.8h, v5.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v5.8h, v3.8h, v4.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    orr v3.16b, v21.16b, v21.16b
    add v4.8h, v17.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v5.8h, v5.8h, v18.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #992
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #1040
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v7.8h, v16.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v17.8h, v6.8h, v16.8h
    sshr v19.8h, v17.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v17.8h, v17.8h, v19.8h
    sub v16.8h, v6.8h, v7.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v6.16b, v21.16b, v21.16b
    add v7.8h, v17.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x0, #432
    st1 { v0.16b }, [x3]
    add x3, x0, #448
    st1 { v16.h }[0], [x3]
    add x3, x0, #450
    st1 { v1.16b }, [x3]
    add x3, x0, #466
    st1 { v16.h }[1], [x3]
    add x3, x0, #468
    st1 { v2.16b }, [x3]
    add x3, x0, #484
    st1 { v16.h }[2], [x3]
    add x3, x0, #486
    st1 { v3.16b }, [x3]
    add x3, x0, #502
    st1 { v16.h }[3], [x3]
    add x3, x0, #504
    st1 { v4.16b }, [x3]
    add x3, x0, #520
    st1 { v16.h }[4], [x3]
    add x3, x0, #522
    st1 { v5.16b }, [x3]
    add x3, x0, #538
    st1 { v16.h }[5], [x3]
    add x3, x0, #540
    st1 { v6.16b }, [x3]
    add x3, x0, #556
    st1 { v16.h }[6], [x3]
    add x3, x0, #558
    st1 { v7.16b }, [x3]
    add x3, x0, #574
    st1 { v16.h }[7], [x3]
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    eor v21.16b, v21.16b, v21.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v24.16b, v24.16b, v24.16b
    mov x0, xzr
    mov x1, xzr
    mov x3, xzr
    mov x10, xzr
    ret
SELENE_FUNC_END(selene_ntt288_arm64)

SELENE_FUNC_START(selene_intt288_arm64)
    SELENE_ARM64_ADR(x10, selene_arm64_consts)
    add x3, x10, #192
    ld1 { v22.16b }, [x3]
    add x3, x10, #208
    ld1 { v23.16b }, [x3]
    ld1 { v0.16b }, [x1]
    add x3, x1, #16
    ld1 { v16.h }[0], [x3]
    add x3, x1, #18
    ld1 { v1.16b }, [x3]
    add x3, x1, #34
    ld1 { v16.h }[1], [x3]
    add x3, x1, #36
    ld1 { v2.16b }, [x3]
    add x3, x1, #52
    ld1 { v16.h }[2], [x3]
    add x3, x1, #54
    ld1 { v3.16b }, [x3]
    add x3, x1, #70
    ld1 { v16.h }[3], [x3]
    add x3, x1, #72
    ld1 { v4.16b }, [x3]
    add x3, x1, #88
    ld1 { v16.h }[4], [x3]
    add x3, x1, #90
    ld1 { v5.16b }, [x3]
    add x3, x1, #106
    ld1 { v16.h }[5], [x3]
    add x3, x1, #108
    ld1 { v6.16b }, [x3]
    add x3, x1, #124
    ld1 { v16.h }[6], [x3]
    add x3, x1, #126
    ld1 { v7.16b }, [x3]
    add x3, x1, #142
    ld1 { v16.h }[7], [x3]
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    sub v18.8h, v2.8h, v1.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v1.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v2.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add v1.8h, v1.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v2.8h, v0.8h, v2.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v2.8h, v2.8h, v18.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add x3, x10, #1088
    ld1 { v17.16b }, [x3]
    mul v19.8h, v1.8h, v17.8h
    sqdmulh v20.8h, v1.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v1.8h, v20.8h, v19.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add x3, x10, #1136
    ld1 { v17.16b }, [x3]
    mul v19.8h, v2.8h, v17.8h
    sqdmulh v20.8h, v2.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v2.8h, v20.8h, v19.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v5.8h, v4.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v4.8h, v3.8h, v4.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add v4.8h, v4.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v5.8h, v3.8h, v5.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v5.8h, v5.8h, v18.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    orr v3.16b, v21.16b, v21.16b
    add x3, x10, #1104
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1152
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v16.8h, v7.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v7.8h, v6.8h, v7.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add v7.8h, v7.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v16.8h, v6.8h, v16.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v6.16b, v21.16b, v21.16b
    add x3, x10, #1120
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #1168
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v6.8h, v3.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v3.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v6.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v3.8h, v0.8h, v3.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add v3.8h, v3.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v6.8h, v0.8h, v6.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v6.8h, v6.8h, v18.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add x3, x10, #1184
    ld1 { v17.16b }, [x3]
    mul v19.8h, v3.8h, v17.8h
    sqdmulh v20.8h, v3.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v3.8h, v20.8h, v19.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add x3, x10, #1200
    ld1 { v17.16b }, [x3]
    mul v19.8h, v6.8h, v17.8h
    sqdmulh v20.8h, v6.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v6.8h, v20.8h, v19.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v7.8h, v4.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v4.8h, v1.8h, v4.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add v4.8h, v4.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v7.8h, v1.8h, v7.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v7.8h, v7.8h, v18.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    orr v1.16b, v21.16b, v21.16b
    add x3, x10, #1184
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1200
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v16.8h, v5.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v5.8h, v2.8h, v5.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add v5.8h, v5.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v16.8h, v2.8h, v16.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v2.16b, v21.16b, v21.16b
    add x3, x10, #1184
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #1200
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    add x3, x10, #1216
    ld1 { v17.16b }, [x3]
    trn1 v21.8h, v0.8h, v0.8h
    trn2 v18.8h, v0.8h, v0.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    shl v19.8h, v0.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    ushr v0.8h, v0.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.8h, v0.8h, v18.8h
    trn1 v21.8h, v1.8h, v1.8h
    trn2 v18.8h, v1.8h, v1.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    shl v19.8h, v1.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    ushr v1.8h, v1.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.8h, v1.8h, v18.8h
    trn1 v21.8h, v2.8h, v2.8h
    trn2 v18.8h, v2.8h, v2.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    shl v19.8h, v2.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    ushr v2.8h, v2.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.8h, v2.8h, v18.8h
    trn1 v21.8h, v3.8h, v3.8h
    trn2 v18.8h, v3.8h, v3.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    shl v19.8h, v3.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    ushr v3.8h, v3.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.8h, v3.8h, v18.8h
    trn1 v21.8h, v4.8h, v4.8h
    trn2 v18.8h, v4.8h, v4.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    shl v19.8h, v4.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    ushr v4.8h, v4.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.8h, v4.8h, v18.8h
    trn1 v21.8h, v5.8h, v5.8h
    trn2 v18.8h, v5.8h, v5.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    shl v19.8h, v5.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    ushr v5.8h, v5.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.8h, v5.8h, v18.8h
    trn1 v21.8h, v6.8h, v6.8h
    trn2 v18.8h, v6.8h, v6.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    shl v19.8h, v6.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    ushr v6.8h, v6.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.8h, v6.8h, v18.8h
    trn1 v21.8h, v7.8h, v7.8h
    trn2 v18.8h, v7.8h, v7.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    shl v19.8h, v7.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    ushr v7.8h, v7.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.8h, v7.8h, v18.8h
    trn1 v21.8h, v16.8h, v16.8h
    trn2 v18.8h, v16.8h, v16.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    shl v19.8h, v16.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    ushr v16.8h, v16.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.8h, v16.8h, v18.8h
    add x3, x10, #1232
    ld1 { v17.16b }, [x3]
    trn1 v21.4s, v0.4s, v0.4s
    trn2 v18.4s, v0.4s, v0.4s
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    shl v19.8h, v0.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    ushr v0.8h, v0.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.4s, v0.4s, v18.4s
    trn1 v21.4s, v1.4s, v1.4s
    trn2 v18.4s, v1.4s, v1.4s
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    shl v19.8h, v1.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    ushr v1.8h, v1.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.4s, v1.4s, v18.4s
    trn1 v21.4s, v2.4s, v2.4s
    trn2 v18.4s, v2.4s, v2.4s
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    shl v19.8h, v2.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    ushr v2.8h, v2.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.4s, v2.4s, v18.4s
    trn1 v21.4s, v3.4s, v3.4s
    trn2 v18.4s, v3.4s, v3.4s
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    shl v19.8h, v3.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    ushr v3.8h, v3.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.4s, v3.4s, v18.4s
    trn1 v21.4s, v4.4s, v4.4s
    trn2 v18.4s, v4.4s, v4.4s
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    shl v19.8h, v4.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    ushr v4.8h, v4.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.4s, v4.4s, v18.4s
    trn1 v21.4s, v5.4s, v5.4s
    trn2 v18.4s, v5.4s, v5.4s
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    shl v19.8h, v5.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    ushr v5.8h, v5.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.4s, v5.4s, v18.4s
    trn1 v21.4s, v6.4s, v6.4s
    trn2 v18.4s, v6.4s, v6.4s
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    shl v19.8h, v6.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    ushr v6.8h, v6.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.4s, v6.4s, v18.4s
    trn1 v21.4s, v7.4s, v7.4s
    trn2 v18.4s, v7.4s, v7.4s
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    shl v19.8h, v7.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    ushr v7.8h, v7.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.4s, v7.4s, v18.4s
    trn1 v21.4s, v16.4s, v16.4s
    trn2 v18.4s, v16.4s, v16.4s
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    shl v19.8h, v16.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    ushr v16.8h, v16.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.4s, v16.4s, v18.4s
    add x3, x10, #1248
    ld1 { v17.16b }, [x3]
    ext v18.16b, v0.16b, v0.16b, #8
    add v21.8h, v0.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v0.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.2d, v21.2d, v18.2d
    ext v18.16b, v1.16b, v1.16b, #8
    add v21.8h, v1.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v1.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.2d, v21.2d, v18.2d
    ext v18.16b, v2.16b, v2.16b, #8
    add v21.8h, v2.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v2.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.2d, v21.2d, v18.2d
    ext v18.16b, v3.16b, v3.16b, #8
    add v21.8h, v3.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v3.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.2d, v21.2d, v18.2d
    ext v18.16b, v4.16b, v4.16b, #8
    add v21.8h, v4.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v4.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.2d, v21.2d, v18.2d
    ext v18.16b, v5.16b, v5.16b, #8
    add v21.8h, v5.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v5.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.2d, v21.2d, v18.2d
    ext v18.16b, v6.16b, v6.16b, #8
    add v21.8h, v6.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v6.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.2d, v21.2d, v18.2d
    ext v18.16b, v7.16b, v7.16b, #8
    add v21.8h, v7.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v7.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.2d, v21.2d, v18.2d
    ext v18.16b, v16.16b, v16.16b, #8
    add v21.8h, v16.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v16.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.2d, v21.2d, v18.2d
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    st1 { v0.16b }, [x0]
    add x3, x0, #16
    st1 { v16.h }[0], [x3]
    add x3, x0, #18
    st1 { v1.16b }, [x3]
    add x3, x0, #34
    st1 { v16.h }[1], [x3]
    add x3, x0, #36
    st1 { v2.16b }, [x3]
    add x3, x0, #52
    st1 { v16.h }[2], [x3]
    add x3, x0, #54
    st1 { v3.16b }, [x3]
    add x3, x0, #70
    st1 { v16.h }[3], [x3]
    add x3, x0, #72
    st1 { v4.16b }, [x3]
    add x3, x0, #88
    st1 { v16.h }[4], [x3]
    add x3, x0, #90
    st1 { v5.16b }, [x3]
    add x3, x0, #106
    st1 { v16.h }[5], [x3]
    add x3, x0, #108
    st1 { v6.16b }, [x3]
    add x3, x0, #124
    st1 { v16.h }[6], [x3]
    add x3, x0, #126
    st1 { v7.16b }, [x3]
    add x3, x0, #142
    st1 { v16.h }[7], [x3]
    add x3, x1, #144
    ld1 { v0.16b }, [x3]
    add x3, x1, #160
    ld1 { v16.h }[0], [x3]
    add x3, x1, #162
    ld1 { v1.16b }, [x3]
    add x3, x1, #178
    ld1 { v16.h }[1], [x3]
    add x3, x1, #180
    ld1 { v2.16b }, [x3]
    add x3, x1, #196
    ld1 { v16.h }[2], [x3]
    add x3, x1, #198
    ld1 { v3.16b }, [x3]
    add x3, x1, #214
    ld1 { v16.h }[3], [x3]
    add x3, x1, #216
    ld1 { v4.16b }, [x3]
    add x3, x1, #232
    ld1 { v16.h }[4], [x3]
    add x3, x1, #234
    ld1 { v5.16b }, [x3]
    add x3, x1, #250
    ld1 { v16.h }[5], [x3]
    add x3, x1, #252
    ld1 { v6.16b }, [x3]
    add x3, x1, #268
    ld1 { v16.h }[6], [x3]
    add x3, x1, #270
    ld1 { v7.16b }, [x3]
    add x3, x1, #286
    ld1 { v16.h }[7], [x3]
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    sub v18.8h, v2.8h, v1.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v1.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v2.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add v1.8h, v1.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v2.8h, v0.8h, v2.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v2.8h, v2.8h, v18.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add x3, x10, #1264
    ld1 { v17.16b }, [x3]
    mul v19.8h, v1.8h, v17.8h
    sqdmulh v20.8h, v1.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v1.8h, v20.8h, v19.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add x3, x10, #1312
    ld1 { v17.16b }, [x3]
    mul v19.8h, v2.8h, v17.8h
    sqdmulh v20.8h, v2.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v2.8h, v20.8h, v19.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v5.8h, v4.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v4.8h, v3.8h, v4.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add v4.8h, v4.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v5.8h, v3.8h, v5.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v5.8h, v5.8h, v18.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    orr v3.16b, v21.16b, v21.16b
    add x3, x10, #1280
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1328
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v16.8h, v7.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v7.8h, v6.8h, v7.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add v7.8h, v7.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v16.8h, v6.8h, v16.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v6.16b, v21.16b, v21.16b
    add x3, x10, #1296
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #1344
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v6.8h, v3.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v3.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v6.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v3.8h, v0.8h, v3.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add v3.8h, v3.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v6.8h, v0.8h, v6.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v6.8h, v6.8h, v18.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add x3, x10, #1360
    ld1 { v17.16b }, [x3]
    mul v19.8h, v3.8h, v17.8h
    sqdmulh v20.8h, v3.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v3.8h, v20.8h, v19.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add x3, x10, #1376
    ld1 { v17.16b }, [x3]
    mul v19.8h, v6.8h, v17.8h
    sqdmulh v20.8h, v6.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v6.8h, v20.8h, v19.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v7.8h, v4.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v4.8h, v1.8h, v4.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add v4.8h, v4.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v7.8h, v1.8h, v7.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v7.8h, v7.8h, v18.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    orr v1.16b, v21.16b, v21.16b
    add x3, x10, #1360
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1376
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v16.8h, v5.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v5.8h, v2.8h, v5.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add v5.8h, v5.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v16.8h, v2.8h, v16.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v2.16b, v21.16b, v21.16b
    add x3, x10, #1360
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #1376
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    add x3, x10, #1392
    ld1 { v17.16b }, [x3]
    trn1 v21.8h, v0.8h, v0.8h
    trn2 v18.8h, v0.8h, v0.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    shl v19.8h, v0.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    ushr v0.8h, v0.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.8h, v0.8h, v18.8h
    trn1 v21.8h, v1.8h, v1.8h
    trn2 v18.8h, v1.8h, v1.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    shl v19.8h, v1.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    ushr v1.8h, v1.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.8h, v1.8h, v18.8h
    trn1 v21.8h, v2.8h, v2.8h
    trn2 v18.8h, v2.8h, v2.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    shl v19.8h, v2.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    ushr v2.8h, v2.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.8h, v2.8h, v18.8h
    trn1 v21.8h, v3.8h, v3.8h
    trn2 v18.8h, v3.8h, v3.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    shl v19.8h, v3.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    ushr v3.8h, v3.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.8h, v3.8h, v18.8h
    trn1 v21.8h, v4.8h, v4.8h
    trn2 v18.8h, v4.8h, v4.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    shl v19.8h, v4.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    ushr v4.8h, v4.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.8h, v4.8h, v18.8h
    trn1 v21.8h, v5.8h, v5.8h
    trn2 v18.8h, v5.8h, v5.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    shl v19.8h, v5.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    ushr v5.8h, v5.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.8h, v5.8h, v18.8h
    trn1 v21.8h, v6.8h, v6.8h
    trn2 v18.8h, v6.8h, v6.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    shl v19.8h, v6.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    ushr v6.8h, v6.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.8h, v6.8h, v18.8h
    trn1 v21.8h, v7.8h, v7.8h
    trn2 v18.8h, v7.8h, v7.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    shl v19.8h, v7.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    ushr v7.8h, v7.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.8h, v7.8h, v18.8h
    trn1 v21.8h, v16.8h, v16.8h
    trn2 v18.8h, v16.8h, v16.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    shl v19.8h, v16.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    ushr v16.8h, v16.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.8h, v16.8h, v18.8h
    add x3, x10, #1408
    ld1 { v17.16b }, [x3]
    trn1 v21.4s, v0.4s, v0.4s
    trn2 v18.4s, v0.4s, v0.4s
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    shl v19.8h, v0.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    ushr v0.8h, v0.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.4s, v0.4s, v18.4s
    trn1 v21.4s, v1.4s, v1.4s
    trn2 v18.4s, v1.4s, v1.4s
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    shl v19.8h, v1.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    ushr v1.8h, v1.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.4s, v1.4s, v18.4s
    trn1 v21.4s, v2.4s, v2.4s
    trn2 v18.4s, v2.4s, v2.4s
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    shl v19.8h, v2.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    ushr v2.8h, v2.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.4s, v2.4s, v18.4s
    trn1 v21.4s, v3.4s, v3.4s
    trn2 v18.4s, v3.4s, v3.4s
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    shl v19.8h, v3.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    ushr v3.8h, v3.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.4s, v3.4s, v18.4s
    trn1 v21.4s, v4.4s, v4.4s
    trn2 v18.4s, v4.4s, v4.4s
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    shl v19.8h, v4.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    ushr v4.8h, v4.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.4s, v4.4s, v18.4s
    trn1 v21.4s, v5.4s, v5.4s
    trn2 v18.4s, v5.4s, v5.4s
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    shl v19.8h, v5.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    ushr v5.8h, v5.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.4s, v5.4s, v18.4s
    trn1 v21.4s, v6.4s, v6.4s
    trn2 v18.4s, v6.4s, v6.4s
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    shl v19.8h, v6.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    ushr v6.8h, v6.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.4s, v6.4s, v18.4s
    trn1 v21.4s, v7.4s, v7.4s
    trn2 v18.4s, v7.4s, v7.4s
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    shl v19.8h, v7.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    ushr v7.8h, v7.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.4s, v7.4s, v18.4s
    trn1 v21.4s, v16.4s, v16.4s
    trn2 v18.4s, v16.4s, v16.4s
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    shl v19.8h, v16.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    ushr v16.8h, v16.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.4s, v16.4s, v18.4s
    add x3, x10, #1424
    ld1 { v17.16b }, [x3]
    ext v18.16b, v0.16b, v0.16b, #8
    add v21.8h, v0.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v0.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.2d, v21.2d, v18.2d
    ext v18.16b, v1.16b, v1.16b, #8
    add v21.8h, v1.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v1.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.2d, v21.2d, v18.2d
    ext v18.16b, v2.16b, v2.16b, #8
    add v21.8h, v2.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v2.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.2d, v21.2d, v18.2d
    ext v18.16b, v3.16b, v3.16b, #8
    add v21.8h, v3.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v3.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.2d, v21.2d, v18.2d
    ext v18.16b, v4.16b, v4.16b, #8
    add v21.8h, v4.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v4.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.2d, v21.2d, v18.2d
    ext v18.16b, v5.16b, v5.16b, #8
    add v21.8h, v5.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v5.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.2d, v21.2d, v18.2d
    ext v18.16b, v6.16b, v6.16b, #8
    add v21.8h, v6.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v6.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.2d, v21.2d, v18.2d
    ext v18.16b, v7.16b, v7.16b, #8
    add v21.8h, v7.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v7.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.2d, v21.2d, v18.2d
    ext v18.16b, v16.16b, v16.16b, #8
    add v21.8h, v16.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v16.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.2d, v21.2d, v18.2d
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x0, #144
    st1 { v0.16b }, [x3]
    add x3, x0, #160
    st1 { v16.h }[0], [x3]
    add x3, x0, #162
    st1 { v1.16b }, [x3]
    add x3, x0, #178
    st1 { v16.h }[1], [x3]
    add x3, x0, #180
    st1 { v2.16b }, [x3]
    add x3, x0, #196
    st1 { v16.h }[2], [x3]
    add x3, x0, #198
    st1 { v3.16b }, [x3]
    add x3, x0, #214
    st1 { v16.h }[3], [x3]
    add x3, x0, #216
    st1 { v4.16b }, [x3]
    add x3, x0, #232
    st1 { v16.h }[4], [x3]
    add x3, x0, #234
    st1 { v5.16b }, [x3]
    add x3, x0, #250
    st1 { v16.h }[5], [x3]
    add x3, x0, #252
    st1 { v6.16b }, [x3]
    add x3, x0, #268
    st1 { v16.h }[6], [x3]
    add x3, x0, #270
    st1 { v7.16b }, [x3]
    add x3, x0, #286
    st1 { v16.h }[7], [x3]
    add x3, x10, #1056
    ld1 { v24.16b }, [x3]
    ld1 { v0.16b }, [x0]
    add x3, x0, #144
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    st1 { v2.16b }, [x0]
    add x3, x0, #144
    st1 { v1.16b }, [x3]
    add x3, x0, #16
    ld1 { v0.16b }, [x3]
    add x3, x0, #160
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #16
    st1 { v2.16b }, [x3]
    add x3, x0, #160
    st1 { v1.16b }, [x3]
    add x3, x0, #32
    ld1 { v0.16b }, [x3]
    add x3, x0, #176
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #32
    st1 { v2.16b }, [x3]
    add x3, x0, #176
    st1 { v1.16b }, [x3]
    add x3, x0, #48
    ld1 { v0.16b }, [x3]
    add x3, x0, #192
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #48
    st1 { v2.16b }, [x3]
    add x3, x0, #192
    st1 { v1.16b }, [x3]
    add x3, x0, #64
    ld1 { v0.16b }, [x3]
    add x3, x0, #208
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #64
    st1 { v2.16b }, [x3]
    add x3, x0, #208
    st1 { v1.16b }, [x3]
    add x3, x0, #80
    ld1 { v0.16b }, [x3]
    add x3, x0, #224
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #80
    st1 { v2.16b }, [x3]
    add x3, x0, #224
    st1 { v1.16b }, [x3]
    add x3, x0, #96
    ld1 { v0.16b }, [x3]
    add x3, x0, #240
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #96
    st1 { v2.16b }, [x3]
    add x3, x0, #240
    st1 { v1.16b }, [x3]
    add x3, x0, #112
    ld1 { v0.16b }, [x3]
    add x3, x0, #256
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #112
    st1 { v2.16b }, [x3]
    add x3, x0, #256
    st1 { v1.16b }, [x3]
    add x3, x0, #128
    ld1 { v0.16b }, [x3]
    add x3, x0, #272
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #128
    st1 { v2.16b }, [x3]
    add x3, x0, #272
    st1 { v1.16b }, [x3]
    add x3, x1, #288
    ld1 { v0.16b }, [x3]
    add x3, x1, #304
    ld1 { v16.h }[0], [x3]
    add x3, x1, #306
    ld1 { v1.16b }, [x3]
    add x3, x1, #322
    ld1 { v16.h }[1], [x3]
    add x3, x1, #324
    ld1 { v2.16b }, [x3]
    add x3, x1, #340
    ld1 { v16.h }[2], [x3]
    add x3, x1, #342
    ld1 { v3.16b }, [x3]
    add x3, x1, #358
    ld1 { v16.h }[3], [x3]
    add x3, x1, #360
    ld1 { v4.16b }, [x3]
    add x3, x1, #376
    ld1 { v16.h }[4], [x3]
    add x3, x1, #378
    ld1 { v5.16b }, [x3]
    add x3, x1, #394
    ld1 { v16.h }[5], [x3]
    add x3, x1, #396
    ld1 { v6.16b }, [x3]
    add x3, x1, #412
    ld1 { v16.h }[6], [x3]
    add x3, x1, #414
    ld1 { v7.16b }, [x3]
    add x3, x1, #430
    ld1 { v16.h }[7], [x3]
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    sub v18.8h, v2.8h, v1.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v1.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v2.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add v1.8h, v1.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v2.8h, v0.8h, v2.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v2.8h, v2.8h, v18.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add x3, x10, #1440
    ld1 { v17.16b }, [x3]
    mul v19.8h, v1.8h, v17.8h
    sqdmulh v20.8h, v1.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v1.8h, v20.8h, v19.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add x3, x10, #1488
    ld1 { v17.16b }, [x3]
    mul v19.8h, v2.8h, v17.8h
    sqdmulh v20.8h, v2.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v2.8h, v20.8h, v19.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v5.8h, v4.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v4.8h, v3.8h, v4.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add v4.8h, v4.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v5.8h, v3.8h, v5.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v5.8h, v5.8h, v18.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    orr v3.16b, v21.16b, v21.16b
    add x3, x10, #1456
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1504
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v16.8h, v7.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v7.8h, v6.8h, v7.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add v7.8h, v7.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v16.8h, v6.8h, v16.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v6.16b, v21.16b, v21.16b
    add x3, x10, #1472
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #1520
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v6.8h, v3.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v3.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v6.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v3.8h, v0.8h, v3.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add v3.8h, v3.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v6.8h, v0.8h, v6.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v6.8h, v6.8h, v18.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add x3, x10, #1536
    ld1 { v17.16b }, [x3]
    mul v19.8h, v3.8h, v17.8h
    sqdmulh v20.8h, v3.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v3.8h, v20.8h, v19.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add x3, x10, #1552
    ld1 { v17.16b }, [x3]
    mul v19.8h, v6.8h, v17.8h
    sqdmulh v20.8h, v6.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v6.8h, v20.8h, v19.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v7.8h, v4.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v4.8h, v1.8h, v4.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add v4.8h, v4.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v7.8h, v1.8h, v7.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v7.8h, v7.8h, v18.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    orr v1.16b, v21.16b, v21.16b
    add x3, x10, #1536
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1552
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v16.8h, v5.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v5.8h, v2.8h, v5.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add v5.8h, v5.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v16.8h, v2.8h, v16.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v2.16b, v21.16b, v21.16b
    add x3, x10, #1536
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #1552
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    add x3, x10, #1568
    ld1 { v17.16b }, [x3]
    trn1 v21.8h, v0.8h, v0.8h
    trn2 v18.8h, v0.8h, v0.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    shl v19.8h, v0.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    ushr v0.8h, v0.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.8h, v0.8h, v18.8h
    trn1 v21.8h, v1.8h, v1.8h
    trn2 v18.8h, v1.8h, v1.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    shl v19.8h, v1.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    ushr v1.8h, v1.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.8h, v1.8h, v18.8h
    trn1 v21.8h, v2.8h, v2.8h
    trn2 v18.8h, v2.8h, v2.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    shl v19.8h, v2.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    ushr v2.8h, v2.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.8h, v2.8h, v18.8h
    trn1 v21.8h, v3.8h, v3.8h
    trn2 v18.8h, v3.8h, v3.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    shl v19.8h, v3.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    ushr v3.8h, v3.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.8h, v3.8h, v18.8h
    trn1 v21.8h, v4.8h, v4.8h
    trn2 v18.8h, v4.8h, v4.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    shl v19.8h, v4.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    ushr v4.8h, v4.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.8h, v4.8h, v18.8h
    trn1 v21.8h, v5.8h, v5.8h
    trn2 v18.8h, v5.8h, v5.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    shl v19.8h, v5.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    ushr v5.8h, v5.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.8h, v5.8h, v18.8h
    trn1 v21.8h, v6.8h, v6.8h
    trn2 v18.8h, v6.8h, v6.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    shl v19.8h, v6.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    ushr v6.8h, v6.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.8h, v6.8h, v18.8h
    trn1 v21.8h, v7.8h, v7.8h
    trn2 v18.8h, v7.8h, v7.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    shl v19.8h, v7.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    ushr v7.8h, v7.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.8h, v7.8h, v18.8h
    trn1 v21.8h, v16.8h, v16.8h
    trn2 v18.8h, v16.8h, v16.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    shl v19.8h, v16.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    ushr v16.8h, v16.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.8h, v16.8h, v18.8h
    add x3, x10, #1584
    ld1 { v17.16b }, [x3]
    trn1 v21.4s, v0.4s, v0.4s
    trn2 v18.4s, v0.4s, v0.4s
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    shl v19.8h, v0.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    ushr v0.8h, v0.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.4s, v0.4s, v18.4s
    trn1 v21.4s, v1.4s, v1.4s
    trn2 v18.4s, v1.4s, v1.4s
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    shl v19.8h, v1.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    ushr v1.8h, v1.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.4s, v1.4s, v18.4s
    trn1 v21.4s, v2.4s, v2.4s
    trn2 v18.4s, v2.4s, v2.4s
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    shl v19.8h, v2.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    ushr v2.8h, v2.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.4s, v2.4s, v18.4s
    trn1 v21.4s, v3.4s, v3.4s
    trn2 v18.4s, v3.4s, v3.4s
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    shl v19.8h, v3.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    ushr v3.8h, v3.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.4s, v3.4s, v18.4s
    trn1 v21.4s, v4.4s, v4.4s
    trn2 v18.4s, v4.4s, v4.4s
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    shl v19.8h, v4.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    ushr v4.8h, v4.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.4s, v4.4s, v18.4s
    trn1 v21.4s, v5.4s, v5.4s
    trn2 v18.4s, v5.4s, v5.4s
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    shl v19.8h, v5.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    ushr v5.8h, v5.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.4s, v5.4s, v18.4s
    trn1 v21.4s, v6.4s, v6.4s
    trn2 v18.4s, v6.4s, v6.4s
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    shl v19.8h, v6.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    ushr v6.8h, v6.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.4s, v6.4s, v18.4s
    trn1 v21.4s, v7.4s, v7.4s
    trn2 v18.4s, v7.4s, v7.4s
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    shl v19.8h, v7.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    ushr v7.8h, v7.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.4s, v7.4s, v18.4s
    trn1 v21.4s, v16.4s, v16.4s
    trn2 v18.4s, v16.4s, v16.4s
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    shl v19.8h, v16.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    ushr v16.8h, v16.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.4s, v16.4s, v18.4s
    add x3, x10, #1600
    ld1 { v17.16b }, [x3]
    ext v18.16b, v0.16b, v0.16b, #8
    add v21.8h, v0.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v0.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.2d, v21.2d, v18.2d
    ext v18.16b, v1.16b, v1.16b, #8
    add v21.8h, v1.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v1.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.2d, v21.2d, v18.2d
    ext v18.16b, v2.16b, v2.16b, #8
    add v21.8h, v2.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v2.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.2d, v21.2d, v18.2d
    ext v18.16b, v3.16b, v3.16b, #8
    add v21.8h, v3.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v3.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.2d, v21.2d, v18.2d
    ext v18.16b, v4.16b, v4.16b, #8
    add v21.8h, v4.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v4.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.2d, v21.2d, v18.2d
    ext v18.16b, v5.16b, v5.16b, #8
    add v21.8h, v5.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v5.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.2d, v21.2d, v18.2d
    ext v18.16b, v6.16b, v6.16b, #8
    add v21.8h, v6.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v6.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.2d, v21.2d, v18.2d
    ext v18.16b, v7.16b, v7.16b, #8
    add v21.8h, v7.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v7.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.2d, v21.2d, v18.2d
    ext v18.16b, v16.16b, v16.16b, #8
    add v21.8h, v16.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v16.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.2d, v21.2d, v18.2d
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x0, #288
    st1 { v0.16b }, [x3]
    add x3, x0, #304
    st1 { v16.h }[0], [x3]
    add x3, x0, #306
    st1 { v1.16b }, [x3]
    add x3, x0, #322
    st1 { v16.h }[1], [x3]
    add x3, x0, #324
    st1 { v2.16b }, [x3]
    add x3, x0, #340
    st1 { v16.h }[2], [x3]
    add x3, x0, #342
    st1 { v3.16b }, [x3]
    add x3, x0, #358
    st1 { v16.h }[3], [x3]
    add x3, x0, #360
    st1 { v4.16b }, [x3]
    add x3, x0, #376
    st1 { v16.h }[4], [x3]
    add x3, x0, #378
    st1 { v5.16b }, [x3]
    add x3, x0, #394
    st1 { v16.h }[5], [x3]
    add x3, x0, #396
    st1 { v6.16b }, [x3]
    add x3, x0, #412
    st1 { v16.h }[6], [x3]
    add x3, x0, #414
    st1 { v7.16b }, [x3]
    add x3, x0, #430
    st1 { v16.h }[7], [x3]
    add x3, x1, #432
    ld1 { v0.16b }, [x3]
    add x3, x1, #448
    ld1 { v16.h }[0], [x3]
    add x3, x1, #450
    ld1 { v1.16b }, [x3]
    add x3, x1, #466
    ld1 { v16.h }[1], [x3]
    add x3, x1, #468
    ld1 { v2.16b }, [x3]
    add x3, x1, #484
    ld1 { v16.h }[2], [x3]
    add x3, x1, #486
    ld1 { v3.16b }, [x3]
    add x3, x1, #502
    ld1 { v16.h }[3], [x3]
    add x3, x1, #504
    ld1 { v4.16b }, [x3]
    add x3, x1, #520
    ld1 { v16.h }[4], [x3]
    add x3, x1, #522
    ld1 { v5.16b }, [x3]
    add x3, x1, #538
    ld1 { v16.h }[5], [x3]
    add x3, x1, #540
    ld1 { v6.16b }, [x3]
    add x3, x1, #556
    ld1 { v16.h }[6], [x3]
    add x3, x1, #558
    ld1 { v7.16b }, [x3]
    add x3, x1, #574
    ld1 { v16.h }[7], [x3]
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    sub v18.8h, v2.8h, v1.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v1.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v2.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v1.8h, v0.8h, v1.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add v1.8h, v1.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    sub v2.8h, v0.8h, v2.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v2.8h, v2.8h, v18.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add x3, x10, #1616
    ld1 { v17.16b }, [x3]
    mul v19.8h, v1.8h, v17.8h
    sqdmulh v20.8h, v1.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v1.8h, v20.8h, v19.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    add x3, x10, #1664
    ld1 { v17.16b }, [x3]
    mul v19.8h, v2.8h, v17.8h
    sqdmulh v20.8h, v2.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v2.8h, v20.8h, v19.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    sub v18.8h, v5.8h, v4.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v3.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v4.8h, v3.8h, v4.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add v4.8h, v4.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v5.8h, v3.8h, v5.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v5.8h, v5.8h, v18.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    orr v3.16b, v21.16b, v21.16b
    add x3, x10, #1632
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1680
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v18.8h, v16.8h, v7.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v6.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v7.8h, v6.8h, v7.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add v7.8h, v7.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v16.8h, v6.8h, v16.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v6.16b, v21.16b, v21.16b
    add x3, x10, #1648
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    add x3, x10, #1696
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v18.8h, v6.8h, v3.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v0.8h, v3.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v6.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v3.8h, v0.8h, v3.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add v3.8h, v3.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    sub v6.8h, v0.8h, v6.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v6.8h, v6.8h, v18.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    orr v0.16b, v21.16b, v21.16b
    add x3, x10, #1712
    ld1 { v17.16b }, [x3]
    mul v19.8h, v3.8h, v17.8h
    sqdmulh v20.8h, v3.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v3.8h, v20.8h, v19.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    add x3, x10, #1728
    ld1 { v17.16b }, [x3]
    mul v19.8h, v6.8h, v17.8h
    sqdmulh v20.8h, v6.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v6.8h, v20.8h, v19.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    sub v18.8h, v7.8h, v4.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v1.8h, v4.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v7.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v4.8h, v1.8h, v4.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add v4.8h, v4.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    sub v7.8h, v1.8h, v7.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v7.8h, v7.8h, v18.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    orr v1.16b, v21.16b, v21.16b
    add x3, x10, #1712
    ld1 { v17.16b }, [x3]
    mul v19.8h, v4.8h, v17.8h
    sqdmulh v20.8h, v4.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v4.8h, v20.8h, v19.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    add x3, x10, #1728
    ld1 { v17.16b }, [x3]
    mul v19.8h, v7.8h, v17.8h
    sqdmulh v20.8h, v7.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v7.8h, v20.8h, v19.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    sub v18.8h, v16.8h, v5.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add x3, x10, #272
    ld1 { v17.16b }, [x3]
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    add v21.8h, v2.8h, v5.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add v21.8h, v21.8h, v16.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    add x3, x10, #288
    ld1 { v17.16b }, [x3]
    mul v19.8h, v21.8h, v17.8h
    sqdmulh v20.8h, v21.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v21.8h, v20.8h, v19.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    sub v5.8h, v2.8h, v5.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add v5.8h, v5.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    sub v16.8h, v2.8h, v16.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    sub v16.8h, v16.8h, v18.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    orr v2.16b, v21.16b, v21.16b
    add x3, x10, #1712
    ld1 { v17.16b }, [x3]
    mul v19.8h, v5.8h, v17.8h
    sqdmulh v20.8h, v5.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v5.8h, v20.8h, v19.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    add x3, x10, #1728
    ld1 { v17.16b }, [x3]
    mul v19.8h, v16.8h, v17.8h
    sqdmulh v20.8h, v16.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v16.8h, v20.8h, v19.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    add x3, x10, #1744
    ld1 { v17.16b }, [x3]
    trn1 v21.8h, v0.8h, v0.8h
    trn2 v18.8h, v0.8h, v0.8h
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    shl v19.8h, v0.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    ushr v0.8h, v0.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.8h, v0.8h, v18.8h
    trn1 v21.8h, v1.8h, v1.8h
    trn2 v18.8h, v1.8h, v1.8h
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    shl v19.8h, v1.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    ushr v1.8h, v1.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.8h, v1.8h, v18.8h
    trn1 v21.8h, v2.8h, v2.8h
    trn2 v18.8h, v2.8h, v2.8h
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    shl v19.8h, v2.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    ushr v2.8h, v2.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.8h, v2.8h, v18.8h
    trn1 v21.8h, v3.8h, v3.8h
    trn2 v18.8h, v3.8h, v3.8h
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    shl v19.8h, v3.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    ushr v3.8h, v3.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.8h, v3.8h, v18.8h
    trn1 v21.8h, v4.8h, v4.8h
    trn2 v18.8h, v4.8h, v4.8h
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    shl v19.8h, v4.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    ushr v4.8h, v4.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.8h, v4.8h, v18.8h
    trn1 v21.8h, v5.8h, v5.8h
    trn2 v18.8h, v5.8h, v5.8h
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    shl v19.8h, v5.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    ushr v5.8h, v5.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.8h, v5.8h, v18.8h
    trn1 v21.8h, v6.8h, v6.8h
    trn2 v18.8h, v6.8h, v6.8h
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    shl v19.8h, v6.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    ushr v6.8h, v6.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.8h, v6.8h, v18.8h
    trn1 v21.8h, v7.8h, v7.8h
    trn2 v18.8h, v7.8h, v7.8h
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    shl v19.8h, v7.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    ushr v7.8h, v7.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.8h, v7.8h, v18.8h
    trn1 v21.8h, v16.8h, v16.8h
    trn2 v18.8h, v16.8h, v16.8h
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    shl v19.8h, v16.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    ushr v16.8h, v16.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.8h, v16.8h, v18.8h
    add x3, x10, #1760
    ld1 { v17.16b }, [x3]
    trn1 v21.4s, v0.4s, v0.4s
    trn2 v18.4s, v0.4s, v0.4s
    add v0.8h, v21.8h, v18.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v19.8h, v0.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    shl v19.8h, v0.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v0.8h, v0.8h, v19.8h
    ushr v0.8h, v0.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.4s, v0.4s, v18.4s
    trn1 v21.4s, v1.4s, v1.4s
    trn2 v18.4s, v1.4s, v1.4s
    add v1.8h, v21.8h, v18.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v19.8h, v1.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    shl v19.8h, v1.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v1.8h, v1.8h, v19.8h
    ushr v1.8h, v1.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.4s, v1.4s, v18.4s
    trn1 v21.4s, v2.4s, v2.4s
    trn2 v18.4s, v2.4s, v2.4s
    add v2.8h, v21.8h, v18.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v19.8h, v2.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    shl v19.8h, v2.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v2.8h, v2.8h, v19.8h
    ushr v2.8h, v2.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.4s, v2.4s, v18.4s
    trn1 v21.4s, v3.4s, v3.4s
    trn2 v18.4s, v3.4s, v3.4s
    add v3.8h, v21.8h, v18.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v19.8h, v3.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    shl v19.8h, v3.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v3.8h, v3.8h, v19.8h
    ushr v3.8h, v3.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.4s, v3.4s, v18.4s
    trn1 v21.4s, v4.4s, v4.4s
    trn2 v18.4s, v4.4s, v4.4s
    add v4.8h, v21.8h, v18.8h
    sub v4.8h, v4.8h, v22.8h
    sshr v19.8h, v4.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    shl v19.8h, v4.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v4.8h, v4.8h, v19.8h
    ushr v4.8h, v4.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.4s, v4.4s, v18.4s
    trn1 v21.4s, v5.4s, v5.4s
    trn2 v18.4s, v5.4s, v5.4s
    add v5.8h, v21.8h, v18.8h
    sub v5.8h, v5.8h, v22.8h
    sshr v19.8h, v5.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    shl v19.8h, v5.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v5.8h, v5.8h, v19.8h
    ushr v5.8h, v5.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.4s, v5.4s, v18.4s
    trn1 v21.4s, v6.4s, v6.4s
    trn2 v18.4s, v6.4s, v6.4s
    add v6.8h, v21.8h, v18.8h
    sub v6.8h, v6.8h, v22.8h
    sshr v19.8h, v6.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    shl v19.8h, v6.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v6.8h, v6.8h, v19.8h
    ushr v6.8h, v6.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.4s, v6.4s, v18.4s
    trn1 v21.4s, v7.4s, v7.4s
    trn2 v18.4s, v7.4s, v7.4s
    add v7.8h, v21.8h, v18.8h
    sub v7.8h, v7.8h, v22.8h
    sshr v19.8h, v7.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    shl v19.8h, v7.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v7.8h, v7.8h, v19.8h
    ushr v7.8h, v7.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.4s, v7.4s, v18.4s
    trn1 v21.4s, v16.4s, v16.4s
    trn2 v18.4s, v16.4s, v16.4s
    add v16.8h, v21.8h, v18.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v19.8h, v16.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    shl v19.8h, v16.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v16.8h, v16.8h, v19.8h
    ushr v16.8h, v16.8h, #1
    sub v18.8h, v21.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.4s, v16.4s, v18.4s
    add x3, x10, #1776
    ld1 { v17.16b }, [x3]
    ext v18.16b, v0.16b, v0.16b, #8
    add v21.8h, v0.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v0.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v0.2d, v21.2d, v18.2d
    ext v18.16b, v1.16b, v1.16b, #8
    add v21.8h, v1.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v1.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v1.2d, v21.2d, v18.2d
    ext v18.16b, v2.16b, v2.16b, #8
    add v21.8h, v2.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v2.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v2.2d, v21.2d, v18.2d
    ext v18.16b, v3.16b, v3.16b, #8
    add v21.8h, v3.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v3.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v3.2d, v21.2d, v18.2d
    ext v18.16b, v4.16b, v4.16b, #8
    add v21.8h, v4.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v4.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v4.2d, v21.2d, v18.2d
    ext v18.16b, v5.16b, v5.16b, #8
    add v21.8h, v5.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v5.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v5.2d, v21.2d, v18.2d
    ext v18.16b, v6.16b, v6.16b, #8
    add v21.8h, v6.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v6.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v6.2d, v21.2d, v18.2d
    ext v18.16b, v7.16b, v7.16b, #8
    add v21.8h, v7.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v7.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v7.2d, v21.2d, v18.2d
    ext v18.16b, v16.16b, v16.16b, #8
    add v21.8h, v16.8h, v18.8h
    sub v21.8h, v21.8h, v22.8h
    sshr v19.8h, v21.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    shl v19.8h, v21.8h, #15
    sshr v19.8h, v19.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v21.8h, v21.8h, v19.8h
    ushr v21.8h, v21.8h, #1
    sub v18.8h, v16.8h, v18.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    mul v19.8h, v18.8h, v17.8h
    sqdmulh v20.8h, v18.8h, v17.8h
    mul v19.8h, v19.8h, v23.8h
    sqdmulh v19.8h, v19.8h, v22.8h
    shsub v18.8h, v20.8h, v19.8h
    sshr v19.8h, v18.8h, #15
    and v19.16b, v19.16b, v22.16b
    add v18.8h, v18.8h, v19.8h
    trn1 v16.2d, v21.2d, v18.2d
    trn1 v17.8h, v0.8h, v1.8h
    trn2 v18.8h, v0.8h, v1.8h
    orr v0.16b, v17.16b, v17.16b
    orr v1.16b, v18.16b, v18.16b
    trn1 v17.8h, v2.8h, v3.8h
    trn2 v18.8h, v2.8h, v3.8h
    orr v2.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.8h, v4.8h, v5.8h
    trn2 v18.8h, v4.8h, v5.8h
    orr v4.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.8h, v6.8h, v7.8h
    trn2 v18.8h, v6.8h, v7.8h
    orr v6.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.4s, v0.4s, v2.4s
    trn2 v18.4s, v0.4s, v2.4s
    orr v0.16b, v17.16b, v17.16b
    orr v2.16b, v18.16b, v18.16b
    trn1 v17.4s, v1.4s, v3.4s
    trn2 v18.4s, v1.4s, v3.4s
    orr v1.16b, v17.16b, v17.16b
    orr v3.16b, v18.16b, v18.16b
    trn1 v17.4s, v4.4s, v6.4s
    trn2 v18.4s, v4.4s, v6.4s
    orr v4.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.4s, v5.4s, v7.4s
    trn2 v18.4s, v5.4s, v7.4s
    orr v5.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    trn1 v17.2d, v0.2d, v4.2d
    trn2 v18.2d, v0.2d, v4.2d
    orr v0.16b, v17.16b, v17.16b
    orr v4.16b, v18.16b, v18.16b
    trn1 v17.2d, v1.2d, v5.2d
    trn2 v18.2d, v1.2d, v5.2d
    orr v1.16b, v17.16b, v17.16b
    orr v5.16b, v18.16b, v18.16b
    trn1 v17.2d, v2.2d, v6.2d
    trn2 v18.2d, v2.2d, v6.2d
    orr v2.16b, v17.16b, v17.16b
    orr v6.16b, v18.16b, v18.16b
    trn1 v17.2d, v3.2d, v7.2d
    trn2 v18.2d, v3.2d, v7.2d
    orr v3.16b, v17.16b, v17.16b
    orr v7.16b, v18.16b, v18.16b
    add x3, x0, #432
    st1 { v0.16b }, [x3]
    add x3, x0, #448
    st1 { v16.h }[0], [x3]
    add x3, x0, #450
    st1 { v1.16b }, [x3]
    add x3, x0, #466
    st1 { v16.h }[1], [x3]
    add x3, x0, #468
    st1 { v2.16b }, [x3]
    add x3, x0, #484
    st1 { v16.h }[2], [x3]
    add x3, x0, #486
    st1 { v3.16b }, [x3]
    add x3, x0, #502
    st1 { v16.h }[3], [x3]
    add x3, x0, #504
    st1 { v4.16b }, [x3]
    add x3, x0, #520
    st1 { v16.h }[4], [x3]
    add x3, x0, #522
    st1 { v5.16b }, [x3]
    add x3, x0, #538
    st1 { v16.h }[5], [x3]
    add x3, x0, #540
    st1 { v6.16b }, [x3]
    add x3, x0, #556
    st1 { v16.h }[6], [x3]
    add x3, x0, #558
    st1 { v7.16b }, [x3]
    add x3, x0, #574
    st1 { v16.h }[7], [x3]
    add x3, x10, #1072
    ld1 { v24.16b }, [x3]
    add x3, x0, #288
    ld1 { v0.16b }, [x3]
    add x3, x0, #432
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #288
    st1 { v2.16b }, [x3]
    add x3, x0, #432
    st1 { v1.16b }, [x3]
    add x3, x0, #304
    ld1 { v0.16b }, [x3]
    add x3, x0, #448
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #304
    st1 { v2.16b }, [x3]
    add x3, x0, #448
    st1 { v1.16b }, [x3]
    add x3, x0, #320
    ld1 { v0.16b }, [x3]
    add x3, x0, #464
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #320
    st1 { v2.16b }, [x3]
    add x3, x0, #464
    st1 { v1.16b }, [x3]
    add x3, x0, #336
    ld1 { v0.16b }, [x3]
    add x3, x0, #480
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #336
    st1 { v2.16b }, [x3]
    add x3, x0, #480
    st1 { v1.16b }, [x3]
    add x3, x0, #352
    ld1 { v0.16b }, [x3]
    add x3, x0, #496
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #352
    st1 { v2.16b }, [x3]
    add x3, x0, #496
    st1 { v1.16b }, [x3]
    add x3, x0, #368
    ld1 { v0.16b }, [x3]
    add x3, x0, #512
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #368
    st1 { v2.16b }, [x3]
    add x3, x0, #512
    st1 { v1.16b }, [x3]
    add x3, x0, #384
    ld1 { v0.16b }, [x3]
    add x3, x0, #528
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #384
    st1 { v2.16b }, [x3]
    add x3, x0, #528
    st1 { v1.16b }, [x3]
    add x3, x0, #400
    ld1 { v0.16b }, [x3]
    add x3, x0, #544
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #400
    st1 { v2.16b }, [x3]
    add x3, x0, #544
    st1 { v1.16b }, [x3]
    add x3, x0, #416
    ld1 { v0.16b }, [x3]
    add x3, x0, #560
    ld1 { v1.16b }, [x3]
    add v2.8h, v0.8h, v1.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    shl v3.8h, v2.8h, #15
    sshr v3.8h, v3.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    ushr v2.8h, v2.8h, #1
    sub v1.8h, v0.8h, v1.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v24.8h
    sqdmulh v4.8h, v1.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    add x3, x0, #416
    st1 { v2.16b }, [x3]
    add x3, x0, #560
    st1 { v1.16b }, [x3]
    add x3, x10, #304
    ld1 { v24.16b }, [x3]
    add x3, x10, #256
    ld1 { v25.16b }, [x3]
    ld1 { v0.16b }, [x0]
    add x3, x0, #288
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    st1 { v0.16b }, [x0]
    add x3, x0, #288
    st1 { v1.16b }, [x3]
    add x3, x0, #16
    ld1 { v0.16b }, [x3]
    add x3, x0, #304
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #16
    st1 { v0.16b }, [x3]
    add x3, x0, #304
    st1 { v1.16b }, [x3]
    add x3, x0, #32
    ld1 { v0.16b }, [x3]
    add x3, x0, #320
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #32
    st1 { v0.16b }, [x3]
    add x3, x0, #320
    st1 { v1.16b }, [x3]
    add x3, x0, #48
    ld1 { v0.16b }, [x3]
    add x3, x0, #336
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #48
    st1 { v0.16b }, [x3]
    add x3, x0, #336
    st1 { v1.16b }, [x3]
    add x3, x0, #64
    ld1 { v0.16b }, [x3]
    add x3, x0, #352
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #64
    st1 { v0.16b }, [x3]
    add x3, x0, #352
    st1 { v1.16b }, [x3]
    add x3, x0, #80
    ld1 { v0.16b }, [x3]
    add x3, x0, #368
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #80
    st1 { v0.16b }, [x3]
    add x3, x0, #368
    st1 { v1.16b }, [x3]
    add x3, x0, #96
    ld1 { v0.16b }, [x3]
    add x3, x0, #384
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #96
    st1 { v0.16b }, [x3]
    add x3, x0, #384
    st1 { v1.16b }, [x3]
    add x3, x0, #112
    ld1 { v0.16b }, [x3]
    add x3, x0, #400
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #112
    st1 { v0.16b }, [x3]
    add x3, x0, #400
    st1 { v1.16b }, [x3]
    add x3, x0, #128
    ld1 { v0.16b }, [x3]
    add x3, x0, #416
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #128
    st1 { v0.16b }, [x3]
    add x3, x0, #416
    st1 { v1.16b }, [x3]
    add x3, x0, #144
    ld1 { v0.16b }, [x3]
    add x3, x0, #432
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #144
    st1 { v0.16b }, [x3]
    add x3, x0, #432
    st1 { v1.16b }, [x3]
    add x3, x0, #160
    ld1 { v0.16b }, [x3]
    add x3, x0, #448
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #160
    st1 { v0.16b }, [x3]
    add x3, x0, #448
    st1 { v1.16b }, [x3]
    add x3, x0, #176
    ld1 { v0.16b }, [x3]
    add x3, x0, #464
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #176
    st1 { v0.16b }, [x3]
    add x3, x0, #464
    st1 { v1.16b }, [x3]
    add x3, x0, #192
    ld1 { v0.16b }, [x3]
    add x3, x0, #480
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #192
    st1 { v0.16b }, [x3]
    add x3, x0, #480
    st1 { v1.16b }, [x3]
    add x3, x0, #208
    ld1 { v0.16b }, [x3]
    add x3, x0, #496
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #208
    st1 { v0.16b }, [x3]
    add x3, x0, #496
    st1 { v1.16b }, [x3]
    add x3, x0, #224
    ld1 { v0.16b }, [x3]
    add x3, x0, #512
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #224
    st1 { v0.16b }, [x3]
    add x3, x0, #512
    st1 { v1.16b }, [x3]
    add x3, x0, #240
    ld1 { v0.16b }, [x3]
    add x3, x0, #528
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #240
    st1 { v0.16b }, [x3]
    add x3, x0, #528
    st1 { v1.16b }, [x3]
    add x3, x0, #256
    ld1 { v0.16b }, [x3]
    add x3, x0, #544
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #256
    st1 { v0.16b }, [x3]
    add x3, x0, #544
    st1 { v1.16b }, [x3]
    add x3, x0, #272
    ld1 { v0.16b }, [x3]
    add x3, x0, #560
    ld1 { v1.16b }, [x3]
    sub v2.8h, v0.8h, v1.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    mul v3.8h, v2.8h, v24.8h
    sqdmulh v4.8h, v2.8h, v24.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v1.8h, v4.8h, v3.8h
    sshr v3.8h, v1.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v1.8h, v1.8h, v3.8h
    mul v3.8h, v1.8h, v25.8h
    sqdmulh v4.8h, v1.8h, v25.8h
    mul v3.8h, v3.8h, v23.8h
    sqdmulh v3.8h, v3.8h, v22.8h
    shsub v2.8h, v4.8h, v3.8h
    sshr v3.8h, v2.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v2.8h, v2.8h, v3.8h
    sub v0.8h, v0.8h, v2.8h
    sshr v3.8h, v0.8h, #15
    and v3.16b, v3.16b, v22.16b
    add v0.8h, v0.8h, v3.8h
    add x3, x0, #272
    st1 { v0.16b }, [x3]
    add x3, x0, #560
    st1 { v1.16b }, [x3]
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    eor v21.16b, v21.16b, v21.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v24.16b, v24.16b, v24.16b
    eor v25.16b, v25.16b, v25.16b
    mov x0, xzr
    mov x1, xzr
    mov x3, xzr
    mov x10, xzr
    ret
SELENE_FUNC_END(selene_intt288_arm64)

SELENE_FUNC_START(selene_poly_mul_acc_arm64)
    SELENE_ARM64_ADR(x10, selene_arm64_consts)
    add x3, x10, #192
    ld1 { v22.16b }, [x3]
    add x3, x10, #208
    ld1 { v23.16b }, [x3]
    add x3, x10, #240
    ld1 { v24.16b }, [x3]
    mov x4, #9
.Lselene_poly_mul_acc_arm64_loop:
    ld1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x1], #64
    ld1 { v4.16b, v5.16b, v6.16b, v7.16b }, [x2], #64
    mov x5, x0
    ld1 { v16.16b, v17.16b, v18.16b, v19.16b }, [x5], #64
    mul v20.8h, v4.8h, v24.8h
    sqdmulh v21.8h, v4.8h, v24.8h
    mul v20.8h, v20.8h, v23.8h
    sqdmulh v20.8h, v20.8h, v22.8h
    shsub v4.8h, v21.8h, v20.8h
    sshr v20.8h, v4.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v4.8h, v4.8h, v20.8h
    mul v20.8h, v0.8h, v4.8h
    sqdmulh v21.8h, v0.8h, v4.8h
    mul v20.8h, v20.8h, v23.8h
    sqdmulh v20.8h, v20.8h, v22.8h
    shsub v0.8h, v21.8h, v20.8h
    sshr v20.8h, v0.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v0.8h, v0.8h, v20.8h
    add v16.8h, v16.8h, v0.8h
    sub v16.8h, v16.8h, v22.8h
    sshr v20.8h, v16.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v16.8h, v16.8h, v20.8h
    mul v20.8h, v5.8h, v24.8h
    sqdmulh v21.8h, v5.8h, v24.8h
    mul v20.8h, v20.8h, v23.8h
    sqdmulh v20.8h, v20.8h, v22.8h
    shsub v5.8h, v21.8h, v20.8h
    sshr v20.8h, v5.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v5.8h, v5.8h, v20.8h
    mul v20.8h, v1.8h, v5.8h
    sqdmulh v21.8h, v1.8h, v5.8h
    mul v20.8h, v20.8h, v23.8h
    sqdmulh v20.8h, v20.8h, v22.8h
    shsub v1.8h, v21.8h, v20.8h
    sshr v20.8h, v1.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v1.8h, v1.8h, v20.8h
    add v17.8h, v17.8h, v1.8h
    sub v17.8h, v17.8h, v22.8h
    sshr v20.8h, v17.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v17.8h, v17.8h, v20.8h
    mul v20.8h, v6.8h, v24.8h
    sqdmulh v21.8h, v6.8h, v24.8h
    mul v20.8h, v20.8h, v23.8h
    sqdmulh v20.8h, v20.8h, v22.8h
    shsub v6.8h, v21.8h, v20.8h
    sshr v20.8h, v6.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v6.8h, v6.8h, v20.8h
    mul v20.8h, v2.8h, v6.8h
    sqdmulh v21.8h, v2.8h, v6.8h
    mul v20.8h, v20.8h, v23.8h
    sqdmulh v20.8h, v20.8h, v22.8h
    shsub v2.8h, v21.8h, v20.8h
    sshr v20.8h, v2.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v2.8h, v2.8h, v20.8h
    add v18.8h, v18.8h, v2.8h
    sub v18.8h, v18.8h, v22.8h
    sshr v20.8h, v18.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v18.8h, v18.8h, v20.8h
    mul v20.8h, v7.8h, v24.8h
    sqdmulh v21.8h, v7.8h, v24.8h
    mul v20.8h, v20.8h, v23.8h
    sqdmulh v20.8h, v20.8h, v22.8h
    shsub v7.8h, v21.8h, v20.8h
    sshr v20.8h, v7.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v7.8h, v7.8h, v20.8h
    mul v20.8h, v3.8h, v7.8h
    sqdmulh v21.8h, v3.8h, v7.8h
    mul v20.8h, v20.8h, v23.8h
    sqdmulh v20.8h, v20.8h, v22.8h
    shsub v3.8h, v21.8h, v20.8h
    sshr v20.8h, v3.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v3.8h, v3.8h, v20.8h
    add v19.8h, v19.8h, v3.8h
    sub v19.8h, v19.8h, v22.8h
    sshr v20.8h, v19.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v19.8h, v19.8h, v20.8h
    st1 { v16.16b, v17.16b, v18.16b, v19.16b }, [x0], #64
    subs x4, x4, #1
    b.ne .Lselene_poly_mul_acc_arm64_loop
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    eor v21.16b, v21.16b, v21.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v24.16b, v24.16b, v24.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x10, xzr
    ret
SELENE_FUNC_END(selene_poly_mul_acc_arm64)

SELENE_FUNC_START(selene_poly_add_arm64)
    SELENE_ARM64_ADR(x10, selene_arm64_consts)
    add x3, x10, #192
    ld1 { v22.16b }, [x3]
    mov x4, #9
.Lselene_poly_add_arm64_loop:
    mov x5, x0
    ld1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x5], #64
    ld1 { v4.16b, v5.16b, v6.16b, v7.16b }, [x1], #64
    add v0.8h, v0.8h, v4.8h
    sub v0.8h, v0.8h, v22.8h
    sshr v20.8h, v0.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v0.8h, v0.8h, v20.8h
    add v1.8h, v1.8h, v5.8h
    sub v1.8h, v1.8h, v22.8h
    sshr v20.8h, v1.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v1.8h, v1.8h, v20.8h
    add v2.8h, v2.8h, v6.8h
    sub v2.8h, v2.8h, v22.8h
    sshr v20.8h, v2.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v2.8h, v2.8h, v20.8h
    add v3.8h, v3.8h, v7.8h
    sub v3.8h, v3.8h, v22.8h
    sshr v20.8h, v3.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v3.8h, v3.8h, v20.8h
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x0], #64
    subs x4, x4, #1
    b.ne .Lselene_poly_add_arm64_loop
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v20.16b, v20.16b, v20.16b
    eor v22.16b, v22.16b, v22.16b
    mov x0, xzr
    mov x1, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x10, xzr
    ret
SELENE_FUNC_END(selene_poly_add_arm64)

SELENE_FUNC_START(selene_cbd2_arm64)
    SELENE_ARM64_ADR(x10, selene_arm64_consts)
    add x3, x10, #192
    ld1 { v22.16b }, [x3]
    add x3, x10, #1792
    ld1 { v23.16b }, [x3]
    add x3, x10, #1808
    ld1 { v24.16b }, [x3]
    mov x4, #9
.Lselene_cbd2_arm64_loop:
    ld1 { v0.16b }, [x1], #16
    ushr v1.16b, v0.16b, #1
    and v0.16b, v0.16b, v23.16b
    and v1.16b, v1.16b, v23.16b
    add v0.16b, v0.16b, v1.16b
    and v1.16b, v0.16b, v24.16b
    ushr v2.16b, v0.16b, #2
    and v2.16b, v2.16b, v24.16b
    sub v1.16b, v1.16b, v2.16b
    ushr v2.16b, v0.16b, #4
    and v2.16b, v2.16b, v24.16b
    ushr v0.16b, v0.16b, #6
    sub v0.16b, v2.16b, v0.16b
    zip1 v2.16b, v1.16b, v0.16b
    zip2 v1.16b, v1.16b, v0.16b
    sshll v16.8h, v2.8b, #0
    sshll2 v17.8h, v2.16b, #0
    sshll v18.8h, v1.8b, #0
    sshll2 v19.8h, v1.16b, #0
    sshr v20.8h, v16.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v16.8h, v16.8h, v20.8h
    sshr v20.8h, v17.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v17.8h, v17.8h, v20.8h
    sshr v20.8h, v18.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v18.8h, v18.8h, v20.8h
    sshr v20.8h, v19.8h, #15
    and v20.16b, v20.16b, v22.16b
    add v19.8h, v19.8h, v20.8h
    st1 { v16.16b, v17.16b, v18.16b, v19.16b }, [x0], #64
    subs x4, x4, #1
    b.ne .Lselene_cbd2_arm64_loop
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v24.16b, v24.16b, v24.16b
    mov x0, xzr
    mov x1, xzr
    mov x3, xzr
    mov x4, xzr
    mov x10, xzr
    ret
SELENE_FUNC_END(selene_cbd2_arm64)

SELENE_FUNC_START(selene_pack_poly12_arm64)
    SELENE_ARM64_ADR(x10, selene_arm64_consts)
    add x3, x10, #1824
    ld1 { v22.16b }, [x3]
    mov x4, #18
.Lselene_pack_poly12_arm64_loop:
    ld2 { v0.8h, v1.8h }, [x1], #32
    and v0.16b, v0.16b, v22.16b
    and v1.16b, v1.16b, v22.16b
    xtn v2.8b, v0.8h
    ushr v3.8h, v0.8h, #8
    shl v5.8h, v1.8h, #4
    orr v3.16b, v3.16b, v5.16b
    xtn v3.8b, v3.8h
    ushr v4.8h, v1.8h, #4
    xtn v4.8b, v4.8h
    st3 { v2.8b, v3.8b, v4.8b }, [x0], #24
    subs x4, x4, #1
    b.ne .Lselene_pack_poly12_arm64_loop
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v22.16b, v22.16b, v22.16b
    mov x0, xzr
    mov x1, xzr
    mov x3, xzr
    mov x4, xzr
    mov x10, xzr
    ret
SELENE_FUNC_END(selene_pack_poly12_arm64)

SELENE_FUNC_START(selene_unpack_poly12_strict_arm64)
    SELENE_ARM64_ADR(x10, selene_arm64_consts)
    add x3, x10, #1840
    ld1 { v22.16b }, [x3]
    add x3, x10, #1856
    ld1 { v23.16b }, [x3]
    eor v24.16b, v24.16b, v24.16b
    mov x4, #18
.Lselene_unpack_poly12_strict_arm64_loop:
    ld3 { v0.8b, v1.8b, v2.8b }, [x1], #24
    ushll v0.8h, v0.8b, #0
    ushll v1.8h, v1.8b, #0
    ushll v2.8h, v2.8b, #0
    and v3.16b, v1.16b, v22.16b
    shl v3.8h, v3.8h, #8
    orr v0.16b, v0.16b, v3.16b
    ushr v1.8h, v1.8h, #4
    shl v2.8h, v2.8h, #4
    orr v1.16b, v1.16b, v2.16b
    st2 { v0.8h, v1.8h }, [x0], #32
    uqsub v3.8h, v0.8h, v23.8h
    uqsub v4.8h, v1.8h, v23.8h
    orr v24.16b, v24.16b, v3.16b
    orr v24.16b, v24.16b, v4.16b
    subs x4, x4, #1
    b.ne .Lselene_unpack_poly12_strict_arm64_loop
    ext v1.16b, v24.16b, v24.16b, #8
    orr v24.16b, v24.16b, v1.16b
    rev64 v1.4s, v24.4s
    orr v24.16b, v24.16b, v1.16b
    umov w0, v24.s[0]
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v24.16b, v24.16b, v24.16b
    mov x1, xzr
    mov x3, xzr
    mov x4, xzr
    mov x10, xzr
    ret
SELENE_FUNC_END(selene_unpack_poly12_strict_arm64)

SELENE_FUNC_START(selene_leech_cvp24_core_arm64)
    SELENE_ARM64_ADR(x10, selene_arm64_consts)
    add x3, x10, #1968
    ld1 { v29.16b }, [x3]
    add x3, x10, #1984
    ld1 { v30.16b }, [x3]
    add x3, x10, #2000
    ld1 { v31.16b }, [x3]
    mov x13, #0
    mov x11, #0
.Lselene_leech_cvp24_core_arm64_m_loop:
    mov x12, #0
.Lselene_leech_cvp24_core_arm64_pcol_loop:
    lsl x6, x11, #6
    lsl x3, x11, #5
    add x6, x6, x3
    add x6, x1, x6
    lsl x7, x12, #7
    lsl x3, x12, #5
    add x7, x7, x3
    add x3, x10, #2096
    add x7, x3, x7
    ld1 { v0.4h }, [x0]
    ushll v0.4s, v0.4h, #0
    trn1 v2.4s, v0.4s, v0.4s
    trn2 v3.4s, v0.4s, v0.4s
    add v0.4s, v2.4s, v3.4s
    sub v1.4s, v2.4s, v3.4s
    trn1 v0.4s, v0.4s, v1.4s
    shl v7.4s, v0.4s, #2
    neg w4, w11
    dup v6.4s, w4
    add x3, x10, #1904
    ld1 { v5.16b }, [x3]
    and v6.16b, v6.16b, v5.16b
    sub v7.4s, v7.4s, v6.4s
    add x3, x10, #1872
    ld1 { v16.16b }, [x3]
    add x3, x10, #1920
    ld1 { v17.16b }, [x3]
    add x3, x10, #1936
    ld1 { v18.16b }, [x3]
    add x3, x10, #1888
    ld1 { v19.16b }, [x3]
    add x3, x10, #1952
    ld1 { v20.16b }, [x3]
    add v4.4s, v7.4s, v16.4s
    mul v4.4s, v4.4s, v17.4s
    add v4.4s, v4.4s, v18.4s
    sshr v4.4s, v4.4s, #29
    st1 { v4.16b }, [x6]
    mul v6.4s, v4.4s, v19.4s
    sub v6.4s, v7.4s, v6.4s
    sshr v2.4s, v6.4s, #31
    orr v2.16b, v2.16b, v20.16b
    add x3, x6, #384
    st1 { v2.16b }, [x3]
    mul v0.4s, v6.4s, v6.4s
    mul v2.4s, v2.4s, v19.4s
    sub v2.4s, v6.4s, v2.4s
    mul v2.4s, v2.4s, v2.4s
    sub v2.4s, v2.4s, v0.4s
    shl v4.4s, v4.4s, #31
    sshr v4.4s, v4.4s, #31
    mul v5.4s, v7.4s, v17.4s
    add v5.4s, v5.4s, v18.4s
    sshr v5.4s, v5.4s, #29
    add x3, x6, #192
    st1 { v5.16b }, [x3]
    sub v6.4s, v7.4s, v16.4s
    mul v3.4s, v5.4s, v19.4s
    sub v6.4s, v6.4s, v3.4s
    sshr v3.4s, v6.4s, #31
    orr v3.16b, v3.16b, v20.16b
    add x3, x6, #576
    st1 { v3.16b }, [x3]
    mul v1.4s, v6.4s, v6.4s
    mul v3.4s, v3.4s, v19.4s
    sub v3.4s, v6.4s, v3.4s
    mul v3.4s, v3.4s, v3.4s
    sub v3.4s, v3.4s, v1.4s
    shl v5.4s, v5.4s, #31
    sshr v5.4s, v5.4s, #31
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #32
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #48
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #64
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #80
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    ld1 { v21.16b }, [x7]
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #832
    st1 { v16.16b }, [x3]
    add x3, x1, #1024
    st1 { v18.16b }, [x3]
    add x3, x1, #1216
    st1 { v19.16b }, [x3]
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #96
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #112
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #128
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #144
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    add x3, x7, #16
    ld1 { v21.16b }, [x3]
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #848
    st1 { v16.16b }, [x3]
    add x3, x1, #1040
    st1 { v18.16b }, [x3]
    add x3, x1, #1232
    st1 { v19.16b }, [x3]
    add x3, x0, #8
    ld1 { v0.4h }, [x3]
    ushll v0.4s, v0.4h, #0
    trn1 v2.4s, v0.4s, v0.4s
    trn2 v3.4s, v0.4s, v0.4s
    add v0.4s, v2.4s, v3.4s
    sub v1.4s, v2.4s, v3.4s
    trn1 v0.4s, v0.4s, v1.4s
    shl v7.4s, v0.4s, #2
    neg w4, w11
    dup v6.4s, w4
    add x3, x10, #1904
    ld1 { v5.16b }, [x3]
    and v6.16b, v6.16b, v5.16b
    sub v7.4s, v7.4s, v6.4s
    add x3, x10, #1872
    ld1 { v16.16b }, [x3]
    add x3, x10, #1920
    ld1 { v17.16b }, [x3]
    add x3, x10, #1936
    ld1 { v18.16b }, [x3]
    add x3, x10, #1888
    ld1 { v19.16b }, [x3]
    add x3, x10, #1952
    ld1 { v20.16b }, [x3]
    add v4.4s, v7.4s, v16.4s
    mul v4.4s, v4.4s, v17.4s
    add v4.4s, v4.4s, v18.4s
    sshr v4.4s, v4.4s, #29
    add x3, x6, #16
    st1 { v4.16b }, [x3]
    mul v6.4s, v4.4s, v19.4s
    sub v6.4s, v7.4s, v6.4s
    sshr v2.4s, v6.4s, #31
    orr v2.16b, v2.16b, v20.16b
    add x3, x6, #400
    st1 { v2.16b }, [x3]
    mul v0.4s, v6.4s, v6.4s
    mul v2.4s, v2.4s, v19.4s
    sub v2.4s, v6.4s, v2.4s
    mul v2.4s, v2.4s, v2.4s
    sub v2.4s, v2.4s, v0.4s
    shl v4.4s, v4.4s, #31
    sshr v4.4s, v4.4s, #31
    mul v5.4s, v7.4s, v17.4s
    add v5.4s, v5.4s, v18.4s
    sshr v5.4s, v5.4s, #29
    add x3, x6, #208
    st1 { v5.16b }, [x3]
    sub v6.4s, v7.4s, v16.4s
    mul v3.4s, v5.4s, v19.4s
    sub v6.4s, v6.4s, v3.4s
    sshr v3.4s, v6.4s, #31
    orr v3.16b, v3.16b, v20.16b
    add x3, x6, #592
    st1 { v3.16b }, [x3]
    mul v1.4s, v6.4s, v6.4s
    mul v3.4s, v3.4s, v19.4s
    sub v3.4s, v6.4s, v3.4s
    mul v3.4s, v3.4s, v3.4s
    sub v3.4s, v3.4s, v1.4s
    shl v5.4s, v5.4s, #31
    sshr v5.4s, v5.4s, #31
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #32
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #48
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #64
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #80
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #4
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    ld1 { v21.16b }, [x7]
    shl v21.4s, v21.4s, #4
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #864
    st1 { v16.16b }, [x3]
    add x3, x1, #1056
    st1 { v18.16b }, [x3]
    add x3, x1, #1248
    st1 { v19.16b }, [x3]
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #96
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #112
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #128
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #144
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #4
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    add x3, x7, #16
    ld1 { v21.16b }, [x3]
    shl v21.4s, v21.4s, #4
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #880
    st1 { v16.16b }, [x3]
    add x3, x1, #1072
    st1 { v18.16b }, [x3]
    add x3, x1, #1264
    st1 { v19.16b }, [x3]
    add x3, x0, #16
    ld1 { v0.4h }, [x3]
    ushll v0.4s, v0.4h, #0
    trn1 v2.4s, v0.4s, v0.4s
    trn2 v3.4s, v0.4s, v0.4s
    add v0.4s, v2.4s, v3.4s
    sub v1.4s, v2.4s, v3.4s
    trn1 v0.4s, v0.4s, v1.4s
    shl v7.4s, v0.4s, #2
    neg w4, w11
    dup v6.4s, w4
    add x3, x10, #1904
    ld1 { v5.16b }, [x3]
    and v6.16b, v6.16b, v5.16b
    sub v7.4s, v7.4s, v6.4s
    add x3, x10, #1872
    ld1 { v16.16b }, [x3]
    add x3, x10, #1920
    ld1 { v17.16b }, [x3]
    add x3, x10, #1936
    ld1 { v18.16b }, [x3]
    add x3, x10, #1888
    ld1 { v19.16b }, [x3]
    add x3, x10, #1952
    ld1 { v20.16b }, [x3]
    add v4.4s, v7.4s, v16.4s
    mul v4.4s, v4.4s, v17.4s
    add v4.4s, v4.4s, v18.4s
    sshr v4.4s, v4.4s, #29
    add x3, x6, #32
    st1 { v4.16b }, [x3]
    mul v6.4s, v4.4s, v19.4s
    sub v6.4s, v7.4s, v6.4s
    sshr v2.4s, v6.4s, #31
    orr v2.16b, v2.16b, v20.16b
    add x3, x6, #416
    st1 { v2.16b }, [x3]
    mul v0.4s, v6.4s, v6.4s
    mul v2.4s, v2.4s, v19.4s
    sub v2.4s, v6.4s, v2.4s
    mul v2.4s, v2.4s, v2.4s
    sub v2.4s, v2.4s, v0.4s
    shl v4.4s, v4.4s, #31
    sshr v4.4s, v4.4s, #31
    mul v5.4s, v7.4s, v17.4s
    add v5.4s, v5.4s, v18.4s
    sshr v5.4s, v5.4s, #29
    add x3, x6, #224
    st1 { v5.16b }, [x3]
    sub v6.4s, v7.4s, v16.4s
    mul v3.4s, v5.4s, v19.4s
    sub v6.4s, v6.4s, v3.4s
    sshr v3.4s, v6.4s, #31
    orr v3.16b, v3.16b, v20.16b
    add x3, x6, #608
    st1 { v3.16b }, [x3]
    mul v1.4s, v6.4s, v6.4s
    mul v3.4s, v3.4s, v19.4s
    sub v3.4s, v6.4s, v3.4s
    mul v3.4s, v3.4s, v3.4s
    sub v3.4s, v3.4s, v1.4s
    shl v5.4s, v5.4s, #31
    sshr v5.4s, v5.4s, #31
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #32
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #48
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #64
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #80
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #8
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    ld1 { v21.16b }, [x7]
    shl v21.4s, v21.4s, #8
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #896
    st1 { v16.16b }, [x3]
    add x3, x1, #1088
    st1 { v18.16b }, [x3]
    add x3, x1, #1280
    st1 { v19.16b }, [x3]
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #96
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #112
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #128
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #144
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #8
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    add x3, x7, #16
    ld1 { v21.16b }, [x3]
    shl v21.4s, v21.4s, #8
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #912
    st1 { v16.16b }, [x3]
    add x3, x1, #1104
    st1 { v18.16b }, [x3]
    add x3, x1, #1296
    st1 { v19.16b }, [x3]
    add x3, x0, #24
    ld1 { v0.4h }, [x3]
    ushll v0.4s, v0.4h, #0
    trn1 v2.4s, v0.4s, v0.4s
    trn2 v3.4s, v0.4s, v0.4s
    add v0.4s, v2.4s, v3.4s
    sub v1.4s, v2.4s, v3.4s
    trn1 v0.4s, v0.4s, v1.4s
    shl v7.4s, v0.4s, #2
    neg w4, w11
    dup v6.4s, w4
    add x3, x10, #1904
    ld1 { v5.16b }, [x3]
    and v6.16b, v6.16b, v5.16b
    sub v7.4s, v7.4s, v6.4s
    add x3, x10, #1872
    ld1 { v16.16b }, [x3]
    add x3, x10, #1920
    ld1 { v17.16b }, [x3]
    add x3, x10, #1936
    ld1 { v18.16b }, [x3]
    add x3, x10, #1888
    ld1 { v19.16b }, [x3]
    add x3, x10, #1952
    ld1 { v20.16b }, [x3]
    add v4.4s, v7.4s, v16.4s
    mul v4.4s, v4.4s, v17.4s
    add v4.4s, v4.4s, v18.4s
    sshr v4.4s, v4.4s, #29
    add x3, x6, #48
    st1 { v4.16b }, [x3]
    mul v6.4s, v4.4s, v19.4s
    sub v6.4s, v7.4s, v6.4s
    sshr v2.4s, v6.4s, #31
    orr v2.16b, v2.16b, v20.16b
    add x3, x6, #432
    st1 { v2.16b }, [x3]
    mul v0.4s, v6.4s, v6.4s
    mul v2.4s, v2.4s, v19.4s
    sub v2.4s, v6.4s, v2.4s
    mul v2.4s, v2.4s, v2.4s
    sub v2.4s, v2.4s, v0.4s
    shl v4.4s, v4.4s, #31
    sshr v4.4s, v4.4s, #31
    mul v5.4s, v7.4s, v17.4s
    add v5.4s, v5.4s, v18.4s
    sshr v5.4s, v5.4s, #29
    add x3, x6, #240
    st1 { v5.16b }, [x3]
    sub v6.4s, v7.4s, v16.4s
    mul v3.4s, v5.4s, v19.4s
    sub v6.4s, v6.4s, v3.4s
    sshr v3.4s, v6.4s, #31
    orr v3.16b, v3.16b, v20.16b
    add x3, x6, #624
    st1 { v3.16b }, [x3]
    mul v1.4s, v6.4s, v6.4s
    mul v3.4s, v3.4s, v19.4s
    sub v3.4s, v6.4s, v3.4s
    mul v3.4s, v3.4s, v3.4s
    sub v3.4s, v3.4s, v1.4s
    shl v5.4s, v5.4s, #31
    sshr v5.4s, v5.4s, #31
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #32
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #48
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #64
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #80
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #12
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    ld1 { v21.16b }, [x7]
    shl v21.4s, v21.4s, #12
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #928
    st1 { v16.16b }, [x3]
    add x3, x1, #1120
    st1 { v18.16b }, [x3]
    add x3, x1, #1312
    st1 { v19.16b }, [x3]
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #96
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #112
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #128
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #144
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #12
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    add x3, x7, #16
    ld1 { v21.16b }, [x3]
    shl v21.4s, v21.4s, #12
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #944
    st1 { v16.16b }, [x3]
    add x3, x1, #1136
    st1 { v18.16b }, [x3]
    add x3, x1, #1328
    st1 { v19.16b }, [x3]
    add x3, x0, #32
    ld1 { v0.4h }, [x3]
    ushll v0.4s, v0.4h, #0
    trn1 v2.4s, v0.4s, v0.4s
    trn2 v3.4s, v0.4s, v0.4s
    add v0.4s, v2.4s, v3.4s
    sub v1.4s, v2.4s, v3.4s
    trn1 v0.4s, v0.4s, v1.4s
    shl v7.4s, v0.4s, #2
    neg w4, w11
    dup v6.4s, w4
    add x3, x10, #1904
    ld1 { v5.16b }, [x3]
    and v6.16b, v6.16b, v5.16b
    sub v7.4s, v7.4s, v6.4s
    add x3, x10, #1872
    ld1 { v16.16b }, [x3]
    add x3, x10, #1920
    ld1 { v17.16b }, [x3]
    add x3, x10, #1936
    ld1 { v18.16b }, [x3]
    add x3, x10, #1888
    ld1 { v19.16b }, [x3]
    add x3, x10, #1952
    ld1 { v20.16b }, [x3]
    add v4.4s, v7.4s, v16.4s
    mul v4.4s, v4.4s, v17.4s
    add v4.4s, v4.4s, v18.4s
    sshr v4.4s, v4.4s, #29
    add x3, x6, #64
    st1 { v4.16b }, [x3]
    mul v6.4s, v4.4s, v19.4s
    sub v6.4s, v7.4s, v6.4s
    sshr v2.4s, v6.4s, #31
    orr v2.16b, v2.16b, v20.16b
    add x3, x6, #448
    st1 { v2.16b }, [x3]
    mul v0.4s, v6.4s, v6.4s
    mul v2.4s, v2.4s, v19.4s
    sub v2.4s, v6.4s, v2.4s
    mul v2.4s, v2.4s, v2.4s
    sub v2.4s, v2.4s, v0.4s
    shl v4.4s, v4.4s, #31
    sshr v4.4s, v4.4s, #31
    mul v5.4s, v7.4s, v17.4s
    add v5.4s, v5.4s, v18.4s
    sshr v5.4s, v5.4s, #29
    add x3, x6, #256
    st1 { v5.16b }, [x3]
    sub v6.4s, v7.4s, v16.4s
    mul v3.4s, v5.4s, v19.4s
    sub v6.4s, v6.4s, v3.4s
    sshr v3.4s, v6.4s, #31
    orr v3.16b, v3.16b, v20.16b
    add x3, x6, #640
    st1 { v3.16b }, [x3]
    mul v1.4s, v6.4s, v6.4s
    mul v3.4s, v3.4s, v19.4s
    sub v3.4s, v6.4s, v3.4s
    mul v3.4s, v3.4s, v3.4s
    sub v3.4s, v3.4s, v1.4s
    shl v5.4s, v5.4s, #31
    sshr v5.4s, v5.4s, #31
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #32
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #48
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #64
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #80
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #16
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    ld1 { v21.16b }, [x7]
    shl v21.4s, v21.4s, #16
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #960
    st1 { v16.16b }, [x3]
    add x3, x1, #1152
    st1 { v18.16b }, [x3]
    add x3, x1, #1344
    st1 { v19.16b }, [x3]
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #96
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #112
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #128
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #144
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #16
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    add x3, x7, #16
    ld1 { v21.16b }, [x3]
    shl v21.4s, v21.4s, #16
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #976
    st1 { v16.16b }, [x3]
    add x3, x1, #1168
    st1 { v18.16b }, [x3]
    add x3, x1, #1360
    st1 { v19.16b }, [x3]
    add x3, x0, #40
    ld1 { v0.4h }, [x3]
    ushll v0.4s, v0.4h, #0
    trn1 v2.4s, v0.4s, v0.4s
    trn2 v3.4s, v0.4s, v0.4s
    add v0.4s, v2.4s, v3.4s
    sub v1.4s, v2.4s, v3.4s
    trn1 v0.4s, v0.4s, v1.4s
    shl v7.4s, v0.4s, #2
    neg w4, w11
    dup v6.4s, w4
    add x3, x10, #1904
    ld1 { v5.16b }, [x3]
    and v6.16b, v6.16b, v5.16b
    sub v7.4s, v7.4s, v6.4s
    add x3, x10, #1872
    ld1 { v16.16b }, [x3]
    add x3, x10, #1920
    ld1 { v17.16b }, [x3]
    add x3, x10, #1936
    ld1 { v18.16b }, [x3]
    add x3, x10, #1888
    ld1 { v19.16b }, [x3]
    add x3, x10, #1952
    ld1 { v20.16b }, [x3]
    add v4.4s, v7.4s, v16.4s
    mul v4.4s, v4.4s, v17.4s
    add v4.4s, v4.4s, v18.4s
    sshr v4.4s, v4.4s, #29
    add x3, x6, #80
    st1 { v4.16b }, [x3]
    mul v6.4s, v4.4s, v19.4s
    sub v6.4s, v7.4s, v6.4s
    sshr v2.4s, v6.4s, #31
    orr v2.16b, v2.16b, v20.16b
    add x3, x6, #464
    st1 { v2.16b }, [x3]
    mul v0.4s, v6.4s, v6.4s
    mul v2.4s, v2.4s, v19.4s
    sub v2.4s, v6.4s, v2.4s
    mul v2.4s, v2.4s, v2.4s
    sub v2.4s, v2.4s, v0.4s
    shl v4.4s, v4.4s, #31
    sshr v4.4s, v4.4s, #31
    mul v5.4s, v7.4s, v17.4s
    add v5.4s, v5.4s, v18.4s
    sshr v5.4s, v5.4s, #29
    add x3, x6, #272
    st1 { v5.16b }, [x3]
    sub v6.4s, v7.4s, v16.4s
    mul v3.4s, v5.4s, v19.4s
    sub v6.4s, v6.4s, v3.4s
    sshr v3.4s, v6.4s, #31
    orr v3.16b, v3.16b, v20.16b
    add x3, x6, #656
    st1 { v3.16b }, [x3]
    mul v1.4s, v6.4s, v6.4s
    mul v3.4s, v3.4s, v19.4s
    sub v3.4s, v6.4s, v3.4s
    mul v3.4s, v3.4s, v3.4s
    sub v3.4s, v3.4s, v1.4s
    shl v5.4s, v5.4s, #31
    sshr v5.4s, v5.4s, #31
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #32
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #48
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #64
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #80
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #20
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    ld1 { v21.16b }, [x7]
    shl v21.4s, v21.4s, #20
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #992
    st1 { v16.16b }, [x3]
    add x3, x1, #1184
    st1 { v18.16b }, [x3]
    add x3, x1, #1376
    st1 { v19.16b }, [x3]
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    add x3, x10, #1968
    ld1 { v18.16b }, [x3]
    eor v19.16b, v19.16b, v19.16b
    add x3, x7, #96
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[0]
    dup v22.4s, v1.s[0]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[0]
    dup v22.4s, v5.s[0]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[0]
    dup v22.4s, v3.s[0]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x7, #112
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[1]
    dup v22.4s, v1.s[1]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[1]
    dup v22.4s, v5.s[1]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[1]
    dup v22.4s, v3.s[1]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #1952
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #128
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[2]
    dup v22.4s, v1.s[2]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[2]
    dup v22.4s, v5.s[2]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[2]
    dup v22.4s, v3.s[2]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2064
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    add x3, x7, #144
    ld1 { v20.16b }, [x3]
    dup v21.4s, v0.s[3]
    dup v22.4s, v1.s[3]
    bit v21.16b, v22.16b, v20.16b
    add v16.4s, v16.4s, v21.4s
    dup v21.4s, v4.s[3]
    dup v22.4s, v5.s[3]
    bit v21.16b, v22.16b, v20.16b
    eor v17.16b, v17.16b, v21.16b
    dup v21.4s, v2.s[3]
    dup v22.4s, v3.s[3]
    bit v21.16b, v22.16b, v20.16b
    sub v22.4s, v21.4s, v18.4s
    sshr v22.4s, v22.4s, #31
    smin v18.4s, v18.4s, v21.4s
    add x3, x10, #2080
    ld1 { v21.16b }, [x3]
    bit v19.16b, v21.16b, v22.16b
    shl v19.4s, v19.4s, #24
    mov w4, #20
    dup v21.4s, w4
    shl v21.4s, v21.4s, #24
    add v19.4s, v19.4s, v21.4s
    add x3, x7, #16
    ld1 { v21.16b }, [x3]
    shl v21.4s, v21.4s, #20
    orr v19.16b, v19.16b, v21.16b
    shl v17.4s, v17.4s, #31
    orr v19.16b, v19.16b, v17.16b
    add x3, x1, #1008
    st1 { v16.16b }, [x3]
    add x3, x1, #1200
    st1 { v18.16b }, [x3]
    add x3, x1, #1392
    st1 { v19.16b }, [x3]
    add x3, x10, #1968
    ld1 { v28.16b }, [x3]
    add x3, x10, #2032
    ld1 { v27.16b }, [x3]
    add x3, x10, #2016
    ld1 { v26.16b }, [x3]
    add x8, x10, #2416
    mov x14, #16
.Lselene_leech_cvp24_core_arm64_chk_loop:
    eor v0.16b, v0.16b, v0.16b
    add x3, x10, #2000
    ld1 { v2.16b }, [x3]
    add x3, x1, #1408
    st1 { v0.16b }, [x3]
    add x3, x1, #1424
    st1 { v28.16b }, [x3]
    add x3, x1, #1440
    st1 { v28.16b }, [x3]
    add x3, x1, #1456
    st1 { v28.16b }, [x3]
    add x3, x1, #1472
    st1 { v28.16b }, [x3]
    add x3, x1, #1536
    st1 { v0.16b }, [x3]
    add x3, x1, #1600
    st1 { v2.16b }, [x3]
    add x3, x1, #1488
    st1 { v28.16b }, [x3]
    add x3, x1, #1552
    st1 { v0.16b }, [x3]
    add x3, x1, #1616
    st1 { v2.16b }, [x3]
    add x3, x1, #1504
    st1 { v28.16b }, [x3]
    add x3, x1, #1568
    st1 { v0.16b }, [x3]
    add x3, x1, #1632
    st1 { v2.16b }, [x3]
    add x3, x1, #1520
    st1 { v28.16b }, [x3]
    add x3, x1, #1584
    st1 { v0.16b }, [x3]
    add x3, x1, #1648
    st1 { v2.16b }, [x3]
    add x16, x1, #832
    mov x15, #6
.Lselene_leech_cvp24_core_arm64_j_loop:
    ld1 { v25.16b }, [x8], #16
    ld1 { v0.16b }, [x16]
    add x3, x16, #192
    ld1 { v1.16b }, [x3]
    add x3, x16, #384
    ld1 { v2.16b }, [x3]
    add v1.4s, v0.4s, v1.4s
    tbl v16.16b, { v0.16b }, v25.16b
    tbl v17.16b, { v1.16b }, v25.16b
    tbl v18.16b, { v2.16b }, v25.16b
    add x3, x16, #16
    ld1 { v0.16b }, [x3]
    add x3, x16, #208
    ld1 { v1.16b }, [x3]
    add x3, x16, #400
    ld1 { v2.16b }, [x3]
    add v1.4s, v0.4s, v1.4s
    tbl v19.16b, { v0.16b }, v25.16b
    tbl v20.16b, { v1.16b }, v25.16b
    tbl v21.16b, { v2.16b }, v25.16b
    sshr v4.4s, v18.4s, #31
    and v5.16b, v18.16b, v27.16b
    and v6.16b, v18.16b, v26.16b
    add x3, x1, #1408
    ld1 { v0.16b }, [x3]
    add x3, x1, #1424
    ld1 { v7.16b }, [x3]
    bit v0.16b, v7.16b, v4.16b
    add v0.4s, v0.4s, v16.4s
    smin v0.4s, v0.4s, v28.4s
    add x3, x1, #1536
    ld1 { v1.16b }, [x3]
    add x3, x1, #1552
    ld1 { v7.16b }, [x3]
    bit v1.16b, v7.16b, v4.16b
    orr v1.16b, v1.16b, v5.16b
    add x3, x1, #1472
    ld1 { v2.16b }, [x3]
    add x3, x1, #1488
    ld1 { v7.16b }, [x3]
    bit v2.16b, v7.16b, v4.16b
    add v2.4s, v2.4s, v16.4s
    smin v2.4s, v2.4s, v28.4s
    add x3, x1, #1600
    ld1 { v3.16b }, [x3]
    add x3, x1, #1616
    ld1 { v7.16b }, [x3]
    bit v3.16b, v7.16b, v4.16b
    orr v3.16b, v3.16b, v5.16b
    add x3, x1, #1424
    ld1 { v22.16b }, [x3]
    add x3, x1, #1408
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v17.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1552
    ld1 { v22.16b }, [x3]
    add x3, x1, #1536
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v6.16b
    bit v3.16b, v22.16b, v23.16b
    sshr v4.4s, v21.4s, #31
    and v5.16b, v21.16b, v27.16b
    and v6.16b, v21.16b, v26.16b
    add x3, x1, #1440
    ld1 { v22.16b }, [x3]
    add x3, x1, #1456
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v19.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v0.4s
    sshr v23.4s, v23.4s, #31
    smin v0.4s, v0.4s, v22.4s
    add x3, x1, #1568
    ld1 { v22.16b }, [x3]
    add x3, x1, #1584
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v5.16b
    bit v1.16b, v22.16b, v23.16b
    add x3, x1, #1504
    ld1 { v22.16b }, [x3]
    add x3, x1, #1520
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v19.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1632
    ld1 { v22.16b }, [x3]
    add x3, x1, #1648
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v5.16b
    bit v3.16b, v22.16b, v23.16b
    add x3, x1, #1456
    ld1 { v22.16b }, [x3]
    add x3, x1, #1440
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v20.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1584
    ld1 { v22.16b }, [x3]
    add x3, x1, #1568
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v6.16b
    bit v3.16b, v22.16b, v23.16b
    add x3, x1, #1664
    st1 { v0.16b }, [x3]
    add x3, x1, #1728
    st1 { v2.16b }, [x3]
    add x3, x1, #1792
    st1 { v1.16b }, [x3]
    add x3, x1, #1856
    st1 { v3.16b }, [x3]
    sshr v4.4s, v18.4s, #31
    mvn v4.16b, v4.16b
    and v5.16b, v18.16b, v27.16b
    and v6.16b, v18.16b, v26.16b
    add x3, x1, #1408
    ld1 { v0.16b }, [x3]
    add x3, x1, #1424
    ld1 { v7.16b }, [x3]
    bit v0.16b, v7.16b, v4.16b
    add v0.4s, v0.4s, v16.4s
    smin v0.4s, v0.4s, v28.4s
    add x3, x1, #1536
    ld1 { v1.16b }, [x3]
    add x3, x1, #1552
    ld1 { v7.16b }, [x3]
    bit v1.16b, v7.16b, v4.16b
    orr v1.16b, v1.16b, v5.16b
    add x3, x1, #1472
    ld1 { v2.16b }, [x3]
    add x3, x1, #1488
    ld1 { v7.16b }, [x3]
    bit v2.16b, v7.16b, v4.16b
    add v2.4s, v2.4s, v16.4s
    smin v2.4s, v2.4s, v28.4s
    add x3, x1, #1600
    ld1 { v3.16b }, [x3]
    add x3, x1, #1616
    ld1 { v7.16b }, [x3]
    bit v3.16b, v7.16b, v4.16b
    orr v3.16b, v3.16b, v5.16b
    add x3, x1, #1424
    ld1 { v22.16b }, [x3]
    add x3, x1, #1408
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v17.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1552
    ld1 { v22.16b }, [x3]
    add x3, x1, #1536
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v6.16b
    bit v3.16b, v22.16b, v23.16b
    sshr v4.4s, v21.4s, #31
    mvn v4.16b, v4.16b
    and v5.16b, v21.16b, v27.16b
    and v6.16b, v21.16b, v26.16b
    add x3, x1, #1440
    ld1 { v22.16b }, [x3]
    add x3, x1, #1456
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v19.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v0.4s
    sshr v23.4s, v23.4s, #31
    smin v0.4s, v0.4s, v22.4s
    add x3, x1, #1568
    ld1 { v22.16b }, [x3]
    add x3, x1, #1584
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v5.16b
    bit v1.16b, v22.16b, v23.16b
    add x3, x1, #1504
    ld1 { v22.16b }, [x3]
    add x3, x1, #1520
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v19.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1632
    ld1 { v22.16b }, [x3]
    add x3, x1, #1648
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v5.16b
    bit v3.16b, v22.16b, v23.16b
    add x3, x1, #1456
    ld1 { v22.16b }, [x3]
    add x3, x1, #1440
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v20.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1584
    ld1 { v22.16b }, [x3]
    add x3, x1, #1568
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v6.16b
    bit v3.16b, v22.16b, v23.16b
    add x3, x1, #1680
    st1 { v0.16b }, [x3]
    add x3, x1, #1744
    st1 { v2.16b }, [x3]
    add x3, x1, #1808
    st1 { v1.16b }, [x3]
    add x3, x1, #1872
    st1 { v3.16b }, [x3]
    sshr v4.4s, v18.4s, #31
    and v5.16b, v18.16b, v27.16b
    and v6.16b, v18.16b, v26.16b
    add x3, x1, #1440
    ld1 { v0.16b }, [x3]
    add x3, x1, #1456
    ld1 { v7.16b }, [x3]
    bit v0.16b, v7.16b, v4.16b
    add v0.4s, v0.4s, v16.4s
    smin v0.4s, v0.4s, v28.4s
    add x3, x1, #1568
    ld1 { v1.16b }, [x3]
    add x3, x1, #1584
    ld1 { v7.16b }, [x3]
    bit v1.16b, v7.16b, v4.16b
    orr v1.16b, v1.16b, v5.16b
    add x3, x1, #1504
    ld1 { v2.16b }, [x3]
    add x3, x1, #1520
    ld1 { v7.16b }, [x3]
    bit v2.16b, v7.16b, v4.16b
    add v2.4s, v2.4s, v16.4s
    smin v2.4s, v2.4s, v28.4s
    add x3, x1, #1632
    ld1 { v3.16b }, [x3]
    add x3, x1, #1648
    ld1 { v7.16b }, [x3]
    bit v3.16b, v7.16b, v4.16b
    orr v3.16b, v3.16b, v5.16b
    add x3, x1, #1456
    ld1 { v22.16b }, [x3]
    add x3, x1, #1440
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v17.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1584
    ld1 { v22.16b }, [x3]
    add x3, x1, #1568
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v6.16b
    bit v3.16b, v22.16b, v23.16b
    sshr v4.4s, v21.4s, #31
    and v5.16b, v21.16b, v27.16b
    and v6.16b, v21.16b, v26.16b
    add x3, x1, #1408
    ld1 { v22.16b }, [x3]
    add x3, x1, #1424
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v19.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v0.4s
    sshr v23.4s, v23.4s, #31
    smin v0.4s, v0.4s, v22.4s
    add x3, x1, #1536
    ld1 { v22.16b }, [x3]
    add x3, x1, #1552
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v5.16b
    bit v1.16b, v22.16b, v23.16b
    add x3, x1, #1472
    ld1 { v22.16b }, [x3]
    add x3, x1, #1488
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v19.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1600
    ld1 { v22.16b }, [x3]
    add x3, x1, #1616
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v5.16b
    bit v3.16b, v22.16b, v23.16b
    add x3, x1, #1424
    ld1 { v22.16b }, [x3]
    add x3, x1, #1408
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v20.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1552
    ld1 { v22.16b }, [x3]
    add x3, x1, #1536
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v6.16b
    bit v3.16b, v22.16b, v23.16b
    add x3, x1, #1696
    st1 { v0.16b }, [x3]
    add x3, x1, #1760
    st1 { v2.16b }, [x3]
    add x3, x1, #1824
    st1 { v1.16b }, [x3]
    add x3, x1, #1888
    st1 { v3.16b }, [x3]
    sshr v4.4s, v18.4s, #31
    mvn v4.16b, v4.16b
    and v5.16b, v18.16b, v27.16b
    and v6.16b, v18.16b, v26.16b
    add x3, x1, #1440
    ld1 { v0.16b }, [x3]
    add x3, x1, #1456
    ld1 { v7.16b }, [x3]
    bit v0.16b, v7.16b, v4.16b
    add v0.4s, v0.4s, v16.4s
    smin v0.4s, v0.4s, v28.4s
    add x3, x1, #1568
    ld1 { v1.16b }, [x3]
    add x3, x1, #1584
    ld1 { v7.16b }, [x3]
    bit v1.16b, v7.16b, v4.16b
    orr v1.16b, v1.16b, v5.16b
    add x3, x1, #1504
    ld1 { v2.16b }, [x3]
    add x3, x1, #1520
    ld1 { v7.16b }, [x3]
    bit v2.16b, v7.16b, v4.16b
    add v2.4s, v2.4s, v16.4s
    smin v2.4s, v2.4s, v28.4s
    add x3, x1, #1632
    ld1 { v3.16b }, [x3]
    add x3, x1, #1648
    ld1 { v7.16b }, [x3]
    bit v3.16b, v7.16b, v4.16b
    orr v3.16b, v3.16b, v5.16b
    add x3, x1, #1456
    ld1 { v22.16b }, [x3]
    add x3, x1, #1440
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v17.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1584
    ld1 { v22.16b }, [x3]
    add x3, x1, #1568
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v6.16b
    bit v3.16b, v22.16b, v23.16b
    sshr v4.4s, v21.4s, #31
    mvn v4.16b, v4.16b
    and v5.16b, v21.16b, v27.16b
    and v6.16b, v21.16b, v26.16b
    add x3, x1, #1408
    ld1 { v22.16b }, [x3]
    add x3, x1, #1424
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v19.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v0.4s
    sshr v23.4s, v23.4s, #31
    smin v0.4s, v0.4s, v22.4s
    add x3, x1, #1536
    ld1 { v22.16b }, [x3]
    add x3, x1, #1552
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v5.16b
    bit v1.16b, v22.16b, v23.16b
    add x3, x1, #1472
    ld1 { v22.16b }, [x3]
    add x3, x1, #1488
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v19.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1600
    ld1 { v22.16b }, [x3]
    add x3, x1, #1616
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v5.16b
    bit v3.16b, v22.16b, v23.16b
    add x3, x1, #1424
    ld1 { v22.16b }, [x3]
    add x3, x1, #1408
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    add v22.4s, v22.4s, v20.4s
    smin v22.4s, v22.4s, v28.4s
    sub v23.4s, v22.4s, v2.4s
    sshr v23.4s, v23.4s, #31
    smin v2.4s, v2.4s, v22.4s
    add x3, x1, #1552
    ld1 { v22.16b }, [x3]
    add x3, x1, #1536
    ld1 { v7.16b }, [x3]
    bit v22.16b, v7.16b, v4.16b
    orr v22.16b, v22.16b, v6.16b
    bit v3.16b, v22.16b, v23.16b
    add x3, x1, #1712
    st1 { v0.16b }, [x3]
    add x3, x1, #1776
    st1 { v2.16b }, [x3]
    add x3, x1, #1840
    st1 { v1.16b }, [x3]
    add x3, x1, #1904
    st1 { v3.16b }, [x3]
    add x4, x1, #1664
    add x5, x1, #1408
    ld1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x5], #64
    ld1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x5], #64
    ld1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x5], #64
    ld1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x5], #64
    add x16, x16, #32
    subs x15, x15, #1
    b.ne .Lselene_leech_cvp24_core_arm64_j_loop
    dup v1.4s, w13
    add x3, x10, #3952
    ld1 { v2.16b }, [x3]
    add v1.4s, v1.4s, v2.4s
    lsl x17, x12, #1
    orr x17, x17, x11
    lsl x17, x17, #4
    add x17, x1, x17
    add x3, x17, #1408
    ld1 { v0.16b }, [x3]
    add x3, x17, #1536
    ld1 { v2.16b }, [x3]
    add x3, x10, #2000
    ld1 { v3.16b }, [x3]
    orr v2.16b, v2.16b, v3.16b
    sub v4.4s, v0.4s, v29.4s
    sshr v4.4s, v4.4s, #31
    cmeq v5.4s, v0.4s, v29.4s
    sub v6.4s, v1.4s, v30.4s
    sshr v6.4s, v6.4s, #31
    and v5.16b, v5.16b, v6.16b
    orr v4.16b, v4.16b, v5.16b
    bit v29.16b, v0.16b, v4.16b
    bit v30.16b, v1.16b, v4.16b
    bit v31.16b, v2.16b, v4.16b
    add x3, x10, #1952
    ld1 { v3.16b }, [x3]
    add v1.4s, v1.4s, v3.4s
    add x3, x17, #1472
    ld1 { v0.16b }, [x3]
    add x3, x17, #1600
    ld1 { v2.16b }, [x3]
    sub v4.4s, v0.4s, v29.4s
    sshr v4.4s, v4.4s, #31
    cmeq v5.4s, v0.4s, v29.4s
    sub v6.4s, v1.4s, v30.4s
    sshr v6.4s, v6.4s, #31
    and v5.16b, v5.16b, v6.16b
    orr v4.16b, v4.16b, v5.16b
    bit v29.16b, v0.16b, v4.16b
    bit v30.16b, v1.16b, v4.16b
    bit v31.16b, v2.16b, v4.16b
    add x13, x13, #8
    subs x14, x14, #1
    b.ne .Lselene_leech_cvp24_core_arm64_chk_loop
    add x12, x12, #1
    cmp x12, #2
    b.ne .Lselene_leech_cvp24_core_arm64_pcol_loop
    add x11, x11, #1
    cmp x11, #2
    b.ne .Lselene_leech_cvp24_core_arm64_m_loop
    ext v0.16b, v29.16b, v29.16b, #8
    ext v1.16b, v30.16b, v30.16b, #8
    ext v2.16b, v31.16b, v31.16b, #8
    sub v4.4s, v0.4s, v29.4s
    sshr v4.4s, v4.4s, #31
    cmeq v5.4s, v0.4s, v29.4s
    sub v6.4s, v1.4s, v30.4s
    sshr v6.4s, v6.4s, #31
    and v5.16b, v5.16b, v6.16b
    orr v4.16b, v4.16b, v5.16b
    bit v29.16b, v0.16b, v4.16b
    bit v30.16b, v1.16b, v4.16b
    bit v31.16b, v2.16b, v4.16b
    rev64 v0.4s, v29.4s
    rev64 v1.4s, v30.4s
    rev64 v2.4s, v31.4s
    sub v4.4s, v0.4s, v29.4s
    sshr v4.4s, v4.4s, #31
    cmeq v5.4s, v0.4s, v29.4s
    sub v6.4s, v1.4s, v30.4s
    sshr v6.4s, v6.4s, #31
    and v5.16b, v5.16b, v6.16b
    orr v4.16b, v4.16b, v5.16b
    bit v29.16b, v0.16b, v4.16b
    bit v30.16b, v1.16b, v4.16b
    bit v31.16b, v2.16b, v4.16b
    umov w2, v29.s[0]
    str w2, [x1, #780]
    umov w3, v30.s[0]
    lsr w3, w3, #8
    and w3, w3, #0x1
    str w3, [x1, #768]
    umov w4, v31.s[0]
    and w5, w4, #0xffffff
    str w5, [x1, #772]
    asr w4, w4, #24
    str w4, [x1, #776]
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    add x4, x1, #784
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b, v1.16b, v2.16b, v3.16b }, [x4], #64
    st1 { v0.16b }, [x4], #16
    st1 { v0.16b }, [x4], #16
    st1 { v0.16b }, [x4]
    eor v0.16b, v0.16b, v0.16b
    eor v1.16b, v1.16b, v1.16b
    eor v2.16b, v2.16b, v2.16b
    eor v3.16b, v3.16b, v3.16b
    eor v4.16b, v4.16b, v4.16b
    eor v5.16b, v5.16b, v5.16b
    eor v6.16b, v6.16b, v6.16b
    eor v7.16b, v7.16b, v7.16b
    eor v16.16b, v16.16b, v16.16b
    eor v17.16b, v17.16b, v17.16b
    eor v18.16b, v18.16b, v18.16b
    eor v19.16b, v19.16b, v19.16b
    eor v20.16b, v20.16b, v20.16b
    eor v21.16b, v21.16b, v21.16b
    eor v22.16b, v22.16b, v22.16b
    eor v23.16b, v23.16b, v23.16b
    eor v25.16b, v25.16b, v25.16b
    eor v26.16b, v26.16b, v26.16b
    eor v27.16b, v27.16b, v27.16b
    eor v28.16b, v28.16b, v28.16b
    eor v29.16b, v29.16b, v29.16b
    eor v30.16b, v30.16b, v30.16b
    eor v31.16b, v31.16b, v31.16b
    mov x0, xzr
    mov x1, xzr
    mov x2, xzr
    mov x3, xzr
    mov x4, xzr
    mov x5, xzr
    mov x6, xzr
    mov x7, xzr
    mov x8, xzr
    mov x10, xzr
    mov x11, xzr
    mov x12, xzr
    mov x13, xzr
    mov x14, xzr
    mov x15, xzr
    mov x16, xzr
    mov x17, xzr
    ret
SELENE_FUNC_END(selene_leech_cvp24_core_arm64)

#endif /* __aarch64__ || __arm64__ || _M_ARM64 */

#if defined(__ELF__)
#if defined(__aarch64__)
.pushsection .note.gnu.property, "a"
.p2align 3
.long 4
.long 16
.long 5
.asciz "GNU"
.long 0xc0000000
.long 4
.long 3
.long 0
.popsection
#endif
.section .note.GNU-stack,"",%progbits
#endif
