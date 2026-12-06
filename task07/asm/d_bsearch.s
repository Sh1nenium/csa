	.file	"d_bsearch.c"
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
	.globl	lb_cmov
	.type	lb_cmov, @function
lb_cmov:
	endbr64
	mov	r9, rdi
	mov	edi, edx
	mov	rcx, r9
	cmp	rsi, 1
	jbe	.L6
	xor	r8d, r8d
	.p2align 6
	.p2align 4
	.p2align 3
.L5:
	mov	rax, rsi
	shr	rax
	cmp	DWORD PTR -4[rcx+rax*4], edi
	lea	rdx, 0[0+rax*4]
	cmovge	rdx, r8
	sub	rsi, rax
	add	rcx, rdx
	cmp	rsi, 1
	ja	.L5
	mov	rdx, rcx
	xor	eax, eax
	sub	rdx, r9
	sar	rdx, 2
	cmp	DWORD PTR [rcx], edi
	setl	al
	add	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L6:
	xor	edx, edx
	xor	eax, eax
	cmp	DWORD PTR [rcx], edi
	setl	al
	add	rax, rdx
	ret
	.size	lb_cmov, .-lb_cmov
	.p2align 4
	.globl	lb_tern
	.type	lb_tern, @function
lb_tern:
	endbr64
	mov	ecx, edx
	mov	rdx, rdi
	cmp	rsi, 1
	jbe	.L12
	.p2align 5
	.p2align 4
	.p2align 3
.L11:
	mov	rax, rsi
	shr	rax
	cmp	DWORD PTR -4[rdx+rax*4], ecx
	jge	.L10
	lea	rdx, [rdx+rax*4]
.L10:
	sub	rsi, rax
	cmp	rsi, 1
	ja	.L11
	mov	rsi, rdx
	xor	eax, eax
	sub	rsi, rdi
	sar	rsi, 2
	cmp	DWORD PTR [rdx], ecx
	setl	al
	add	rax, rsi
	ret
	.p2align 4,,10
	.p2align 3
.L12:
	xor	esi, esi
	xor	eax, eax
	cmp	DWORD PTR [rdx], ecx
	setl	al
	add	rax, rsi
	ret
	.size	lb_tern, .-lb_tern
	.p2align 4
	.globl	lb_prefetch
	.type	lb_prefetch, @function
lb_prefetch:
	endbr64
	mov	r10, rdi
	mov	r9d, edx
	mov	rax, rdi
	cmp	rsi, 1
	jbe	.L20
	.p2align 4
	.p2align 3
.L19:
	mov	rdx, rsi
	shr	rdx
	sub	rsi, rdx
	lea	rdi, -1[rdx]
	mov	rcx, rsi
	shr	rcx
	jne	.L16
	cmp	r9d, DWORD PTR [rax+rdi*4]
	jle	.L17
	lea	rax, [rax+rdx*4]
	mov	rdx, rax
	sub	rdx, r10
	sar	rdx, 2
.L15:
	cmp	DWORD PTR [rax], r9d
	setl	al
	movzx	eax, al
	add	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	prefetcht0	-4[rax+rcx*4]
	lea	rdx, [rax+rdx*4]
	add	rcx, rdi
	cmp	DWORD PTR [rax+rdi*4], r9d
	prefetcht0	[rax+rcx*4]
	cmovl	rax, rdx
	jmp	.L19
	.p2align 4,,10
	.p2align 3
.L17:
	mov	rdx, rax
	sub	rdx, r10
	sar	rdx, 2
	cmp	DWORD PTR [rax], r9d
	setl	al
	movzx	eax, al
	add	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L20:
	xor	edx, edx
	jmp	.L15
	.size	lb_prefetch, .-lb_prefetch
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"branchy"
.LC1:
	.string	"tern"
.LC2:
	.string	"cmov"
.LC3:
	.string	"prefetch"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC4:
	.string	"log2n,version,ns_per_query,miss_per_query,iters"
	.section	.rodata.str1.1
.LC5:
	.string	"FAIL n=%zu\n"
.LC9:
	.string	"%d,%s,%.3f,%.3f,%d\n"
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
	push	rbx
	sub	rsp, 472
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 456[rsp], rax
	xor	eax, eax
	lea	rsi, 112[rsp]
	mov	rdi, rsi
	mov	QWORD PTR 8[rsp], rsi
	rep stosq
	mov	ecx, -1
	mov	edi, 298
	mov	DWORD PTR 116[rsp], 144
	mov	QWORD PTR 120[rsp], 5
	mov	BYTE PTR 152[rsp], 96
	call	syscall@PLT
	mov	edi, 67108864
	mov	DWORD PTR pf_fd[rip], eax
	call	malloc@PLT
	mov	edi, 4000000
	mov	r14, rax
	call	malloc@PLT
	mov	QWORD PTR 16[rsp], rax
	xor	eax, eax
	.p2align 5
	.p2align 4
	.p2align 3
.L22:
	lea	edx, [rax+rax]
	mov	DWORD PTR [r14+rax*4], edx
	add	rax, 1
	cmp	rax, 16777216
	jne	.L22
	lea	rax, .LC0[rip]
	lea	rdi, .LC4[rip]
	mov	QWORD PTR 384[rsp], rax
	mov	rax, QWORD PTR lb_branchy@GOTPCREL[rip]
	mov	QWORD PTR 392[rsp], rax
	lea	rax, .LC1[rip]
	mov	QWORD PTR 400[rsp], rax
	lea	rax, lb_tern[rip]
	mov	QWORD PTR 408[rsp], rax
	lea	rax, .LC2[rip]
	mov	QWORD PTR 416[rsp], rax
	lea	rax, lb_cmov[rip]
	mov	QWORD PTR 424[rsp], rax
	lea	rax, .LC3[rip]
	mov	QWORD PTR 432[rsp], rax
	lea	rax, lb_prefetch[rip]
	mov	QWORD PTR 440[rsp], rax
	call	puts@PLT
	mov	rax, QWORD PTR 16[rsp]
	mov	ecx, 10
	lea	r15, 4000000[rax]
	lea	r12, 4000[rax]
.L41:
	mov	r8d, 2
	mov	ebx, 1
	mov	rdi, QWORD PTR 16[rsp]
	mov	rax, QWORD PTR rng[rip]
	sal	r8, cl
	sal	rbx, cl
	sub	r8, 1
	.p2align 6
	.p2align 4
	.p2align 3
.L23:
	mov	rdx, rax
	add	rdi, 4
	sal	rdx, 13
	xor	rax, rdx
	mov	rdx, rax
	shr	rdx, 7
	xor	rdx, rax
	mov	rax, rdx
	sal	rax, 17
	xor	rax, rdx
	mov	rdx, rax
	shr	rdx, 32
	and	rdx, r8
	mov	DWORD PTR -4[rdi], edx
	cmp	rdi, r15
	jne	.L23
	mov	QWORD PTR rng[rip], rax
	mov	r13, QWORD PTR 16[rsp]
	mov	DWORD PTR 24[rsp], ecx
	jmp	.L27
	.p2align 4,,10
	.p2align 3
.L52:
	mov	edx, ebp
	mov	rsi, rbx
	mov	rdi, r14
	call	lb_tern
	mov	r11, rax
	cmp	rax, r8
	jne	.L24
	mov	edx, ebp
	mov	rsi, rbx
	call	lb_prefetch
	cmp	rax, r11
	jne	.L24
	add	r13, 4
	cmp	r12, r13
	je	.L51
.L27:
	mov	ebp, DWORD PTR 0[r13]
	mov	rsi, rbx
	mov	rdi, r14
	mov	edx, ebp
	call	lb_branchy@PLT
	mov	edx, ebp
	mov	rsi, rbx
	mov	rdi, r14
	mov	r10, rax
	call	lb_cmov
	mov	r8, rax
	cmp	rax, r10
	je	.L52
.L24:
	mov	rdi, QWORD PTR stderr[rip]
	mov	rcx, rbx
	mov	esi, 2
	xor	eax, eax
	lea	rdx, .LC5[rip]
	call	__fprintf_chk@PLT
	mov	eax, 1
