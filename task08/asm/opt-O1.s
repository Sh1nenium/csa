	.file	"optbench.c"
	.intel_syntax noprefix
	.text
	.type	cmp, @function
cmp:
	endbr64
	movsd	xmm0, QWORD PTR [rdi]
	movsd	xmm1, QWORD PTR [rsi]
	comisd	xmm0, xmm1
	seta	al
	movzx	eax, al
	comisd	xmm1, xmm0
	seta	dl
	movzx	edx, dl
	sub	eax, edx
	ret
	.size	cmp, .-cmp
	.type	now, @function
now:
	sub	rsp, 40
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 24[rsp], rax
	xor	eax, eax
	mov	rsi, rsp
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 8[rsp]
	mulsd	xmm0, QWORD PTR .LC0[rip]
	pxor	xmm1, xmm1
	cvtsi2sd	xmm1, QWORD PTR [rsp]
	addsd	xmm0, xmm1
	mov	rax, QWORD PTR 24[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L5
	add	rsp, 40
	ret
.L5:
	call	__stack_chk_fail@PLT
	.size	now, .-now
	.globl	add_arrays
	.type	add_arrays, @function
add_arrays:
	endbr64
	test	rcx, rcx
	je	.L6
	mov	eax, 0
	.p2align 5
.L8:
	mov	r8d, DWORD PTR [rdx+rax*4]
	add	r8d, DWORD PTR [rsi+rax*4]
	mov	DWORD PTR [rdi+rax*4], r8d
	add	rax, 1
	cmp	rcx, rax
	jne	.L8
.L6:
	ret
	.size	add_arrays, .-add_arrays
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC3:
	.string	"%.4f\n"
	.text
	.globl	main
	.type	main, @function
main:
	endbr64
	push	r14
	push	r13
	push	r12
	push	rbp
	push	rbx
	sub	rsp, 64
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 56[rsp], rax
	xor	eax, eax
	lea	rsi, b[rip]
	lea	rcx, c[rip]
	.p2align 5
.L11:
	mov	DWORD PTR [rsi+rax*4], eax
	lea	edx, [rax+rax]
	mov	DWORD PTR [rcx+rax*4], edx
	add	rax, 1
	cmp	rax, 1000000
	jne	.L11
	mov	ecx, 1000000
	lea	rdx, c[rip]
	lea	rsi, b[rip]
	lea	rdi, a[rip]
	call	add_arrays
	lea	rbx, 16[rsp]
	lea	r14, 56[rsp]
	lea	r13, c[rip]
	lea	r12, b[rip]
	lea	rbp, a[rip]
.L12:
	call	now
	movsd	QWORD PTR 8[rsp], xmm0
	mov	ecx, 1000000
	mov	rdx, r13
	mov	rsi, r12
	mov	rdi, rbp
	call	add_arrays
	call	now
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [rbx], xmm0
	add	rbx, 8
	cmp	rbx, r14
	jne	.L12
	mov	eax, DWORD PTR a[rip+3999996]
	mov	DWORD PTR sink[rip], eax
	lea	rdi, 16[rsp]
	lea	rcx, cmp[rip]
	mov	edx, 8
	mov	esi, 5
	call	qsort@PLT
	movsd	xmm0, QWORD PTR .LC1[rip]
	mulsd	xmm0, QWORD PTR 32[rsp]
	divsd	xmm0, QWORD PTR .LC2[rip]
	lea	rsi, .LC3[rip]
	mov	edi, 2
	mov	eax, 1
	call	__printf_chk@PLT
	mov	rax, QWORD PTR 56[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L17
	mov	eax, 0
	add	rsp, 64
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
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	-400107883
	.long	1041313291
	.align 8
.LC1:
	.long	0
	.long	1104006501
	.align 8
.LC2:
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
