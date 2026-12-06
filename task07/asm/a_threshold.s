	.file	"a_threshold.c"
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
	.globl	sum_if_o2
	.type	sum_if_o2, @function
sum_if_o2:
	endbr64
	mov	rax, rsi
	mov	esi, edx
	test	rax, rax
	je	.L7
	lea	r8, [rdi+rax*4]
	xor	edx, edx
	.p2align 5
	.p2align 4
	.p2align 3
.L6:
	movsxd	rax, DWORD PTR [rdi]
	mov	rcx, rax
	add	rax, rdx
	cmp	ecx, esi
	cmovl	rdx, rax
	add	rdi, 4
	cmp	rdi, r8
	jne	.L6
	mov	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L7:
	xor	edx, edx
	mov	rax, rdx
	ret
	.size	sum_if_o2, .-sum_if_o2
	.p2align 4
	.globl	sum_tern
	.type	sum_tern, @function
sum_tern:
	endbr64
	mov	rax, rsi
	mov	esi, edx
	test	rax, rax
	je	.L13
	lea	r8, [rdi+rax*4]
	xor	edx, edx
	.p2align 5
	.p2align 4
	.p2align 3
.L12:
	movsxd	rax, DWORD PTR [rdi]
	mov	rcx, rax
	add	rax, rdx
	cmp	ecx, esi
	cmovl	rdx, rax
	add	rdi, 4
	cmp	rdi, r8
	jne	.L12
	mov	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L13:
	xor	edx, edx
	mov	rax, rdx
	ret
	.size	sum_tern, .-sum_tern
	.p2align 4
	.globl	sum_mul
	.type	sum_mul, @function
sum_mul:
	endbr64
	mov	ecx, edx
	test	rsi, rsi
	je	.L18
	lea	r8, [rdi+rsi*4]
	xor	edx, edx
	xor	esi, esi
	.p2align 5
	.p2align 4
	.p2align 3
.L17:
	movsxd	rax, DWORD PTR [rdi]
	cmp	eax, ecx
	cmovge	rax, rsi
	add	rdi, 4
	add	rdx, rax
	cmp	r8, rdi
	jne	.L17
	mov	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L18:
	xor	edx, edx
	mov	rax, rdx
	ret
	.size	sum_mul, .-sum_mul
	.p2align 4
	.globl	sum_all
	.type	sum_all, @function
sum_all:
	endbr64
	test	rsi, rsi
	je	.L23
	lea	rcx, [rdi+rsi*4]
	xor	eax, eax
	.p2align 4
	.p2align 4
	.p2align 3
.L22:
	movsxd	rdx, DWORD PTR [rdi]
	add	rdi, 4
	add	rax, rdx
	cmp	rdi, rcx
	jne	.L22
	ret
	.p2align 4,,10
	.p2align 3
.L23:
	xor	eax, eax
	ret
	.size	sum_all, .-sum_all
	.p2align 4
	.type	cmp_i, @function
cmp_i:
	endbr64
	mov	eax, DWORD PTR [rdi]
	sub	eax, DWORD PTR [rsi]
	ret
	.size	cmp_i, .-cmp_i
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"if_jcc"
.LC1:
	.string	"if_O2"
.LC2:
	.string	"tern"
.LC3:
	.string	"mul"
.LC4:
	.string	"all"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"order,n,P,version,ns_per_el,miss_per_el"
	.section	.rodata.str1.1
.LC6:
	.string	"sorted"
.LC7:
	.string	"random"
.LC11:
	.string	"%s,%zu,%d,%s,%.4f,%.4f\n"
	.section	.rodata.str1.8
	.align 8
.LC12:
	.string	"random,%zu,%d,if_jcc,%.4f,%.4f\n"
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
	mov	r13d, edi
	push	r12
	mov	r12, rsi
	push	rbp
	push	rbx
	sub	rsp, 472
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 456[rsp], rax
	xor	eax, eax
	lea	rdi, 96[rsp]
	lea	rsi, 96[rsp]
	rep stosq
	mov	ecx, -1
	mov	edi, 298
	mov	DWORD PTR 100[rsp], 144
	mov	QWORD PTR 104[rsp], 5
	mov	BYTE PTR 136[rsp], 96
	call	syscall@PLT
	mov	edi, 4000000
	mov	DWORD PTR pf_fd[rip], eax
	call	malloc@PLT
	mov	edi, 4000000
	mov	rbx, rax
	call	malloc@PLT
	mov	rcx, rbx
	lea	rsi, 4000000[rbx]
	mov	rbp, rax
	mov	rax, QWORD PTR rng[rip]
	.p2align 4
	.p2align 3
