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
	.type	add_arrays.constprop.0, @function
add_arrays.constprop.0:
	xor	eax, eax
	lea	rsi, a[rip]
	lea	rcx, c[rip]
	lea	rdx, b[rip]
	.p2align 5
	.p2align 4
	.p2align 3
.L4:
	movdqa	xmm0, XMMWORD PTR [rcx+rax]
	paddd	xmm0, XMMWORD PTR [rdx+rax]
	movaps	XMMWORD PTR [rsi+rax], xmm0
	add	rax, 16
	cmp	rax, 4000000
	jne	.L4
	ret
	.size	add_arrays.constprop.0, .-add_arrays.constprop.0
	.p2align 4
	.globl	add_arrays
	.type	add_arrays, @function
add_arrays:
	endbr64
	mov	r8, rdx
	mov	rdx, rcx
	test	rcx, rcx
	je	.L6
	cmp	rcx, 1
	je	.L17
	lea	rax, -4[rdi]
	mov	rcx, rax
	sub	rcx, rsi
	cmp	rcx, 8
	jbe	.L17
	sub	rax, r8
	cmp	rax, 8
	jbe	.L17
	lea	rax, -1[rdx]
	cmp	rax, 2
	jbe	.L18
	mov	rcx, rdx
	xor	eax, eax
	shr	rcx, 2
	sal	rcx, 4
	.p2align 5
	.p2align 4
	.p2align 3
.L10:
	movdqu	xmm0, XMMWORD PTR [rsi+rax]
	movdqu	xmm2, XMMWORD PTR [r8+rax]
	paddd	xmm0, xmm2
	movups	XMMWORD PTR [rdi+rax], xmm0
	add	rax, 16
	cmp	rax, rcx
	jne	.L10
	test	dl, 3
	je	.L6
	mov	rax, rdx
	and	rax, -4
	sub	rdx, rax
	cmp	rdx, 1
	je	.L12
.L9:
	movq	xmm0, QWORD PTR [rsi+rax*4]
	movq	xmm1, QWORD PTR [r8+rax*4]
	paddd	xmm0, xmm1
	movq	QWORD PTR [rdi+rax*4], xmm0
	test	dl, 1
	je	.L6
	and	rdx, -2
	add	rax, rdx
.L12:
	mov	edx, DWORD PTR [r8+rax*4]
	add	edx, DWORD PTR [rsi+rax*4]
	mov	DWORD PTR [rdi+rax*4], edx
	ret
	.p2align 4,,10
	.p2align 3
.L17:
	xor	eax, eax
	.p2align 5
	.p2align 4
	.p2align 3
.L14:
	mov	ecx, DWORD PTR [r8+rax*4]
	add	ecx, DWORD PTR [rsi+rax*4]
	mov	DWORD PTR [rdi+rax*4], ecx
	add	rax, 1
	cmp	rdx, rax
	jne	.L14
.L6:
	ret
.L18:
	xor	eax, eax
	jmp	.L9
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
	push	r13
	lea	rcx, b[rip]
	lea	rdx, c[rip]
	push	r12
	push	rbp
	push	rbx
	mov	ebx, 4
	movd	xmm2, ebx
	pshufd	xmm2, xmm2, 0
	sub	rsp, 88
	movdqa	xmm0, XMMWORD PTR .LC0[rip]
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 72[rsp], rax
	xor	eax, eax
	.p2align 6
	.p2align 4
	.p2align 3
.L40:
	movdqa	xmm1, xmm0
	movaps	XMMWORD PTR [rcx+rax], xmm0
	paddd	xmm0, xmm2
	pslld	xmm1, 1
	movaps	XMMWORD PTR [rdx+rax], xmm1
	add	rax, 16
	cmp	rax, 4000000
	jne	.L40
	call	add_arrays.constprop.0
	lea	r13, 32[rsp]
	lea	rbp, 72[rsp]
.L41:
	lea	rsi, 16[rsp]
	mov	edi, 1
	add	r13, 8
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 24[rsp]
	mulsd	xmm0, QWORD PTR .LC2[rip]
	cvtsi2sd	xmm1, QWORD PTR 16[rsp]
	mov	edi, 1
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	add_arrays.constprop.0
	lea	rsi, 16[rsp]
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 24[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC2[rip]
	cvtsi2sd	xmm1, QWORD PTR 16[rsp]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR -8[r13], xmm0
	cmp	rbp, r13
	jne	.L41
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
	jne	.L46
	add	rsp, 88
	xor	eax, eax
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	ret
.L46:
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
