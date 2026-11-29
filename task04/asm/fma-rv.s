	.file	"fma.c"
	.option pic
	.attribute arch, "rv64i2p1_m2p0_a2p1_f2p2_d2p2_c2p0_zicsr2p0_zifencei2p0_zmmul1p0_zaamo1p0_zalrsc1p0_zca1p0_zcd1p0"
	.attribute unaligned_access, 0
	.attribute stack_align, 16
	.text
	.align	1
	.globl	madd
	.type	madd, @function
madd:
.LFB23:
	.cfi_startproc
	fmadd.s	fa0,fa0,fa1,fa2
	ret
	.cfi_endproc
.LFE23:
	.size	madd, .-madd
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align	3
.LC3:
	.string	"a*b+c = %.9g (%a)\n"
	.section	.text.startup,"ax",@progbits
	.align	1
	.globl	main
	.type	main, @function
main:
.LFB24:
	.cfi_startproc
	flw	fa3,.LC0,a5
	flw	fa4,.LC1,a5
	addi	sp,sp,-32
	.cfi_def_cfa_offset 32
	flw	fa5,.LC2,a5
	fsw	fa3,4(sp)
	fsw	fa4,8(sp)
	fsw	fa5,12(sp)
	flw	fa0,4(sp)
	flw	fa1,8(sp)
	flw	fa2,12(sp)
	sd	ra,24(sp)
	.cfi_offset 1, -8
	call	madd
	fcvt.d.s	fa5,fa0
	lla	a1,.LC3
	li	a0,2
	fmv.x.d	a3,fa5
	fmv.x.d	a2,fa5
	call	__printf_chk@plt
	ld	ra,24(sp)
	.cfi_restore 1
	li	a0,0
	addi	sp,sp,32
	.cfi_def_cfa_offset 0
	jr	ra
	.cfi_endproc
.LFE24:
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.align	2
.LC0:
	.word	1065353217
	.align	2
.LC1:
	.word	1065353214
	.align	2
.LC2:
	.word	-1082130432
	.ident	"GCC: (Ubuntu 15.2.0-16ubuntu1) 15.2.0"
	.section	.note.GNU-stack,"",@progbits
