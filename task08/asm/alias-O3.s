	.file	"alias.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	add
	.type	add, @function
add:
	endbr64
	test	ecx, ecx
	jle	.L1
	cmp	ecx, 1
	je	.L3
	lea	rax, -4[rdi]
	mov	r8, rax
	sub	r8, rsi
	cmp	r8, 8
	jbe	.L3
	sub	rax, rdx
	cmp	rax, 8
	jbe	.L3
	lea	eax, -1[rcx]
	mov	r9d, ecx
	cmp	eax, 2
	jbe	.L11
	mov	r8d, ecx
	xor	eax, eax
	shr	r8d, 2
	sal	r8, 4
	.p2align 5
	.p2align 4
	.p2align 3
.L5:
	movdqu	xmm0, XMMWORD PTR [rsi+rax]
	movdqu	xmm2, XMMWORD PTR [rdx+rax]
	paddd	xmm0, xmm2
	movups	XMMWORD PTR [rdi+rax], xmm0
	add	rax, 16
	cmp	r8, rax
	jne	.L5
	mov	eax, ecx
	and	eax, -4
	mov	r8d, eax
	cmp	ecx, eax
	je	.L1
	sub	ecx, eax
	mov	r9d, ecx
	cmp	ecx, 1
	je	.L7
.L4:
	mov	ecx, r8d
	movq	xmm0, QWORD PTR [rsi+rcx*4]
	movq	xmm1, QWORD PTR [rdx+rcx*4]
	paddd	xmm0, xmm1
	movq	QWORD PTR [rdi+rcx*4], xmm0
	test	r9b, 1
	je	.L1
	and	r9d, -2
	add	eax, r9d
.L7:
	cdqe
	mov	edx, DWORD PTR [rdx+rax*4]
	add	edx, DWORD PTR [rsi+rax*4]
	mov	DWORD PTR [rdi+rax*4], edx
	ret
	.p2align 4,,10
	.p2align 3
.L3:
	movsxd	rcx, ecx
	xor	eax, eax
	sal	rcx, 2
	.p2align 5
	.p2align 4
	.p2align 3
.L9:
	mov	r8d, DWORD PTR [rdx+rax]
	add	r8d, DWORD PTR [rsi+rax]
	mov	DWORD PTR [rdi+rax], r8d
	add	rax, 4
	cmp	rax, rcx
	jne	.L9
.L1:
	ret
.L11:
	xor	r8d, r8d
	xor	eax, eax
	jmp	.L4
	.size	add, .-add
	.p2align 4
	.globl	add_r
	.type	add_r, @function
add_r:
	endbr64
	mov	r8, rdx
	test	ecx, ecx
	jle	.L30
	lea	eax, -1[rcx]
	cmp	eax, 2
	jbe	.L37
	mov	edx, ecx
	xor	eax, eax
	shr	edx, 2
	sal	rdx, 4
	.p2align 5
	.p2align 4
	.p2align 3
.L33:
	movdqu	xmm0, XMMWORD PTR [rsi+rax]
	movdqu	xmm2, XMMWORD PTR [r8+rax]
	paddd	xmm0, xmm2
	movups	XMMWORD PTR [rdi+rax], xmm0
	add	rax, 16
	cmp	rdx, rax
	jne	.L33
	mov	eax, ecx
	and	eax, -4
	mov	edx, eax
	cmp	ecx, eax
	je	.L45
.L32:
	sub	ecx, edx
	cmp	ecx, 1
	je	.L35
	movq	xmm0, QWORD PTR [rsi+rdx*4]
	movq	xmm1, QWORD PTR [r8+rdx*4]
	paddd	xmm0, xmm1
	movq	QWORD PTR [rdi+rdx*4], xmm0
	test	cl, 1
	je	.L30
	and	ecx, -2
	add	eax, ecx
.L35:
	cdqe
	mov	edx, DWORD PTR [r8+rax*4]
	add	edx, DWORD PTR [rsi+rax*4]
	mov	DWORD PTR [rdi+rax*4], edx
.L30:
	ret
	.p2align 4,,10
	.p2align 3
.L45:
	ret
.L37:
	xor	edx, edx
	xor	eax, eax
	jmp	.L32
	.size	add_r, .-add_r
	.p2align 4
	.globl	twice
	.type	twice, @function
twice:
	endbr64
	test	edx, edx
	jle	.L46
	cmp	edx, 1
	je	.L48
	lea	rax, -4[rdi]
	sub	rax, rsi
	cmp	rax, 8
	jbe	.L48
	lea	eax, -1[rdx]
	mov	ecx, edx
	cmp	eax, 2
	jbe	.L56
	shr	ecx, 2
	xor	eax, eax
	sal	rcx, 4
	.p2align 5
	.p2align 4
	.p2align 3
.L50:
	movdqu	xmm0, XMMWORD PTR [rsi+rax]
	pslld	xmm0, 1
	movups	XMMWORD PTR [rdi+rax], xmm0
	add	rax, 16
	cmp	rax, rcx
	jne	.L50
	mov	eax, edx
	and	eax, -4
	mov	r8d, eax
	cmp	edx, eax
	je	.L46
	sub	edx, eax
	mov	ecx, edx
	cmp	edx, 1
	je	.L52
.L49:
	mov	edx, r8d
	movq	xmm0, QWORD PTR [rsi+rdx*4]
	pslld	xmm0, 1
	movq	QWORD PTR [rdi+rdx*4], xmm0
	test	cl, 1
	je	.L46
	and	ecx, -2
	add	eax, ecx
.L52:
	cdqe
	mov	edx, DWORD PTR [rsi+rax*4]
	add	edx, edx
	mov	DWORD PTR [rdi+rax*4], edx
	ret
	.p2align 4,,10
	.p2align 3
.L48:
	movsxd	rdx, edx
	xor	eax, eax
	sal	rdx, 2
	.p2align 5
	.p2align 4
	.p2align 3
.L54:
	mov	ecx, DWORD PTR [rsi+rax]
	add	ecx, ecx
	mov	DWORD PTR [rdi+rax], ecx
	add	rax, 4
	cmp	rdx, rax
	jne	.L54
.L46:
	ret
.L56:
	xor	r8d, r8d
	xor	eax, eax
	jmp	.L49
	.size	twice, .-twice
	.p2align 4
	.globl	twice_r
	.type	twice_r, @function
twice_r:
	endbr64
	test	edx, edx
	jle	.L68
	lea	eax, -1[rdx]
	cmp	eax, 2
	jbe	.L75
	mov	ecx, edx
	xor	eax, eax
	shr	ecx, 2
	sal	rcx, 4
	.p2align 5
	.p2align 4
	.p2align 3
.L71:
	movdqu	xmm0, XMMWORD PTR [rsi+rax]
	pslld	xmm0, 1
	movups	XMMWORD PTR [rdi+rax], xmm0
	add	rax, 16
	cmp	rax, rcx
	jne	.L71
	mov	eax, edx
	and	eax, -4
	mov	ecx, eax
	cmp	edx, eax
	je	.L83
.L70:
	sub	edx, ecx
	cmp	edx, 1
	je	.L73
	movq	xmm0, QWORD PTR [rsi+rcx*4]
	pslld	xmm0, 1
	movq	QWORD PTR [rdi+rcx*4], xmm0
	test	dl, 1
	je	.L68
	and	edx, -2
	add	eax, edx
.L73:
	cdqe
	mov	edx, DWORD PTR [rsi+rax*4]
	add	edx, edx
	mov	DWORD PTR [rdi+rax*4], edx
.L68:
	ret
	.p2align 4,,10
	.p2align 3
.L83:
	ret
.L75:
	xor	ecx, ecx
	xor	eax, eax
	jmp	.L70
	.size	twice_r, .-twice_r
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC7:
	.string	"twice  : "
.LC8:
	.string	"%d "
.LC9:
	.string	""
.LC10:
	.string	"twice_r: "
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	push	rbp
	pcmpeqd	xmm0, xmm0
	mov	edi, 2
	lea	rsi, .LC7[rip]
	push	rbx
	psrld	xmm0, 31
	sub	rsp, 152
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 136[rsp], rax
	xor	eax, eax
	movaps	XMMWORD PTR 64[rsp], xmm0
	mov	rbp, rsp
	lea	rbx, 64[rsp]
	movaps	XMMWORD PTR [rsp], xmm0
	movdqa	xmm0, XMMWORD PTR .LC1[rip]
	mov	rax, QWORD PTR .LC4[rip]
	mov	DWORD PTR 60[rsp], 32768
	movups	XMMWORD PTR 4[rsp], xmm0
	movdqa	xmm0, XMMWORD PTR .LC2[rip]
	mov	QWORD PTR 52[rsp], rax
	mov	eax, 2
	movups	XMMWORD PTR 20[rsp], xmm0
	movdqa	xmm0, XMMWORD PTR .LC3[rip]
	mov	DWORD PTR 124[rsp], 2
	movups	XMMWORD PTR 36[rsp], xmm0
	movd	xmm0, eax
	mov	rax, QWORD PTR .LC6[rip]
	pshufd	xmm0, xmm0, 0
	movups	XMMWORD PTR 68[rsp], xmm0
	mov	QWORD PTR 116[rsp], rax
	xor	eax, eax
	movups	XMMWORD PTR 84[rsp], xmm0
	movups	XMMWORD PTR 100[rsp], xmm0
	call	__printf_chk@PLT
	.p2align 4
	.p2align 3
.L85:
	mov	edx, DWORD PTR 0[rbp]
	lea	rsi, .LC8[rip]
	xor	eax, eax
	add	rbp, 4
	mov	edi, 2
	call	__printf_chk@PLT
	cmp	rbx, rbp
	jne	.L85
	lea	rdi, .LC9[rip]
	lea	rbp, 128[rsp]
	call	puts@PLT
	lea	rsi, .LC10[rip]
	mov	edi, 2
	xor	eax, eax
	call	__printf_chk@PLT
	.p2align 4
	.p2align 3
.L86:
	mov	edx, DWORD PTR [rbx]
	lea	rsi, .LC8[rip]
	mov	edi, 2
	xor	eax, eax
	add	rbx, 4
	call	__printf_chk@PLT
	cmp	rbp, rbx
	jne	.L86
	lea	rdi, .LC9[rip]
	call	puts@PLT
	mov	rax, QWORD PTR 136[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L91
	add	rsp, 152
	xor	eax, eax
	pop	rbx
	pop	rbp
	ret
.L91:
	call	__stack_chk_fail@PLT
	.size	main, .-main
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC1:
	.long	2
	.long	4
	.long	8
	.long	16
	.align 16
.LC2:
	.long	32
	.long	64
	.long	128
	.long	256
	.align 16
.LC3:
	.long	512
	.long	1024
	.long	2048
	.long	4096
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC4:
	.long	8192
	.long	16384
	.align 8
.LC6:
	.long	4
	.long	2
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