.L27:
	mov	rdx, rax
	add	rcx, 4
	sal	rdx, 13
	xor	rax, rdx
	mov	rdx, rax
	shr	rdx, 7
	xor	rdx, rax
	mov	rax, rdx
	sal	rax, 17
	xor	rax, rdx
	mov	rdi, rax
	shr	rdi, 32
	imul	rdx, rdi, 1374389535
	shr	rdx, 37
	imul	edx, edx, 100
	sub	edi, edx
	mov	DWORD PTR -4[rcx], edi
	cmp	rcx, rsi
	jne	.L27
	mov	edx, 4000000
	mov	rsi, rbx
	mov	rdi, rbp
	mov	QWORD PTR rng[rip], rax
	call	memcpy@PLT
	lea	rcx, cmp_i[rip]
	mov	edx, 4
	mov	rdi, rbp
	mov	esi, 1000000
	call	qsort@PLT
	cmp	r13d, 1
	jg	.L69
	lea	rax, .LC0[rip]
	lea	rdi, .LC5[rip]
	xor	r14d, r14d
	mov	r13, rbp
	mov	QWORD PTR 368[rsp], rax
	lea	rax, .LC1[rip]
	mov	QWORD PTR 384[rsp], rax
	lea	rax, sum_if_o2[rip]
	mov	QWORD PTR 392[rsp], rax
	lea	rax, .LC2[rip]
	mov	QWORD PTR 400[rsp], rax
	lea	rax, sum_tern[rip]
	mov	QWORD PTR 408[rsp], rax
	lea	rax, .LC3[rip]
	mov	QWORD PTR 416[rsp], rax
	lea	rax, sum_mul[rip]
	mov	QWORD PTR 424[rsp], rax
	lea	rax, .LC4[rip]
	mov	QWORD PTR 432[rsp], rax
	lea	rax, sum_all[rip]
	mov	QWORD PTR 440[rsp], rax
	call	puts@PLT
	lea	rax, 304[rsp]
	mov	QWORD PTR 16[rsp], rbx
	mov	QWORD PTR 32[rsp], rax
	lea	rax, 240[rsp]
	mov	QWORD PTR 40[rsp], rax
	lea	rax, 360[rsp]
	mov	QWORD PTR 24[rsp], rax
	lea	rax, 448[rsp]
	mov	QWORD PTR 64[rsp], rax
	mov	QWORD PTR 72[rsp], rbx
.L44:
	test	r14d, r14d
	lea	rax, .LC7[rip]
	mov	DWORD PTR 84[rsp], r14d
	lea	rcx, .LC6[rip]
	cmovne	rax, rcx
	mov	QWORD PTR 88[rsp], r13
	xor	ebx, ebx
	mov	QWORD PTR 56[rsp], rax
.L31:
	mov	r14, QWORD PTR sum_if@GOTPCREL[rip]
	lea	r13, 368[rsp]
.L43:
	mov	rdi, QWORD PTR 16[rsp]
	mov	edx, ebx
	mov	esi, 1000000
	call	r14
	mov	QWORD PTR 48[rsp], r13
	mov	rbp, QWORD PTR 32[rsp]
	mov	QWORD PTR sink[rip], rax
	mov	r12, QWORD PTR 40[rsp]
	jmp	.L40
	.p2align 4,,10
	.p2align 3
.L32:
	mov	edx, 8
	lea	rsi, 96[rsp]
	call	read@PLT
	cmp	rax, 8
	jne	.L34
	mov	r13, QWORD PTR 96[rsp]
.L33:
	lea	rsi, 96[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	mov	edx, ebx
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	mov	rdi, QWORD PTR 16[rsp]
	mov	esi, 1000000
	cvtsi2sd	xmm1, QWORD PTR 96[rsp]
	mulsd	xmm0, QWORD PTR .LC8[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	r14
	mov	edi, 1
	lea	rsi, 96[rsp]
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	mulsd	xmm0, QWORD PTR .LC8[rip]
	cvtsi2sd	xmm1, QWORD PTR 96[rsp]
	mov	edi, DWORD PTR pf_fd[rip]
	mov	QWORD PTR 96[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r12], xmm0
	test	edi, edi
	js	.L37
	mov	edx, 8
	lea	rsi, 96[rsp]
	call	read@PLT
	cmp	rax, 8
	jne	.L37
	mov	rax, QWORD PTR 96[rsp]
	sub	rax, r13
	js	.L38
.L71:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L39:
	movsd	QWORD PTR 0[rbp], xmm0
	add	r12, 8
	add	rbp, 8
	cmp	rbp, QWORD PTR 24[rsp]
	je	.L70
.L40:
	mov	QWORD PTR 96[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	test	edi, edi
	jns	.L32
.L34:
	xor	r13d, r13d
	jmp	.L33
	.p2align 4,,10
	.p2align 3
.L37:
	xor	eax, eax
	sub	rax, r13
	jns	.L71
.L38:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L39
	.p2align 4,,10
	.p2align 3
.L70:
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r13, QWORD PTR 48[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC9[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	add	r13, 16
	mulsd	xmm0, QWORD PTR 264[rsp]
	divsd	xmm0, QWORD PTR .LC10[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR -16[r13]
	mov	rdx, QWORD PTR 56[rsp]
	mov	r8d, ebx
	movsd	xmm0, QWORD PTR 8[rsp]
	mov	ecx, 1000000
	mov	edi, 2
	lea	rsi, .LC11[rip]
	movsd	xmm1, QWORD PTR 328[rsp]
	mov	eax, 2
	divsd	xmm1, QWORD PTR .LC10[rip]
	call	__printf_chk@PLT
	cmp	r13, QWORD PTR 64[rsp]
	je	.L72
	mov	r14, QWORD PTR 8[r13]
	jmp	.L43
.L72:
	add	ebx, 5
	cmp	ebx, 105
	jne	.L31
	mov	r13, QWORD PTR 88[rsp]
	cmp	DWORD PTR 84[rsp], 1
	jne	.L58
	mov	rbx, QWORD PTR 72[rsp]
	xor	r12d, r12d
.L45:
	mov	ebp, 1000
	.p2align 4
	.p2align 3
.L46:
	mov	edx, r12d
	mov	esi, 1000
	mov	rdi, rbx
	call	sum_if@PLT
	mov	QWORD PTR sink[rip], rax
	sub	ebp, 1
	jne	.L46
	mov	r13, QWORD PTR 32[rsp]
	mov	r14, QWORD PTR 40[rsp]
.L56:
	mov	QWORD PTR 96[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	test	edi, edi
	js	.L49
	mov	edx, 8
	lea	rsi, 96[rsp]
	call	read@PLT
	cmp	rax, 8
	jne	.L49
	mov	rax, QWORD PTR 96[rsp]
	mov	QWORD PTR 16[rsp], rax
.L48:
	lea	rsi, 96[rsp]
	mov	edi, 1
	mov	ebp, 1000
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC8[rip]
	cvtsi2sd	xmm1, QWORD PTR 96[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	.p2align 4
	.p2align 3
.L50:
	mov	edx, r12d
	mov	esi, 1000
	mov	rdi, rbx
	call	sum_if@PLT
	mov	QWORD PTR sink[rip], rax
	sub	ebp, 1
	jne	.L50
	mov	edi, 1
	lea	rsi, 96[rsp]
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 104[rsp]
	mulsd	xmm0, QWORD PTR .LC8[rip]
	cvtsi2sd	xmm1, QWORD PTR 96[rsp]
	mov	edi, DWORD PTR pf_fd[rip]
	mov	QWORD PTR 96[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r14], xmm0
	test	edi, edi
	js	.L53
	mov	edx, 8
	lea	rsi, 96[rsp]
	call	read@PLT
	cmp	rax, 8
	jne	.L53
	mov	rax, QWORD PTR 96[rsp]
	sub	rax, QWORD PTR 16[rsp]
	js	.L54
.L74:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L55:
	movsd	QWORD PTR 0[r13], xmm0
	add	r14, 8
	add	r13, 8
	cmp	r13, QWORD PTR 24[rsp]
	jne	.L56
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	call	qsort@PLT
	mov	rdi, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC9[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 264[rsp]
	divsd	xmm0, QWORD PTR .LC10[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	movsd	xmm0, QWORD PTR 8[rsp]
	mov	ecx, r12d
	mov	edx, 1000
	lea	rsi, .LC12[rip]
	mov	edi, 2
	mov	eax, 2
	add	r12d, 5
	movsd	xmm1, QWORD PTR 328[rsp]
	divsd	xmm1, QWORD PTR .LC10[rip]
	call	__printf_chk@PLT
	cmp	r12d, 105
	jne	.L45
.L30:
	mov	rax, QWORD PTR 456[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L73
	add	rsp, 472
	xor	eax, eax
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	ret
.L53:
	xor	eax, eax
	sub	rax, QWORD PTR 16[rsp]
	jns	.L74
.L54:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L55
.L49:
	mov	QWORD PTR 16[rsp], 0
	jmp	.L48
.L58:
	mov	QWORD PTR 16[rsp], r13
	mov	r14d, 1
	jmp	.L44
.L69:
	mov	rdi, QWORD PTR 8[r12]
	mov	edx, 10
	xor	esi, esi
	mov	ebp, 20
	call	__isoc23_strtol@PLT
	mov	r12d, eax
.L29:
	mov	edx, r12d
	mov	esi, 1000000
	mov	rdi, rbx
	call	sum_if@PLT
	mov	QWORD PTR sink[rip], rax
	sub	ebp, 1
	jne	.L29
	jmp	.L30
.L73:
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
.LC8:
	.long	-400107883
	.long	1041313291
	.align 8
.LC9:
	.long	0
	.long	1104006501
	.align 8
.LC10:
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