.L21:
	mov	rdx, QWORD PTR 456[rsp]
	sub	rdx, QWORD PTR fs:40
	jne	.L53
	add	rsp, 472
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	ret
.L51:
	lea	rax, 384[rsp]
	mov	ecx, DWORD PTR 24[rsp]
	mov	QWORD PTR 104[rsp], r12
	mov	QWORD PTR 64[rsp], rax
	lea	rax, 448[rsp]
	mov	QWORD PTR 96[rsp], rax
	lea	rax, 320[rsp]
	mov	QWORD PTR 72[rsp], rax
	lea	rax, 256[rsp]
	mov	QWORD PTR 80[rsp], rax
	lea	rax, 376[rsp]
	mov	QWORD PTR 56[rsp], rax
	mov	DWORD PTR 92[rsp], ecx
.L28:
	mov	rax, QWORD PTR 64[rsp]
	mov	r12, QWORD PTR 16[rsp]
	xor	r13d, r13d
	mov	rbp, QWORD PTR 8[rax]
	.p2align 4
	.p2align 3
.L29:
	mov	edx, DWORD PTR [r12]
	mov	rsi, rbx
	mov	rdi, r14
	add	r12, 4
	call	rbp
	add	r13, rax
	cmp	r12, r15
	jne	.L29
	mov	rax, QWORD PTR 72[rsp]
	mov	QWORD PTR sink[rip], r13
	mov	QWORD PTR 32[rsp], rax
	mov	rax, QWORD PTR 80[rsp]
	mov	QWORD PTR 24[rsp], rax
.L39:
	mov	QWORD PTR 112[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	test	edi, edi
	js	.L32
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	call	read@PLT
	cmp	rax, 8
	jne	.L32
	mov	rax, QWORD PTR 112[rsp]
	mov	QWORD PTR 48[rsp], rax
.L31:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	xor	r13d, r13d
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	r12, QWORD PTR 16[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 40[rsp], xmm0
	.p2align 4
	.p2align 3
.L33:
	mov	edx, DWORD PTR [r12]
	mov	rsi, rbx
	mov	rdi, r14
	add	r12, 4
	call	rbp
	add	r13, rax
	cmp	r15, r12
	jne	.L33
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], r13
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	rax, QWORD PTR 24[rsp]
	mov	QWORD PTR 112[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 40[rsp]
	movsd	QWORD PTR [rax], xmm0
	test	edi, edi
	js	.L36
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	call	read@PLT
	cmp	rax, 8
	jne	.L36
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, QWORD PTR 48[rsp]
	js	.L37
.L54:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L38:
	mov	rax, QWORD PTR 32[rsp]
	add	QWORD PTR 24[rsp], 8
	movsd	QWORD PTR [rax], xmm0
	add	rax, 8
	mov	QWORD PTR 32[rsp], rax
	cmp	QWORD PTR 56[rsp], rax
	jne	.L39
	mov	rdi, QWORD PTR 80[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	call	qsort@PLT
	mov	rdi, QWORD PTR 72[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 280[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 24[rsp], xmm0
	call	qsort@PLT
	mov	rbp, QWORD PTR 64[rsp]
	mov	edx, DWORD PTR 92[rsp]
	lea	rsi, .LC9[rip]
	movsd	xmm0, QWORD PTR 24[rsp]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 344[rsp]
	mov	rcx, QWORD PTR 0[rbp]
	mov	r8d, edx
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	lea	rax, 16[rbp]
	mov	QWORD PTR 64[rsp], rax
	cmp	QWORD PTR 96[rsp], rax
	jne	.L28
	mov	ecx, DWORD PTR 92[rsp]
	mov	r12, QWORD PTR 104[rsp]
	add	ecx, 2
	cmp	ecx, 26
	jne	.L41
	xor	eax, eax
	jmp	.L21
	.p2align 4,,10
	.p2align 3
.L32:
	mov	QWORD PTR 48[rsp], 0
	jmp	.L31
.L36:
	xor	eax, eax
	sub	rax, QWORD PTR 48[rsp]
	jns	.L54
.L37:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L38
.L53:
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
.LC6:
	.long	-400107883
	.long	1041313291
	.align 8
.LC7:
	.long	0
	.long	1104006501
	.align 8
.LC8:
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
