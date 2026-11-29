	.file	"fma.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	madd
	.type	madd, @function
madd:
	endbr64
	mulss	xmm0, xmm1
	addss	xmm0, xmm2
	ret
	.size	madd, .-madd
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC3:
	.string	"a*b+c = %.9g (%a)\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	sub	rsp, 24
	mov	edi, 2
	mov	eax, 2
	movss	xmm0, DWORD PTR .LC0[rip]
	lea	rsi, .LC3[rip]
	movss	DWORD PTR 4[rsp], xmm0
	movss	xmm0, DWORD PTR .LC1[rip]
	movss	DWORD PTR 8[rsp], xmm0
	movss	xmm0, DWORD PTR .LC2[rip]
	movss	DWORD PTR 12[rsp], xmm0
	movss	xmm2, DWORD PTR 12[rsp]
	movss	xmm1, DWORD PTR 8[rsp]
	movss	xmm0, DWORD PTR 4[rsp]
	call	madd
	pxor	xmm1, xmm1
	cvtss2sd	xmm1, xmm0
	movapd	xmm0, xmm1
	call	__printf_chk@PLT
	xor	eax, eax
	add	rsp, 24
	ret
	.size	main, .-main
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC0:
	.long	1065353217
	.align 4
.LC1:
	.long	1065353214
	.align 4
.LC2:
	.long	-1082130432
	.ident	"GCC: (Ubuntu 15.2.0-16ubuntu1) 15.2.0"
	.section	.note.GNU-stack,"",@progbits
	.section	.note.gnu.property,"a"
	.align 8
	.long	1f - 0f
	.long	4f - 1f
	.long	5
0:
	.string	"GNU"
1:
	.align 8
	.long	0xc0000002
	.long	3f - 2f
2:
	.long	0x3
3:
	.align 8
4:
