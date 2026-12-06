	.file	"optbench.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.type	cmp, @function
cmp:
	endbr64
	movsd	xmm0, QWORD PTR [rdi]
	movsd	xmm1, QWORD PTR [rsi]
	xor	eax, eax
	comisd	xmm0, xmm1
	seta	al
	xor	edx, edx
	comisd	xmm1, xmm0
	seta	dl
	sub	eax, edx
	ret
	.size	cmp, .-cmp
	.p2align 4
	.globl	add_arrays
	.type	add_arrays, @function
add_arrays:
	endbr64
	mov	r8, rdx
	test	rcx, rcx
	je	.L3
	xor	eax, eax
	.p2align 5
	.p2align 4
	.p2align 3
.L5:
	mov	edx, DWORD PTR [r8+rax*4]
	add	edx, DWORD PTR [rsi+rax*4]
	mov	DWORD PTR [rdi+rax*4], edx
	add	rax, 1
	cmp	rcx, rax
	jne	.L5
.L3:
	ret
	.size	add_arrays, .-add_arrays
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC5:
	.string	"%.4f\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	push	r14
	mov	ecx, 4
	push	r13
	movd	xmm2, ecx
	push	r12
	pshufd	xmm2, xmm2, 0
	push	rbp
	push	rbx
	lea	rbx, b[rip]
	sub	rsp, 80
	movdqa	xmm0, XMMWORD PTR .LC0[rip]
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 72[rsp], rax
	xor	eax, eax
	.p2align 6
	.p2align 4
	.p2align 3
.L11:
	movdqa	xmm1, xmm0
	lea	rdx, c[rip]
	movaps	XMMWORD PTR [rbx+rax], xmm0
	paddd	xmm0, xmm2
	pslld	xmm1, 1
	movaps	XMMWORD PTR [rdx+rax], xmm1
	add	rax, 16
	cmp	rax, 4000000
	jne	.L11
	mov	ecx, 1000000
	mov	rsi, rbx
	lea	r14, 32[rsp]
	lea	rdi, a[rip]
	lea	r12, 72[rsp]
	call	add_arrays
	lea	rbp, 16[rsp]
.L12:
	mov	rsi, rbp
	mov	edi, 1
	add	r14, 8
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	mov	rsi, rbx
	cvtsi2sd	xmm0, QWORD PTR 24[rsp]
	mulsd	xmm0, QWORD PTR .LC2[rip]
	cvtsi2sd	xmm1, QWORD PTR 16[rsp]
	mov	ecx, 1000000
	lea	rdx, c[rip]
	lea	rdi, a[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	add_arrays
	mov	rsi, rbp
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 24[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC2[rip]
	cvtsi2sd	xmm1, QWORD PTR 16[rsp]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR -8[r14], xmm0
	cmp	r14, r12
	jne	.L12
	mov	eax, DWORD PTR a[rip+3999996]
	mov	esi, 5
	lea	rdi, 32[rsp]
	lea	rcx, cmp[rip]
	mov	edx, 8
	mov	DWORD PTR sink[rip], eax
	call	qsort@PLT
	mov	edi, 2
	mov	eax, 1
	movsd	xmm0, QWORD PTR .LC3[rip]
	lea	rsi, .LC5[rip]
	mulsd	xmm0, QWORD PTR 48[rsp]
	divsd	xmm0, QWORD PTR .LC4[rip]
	call	__printf_chk@PLT
	mov	rax, QWORD PTR 72[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L17
	add	rsp, 80
	xor	eax, eax
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	ret
.L17:
	call	__stack_chk_fail@PLT
	.size	main, .-main
	.globl	sink
	.bss
	.align 4
	.type	sink, @object
	.size	sink, 4
sink:
	.zero	4
	.globl	c
	.align 32
	.type	c, @object
	.size	c, 4000000
c:
	.zero	4000000
	.globl	b
	.align 32
	.type	b, @object
	.size	b, 4000000
b:
	.zero	4000000
	.globl	a
	.align 32
	.type	a, @object
	.size	a, 4000000
a:
	.zero	4000000
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.long	0
	.long	1
	.long	2
	.long	3
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC2:
	.long	-400107883
	.long	1041313291
	.align 8
.LC3:
	.long	0
	.long	1104006501
	.align 8
.LC4:
	.long	0
	.long	1093567616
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
