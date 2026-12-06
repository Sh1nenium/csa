	.file	"f_pgo.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.type	cmp_d, @function
cmp_d:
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
	.size	cmp_d, .-cmp_d
	.p2align 4
	.type	sum_if.constprop.0, @function
sum_if.constprop.0:
	movd	xmm7, esi
	lea	rax, 4000000[rdi]
	pxor	xmm2, xmm2
	pshufd	xmm7, xmm7, 0
	.p2align 4
	.p2align 3
.L4:
	movdqu	xmm0, XMMWORD PTR [rdi]
	movdqa	xmm1, xmm7
	add	rdi, 16
	pcmpgtd	xmm1, xmm0
	movdqa	xmm4, xmm0
	movdqa	xmm3, xmm0
	psrad	xmm4, 31
	punpckldq	xmm3, xmm4
	punpckhdq	xmm0, xmm4
	movdqa	xmm5, xmm1
	movdqa	xmm6, xmm1
	psrad	xmm5, 31
	punpckldq	xmm6, xmm5
	punpckhdq	xmm1, xmm5
	pand	xmm3, xmm6
	pand	xmm0, xmm1
	paddq	xmm2, xmm3
	paddq	xmm2, xmm0
	cmp	rdi, rax
	jne	.L4
	movdqa	xmm0, xmm2
	psrldq	xmm0, 8
	paddq	xmm2, xmm0
	movq	rax, xmm2
	ret
	.size	sum_if.constprop.0, .-sum_if.constprop.0
	.p2align 4
	.globl	sum_if
	.type	sum_if, @function
sum_if:
	endbr64
	mov	ecx, edx
	test	rsi, rsi
	je	.L16
	lea	rax, -1[rsi]
	cmp	rax, 2
	jbe	.L17
	movd	xmm7, edx
	mov	rdx, rsi
	pxor	xmm2, xmm2
	mov	rax, rdi
	shr	rdx, 2
	pshufd	xmm7, xmm7, 0
	sal	rdx, 4
	add	rdx, rdi
	.p2align 4
	.p2align 3
.L9:
	movdqu	xmm0, XMMWORD PTR [rax]
	movdqa	xmm1, xmm7
	add	rax, 16
	pcmpgtd	xmm1, xmm0
	movdqa	xmm4, xmm0
	movdqa	xmm3, xmm0
	psrad	xmm4, 31
	punpckldq	xmm3, xmm4
	punpckhdq	xmm0, xmm4
	movdqa	xmm5, xmm1
	movdqa	xmm6, xmm1
	psrad	xmm5, 31
	punpckldq	xmm6, xmm5
	punpckhdq	xmm1, xmm5
	pand	xmm3, xmm6
	pand	xmm0, xmm1
	paddq	xmm2, xmm3
	paddq	xmm2, xmm0
	cmp	rdx, rax
	jne	.L9
	movdqa	xmm0, xmm2
	psrldq	xmm0, 8
	paddq	xmm2, xmm0
	movq	rax, xmm2
	test	sil, 3
	je	.L6
	mov	rdx, rsi
	and	rdx, -4
.L8:
	movsxd	r8, DWORD PTR [rdi+rdx*4]
	mov	r9, r8
	add	r8, rax
	cmp	r9d, ecx
	cmovl	rax, r8
	lea	r8, 1[rdx]
	cmp	r8, rsi
	jnb	.L6
	movsxd	r8, DWORD PTR 4[rdi+rdx*4]
	mov	r9, r8
	add	r8, rax
	cmp	r9d, ecx
	cmovl	rax, r8
	lea	r8, 2[rdx]
	cmp	r8, rsi
	jnb	.L6
	movsxd	rdx, DWORD PTR 8[rdi+rdx*4]
	mov	rsi, rdx
	add	rdx, rax
	cmp	ecx, esi
	cmovg	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	xor	eax, eax
.L6:
	ret
.L17:
	xor	edx, edx
	xor	eax, eax
	jmp	.L8
	.size	sum_if, .-sum_if
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC3:
	.string	"%d,%.4f,%.4f\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	push	r15
	mov	ecx, 18
	xor	r9d, r9d
	mov	r8d, -1
	push	r14
	xor	edx, edx
	push	r13
	push	r12
	push	rbp
	mov	rbp, rsi
	push	rbx
	mov	ebx, edi
	sub	rsp, 328
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 312[rsp], rax
	xor	eax, eax
	lea	rdi, 48[rsp]
	lea	rsi, 48[rsp]
	rep stosq
	mov	ecx, -1
	mov	edi, 298
	mov	DWORD PTR 52[rsp], 144
	mov	QWORD PTR 56[rsp], 5
	mov	BYTE PTR 88[rsp], 96
	call	syscall@PLT
	mov	DWORD PTR 20[rsp], 50
	mov	DWORD PTR pf_fd[rip], eax
	mov	r14d, eax
	cmp	ebx, 1
	jle	.L23
	mov	rdi, QWORD PTR 8[rbp]
	mov	edx, 10
	xor	esi, esi
	call	__isoc23_strtol@PLT
	mov	DWORD PTR 20[rsp], eax
.L23:
	mov	edi, 4000000
	call	malloc@PLT
	mov	rdx, QWORD PTR rng[rip]
	mov	r15, rax
	mov	rsi, rax
	lea	rdi, 4000000[rax]
	.p2align 4
	.p2align 3
.L24:
	mov	rax, rdx
	add	rsi, 4
	sal	rax, 13
	xor	rdx, rax
	mov	rax, rdx
	shr	rax, 7
	xor	rax, rdx
	mov	rdx, rax
	sal	rdx, 17
	xor	rdx, rax
	mov	r8, rdx
	shr	r8, 32
	imul	rax, r8, 1374389535
	shr	rax, 37
	imul	eax, eax, 100
	sub	r8d, eax
	mov	DWORD PTR -4[rsi], r8d
	cmp	rdi, rsi
	jne	.L24
	mov	esi, DWORD PTR 20[rsp]
	mov	rdi, r15
	mov	QWORD PTR rng[rip], rdx
	call	sum_if.constprop.0
	mov	QWORD PTR sink[rip], rax
	lea	rax, 256[rsp]
	mov	QWORD PTR 40[rsp], rax
	mov	rbx, rax
	lea	rax, 192[rsp]
	mov	QWORD PTR 32[rsp], rax
	mov	r13, rax
	lea	rax, 312[rsp]
	mov	QWORD PTR 24[rsp], rax
	jmp	.L32
	.p2align 4,,10
	.p2align 3
.L26:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r14d
	call	read@PLT
	cmp	rax, 8
	jne	.L28
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, rbp
	js	.L29
.L39:
	pxor	xmm0, xmm0
	add	rbx, 8
	cvtsi2sd	xmm0, rax
	movsd	QWORD PTR -8[rbx], xmm0
	cmp	QWORD PTR 24[rsp], rbx
	je	.L31
.L40:
	mov	r14d, DWORD PTR pf_fd[rip]
	add	r13, 8
.L32:
	mov	QWORD PTR 48[rsp], 0
	xor	ebp, ebp
	test	r14d, r14d
	js	.L25
	mov	edi, r14d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r14d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	rbp, QWORD PTR 48[rsp]
.L25:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	mov	rdi, r15
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC0[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, DWORD PTR 20[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	sum_if.constprop.0
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC0[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR 0[r13], xmm0
	test	r14d, r14d
	jns	.L26
.L28:
	xor	eax, eax
	sub	rax, rbp
	jns	.L39
.L29:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	add	rbx, 8
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	movsd	QWORD PTR -8[rbx], xmm0
	cmp	QWORD PTR 24[rsp], rbx
	jne	.L40
.L31:
	mov	rdi, QWORD PTR 32[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	call	qsort@PLT
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC1[rip]
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mulsd	xmm0, QWORD PTR 216[rsp]
	divsd	xmm0, QWORD PTR .LC2[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	movsd	xmm0, QWORD PTR 8[rsp]
	mov	edx, DWORD PTR 20[rsp]
	lea	rsi, .LC3[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	divsd	xmm1, QWORD PTR .LC2[rip]
	call	__printf_chk@PLT
	mov	rax, QWORD PTR 312[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L41
	add	rsp, 328
	xor	eax, eax
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	ret
.L41:
	call	__stack_chk_fail@PLT
	.size	main, .-main
	.data
	.align 8
	.type	rng, @object
	.size	rng, 8
rng:
	.quad	12345
	.align 4
	.type	pf_fd, @object
	.size	pf_fd, 4
pf_fd:
	.long	-1
	.local	sink
	.comm	sink,8,8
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
