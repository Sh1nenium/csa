	.file	"b_small.c"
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
	.type	fill, @function
fill:
	mov	r10d, esi
	push	rbx
	xor	esi, esi
	mov	rcx, QWORD PTR rng[rip]
	lea	r9, xs[rip]
	lea	r8, ys[rip]
	jmp	.L12
	.p2align 4,,10
	.p2align 3
.L18:
	sub	eax, 500
	sub	edx, 500
.L5:
	mov	DWORD PTR [r9+rsi*4], eax
	mov	DWORD PTR [r8+rsi*4], edx
	add	rsi, 1
	cmp	rsi, 100000
	je	.L17
.L12:
	mov	rdx, rcx
	sal	rdx, 13
	xor	rdx, rcx
	mov	rax, rdx
	shr	rax, 7
	xor	rax, rdx
	mov	rdx, rax
	sal	rdx, 17
	xor	rdx, rax
	mov	r11, rdx
	shr	r11, 32
	imul	rax, r11, 274877907
	shr	rax, 38
	imul	ecx, eax, 1000
	mov	eax, r11d
	sub	eax, ecx
	mov	rcx, rdx
	sal	rcx, 13
	xor	rcx, rdx
	mov	rdx, rcx
	shr	rdx, 7
	xor	rdx, rcx
	mov	rcx, rdx
	sal	rcx, 17
	xor	rcx, rdx
	mov	rbx, rcx
	shr	rbx, 32
	imul	rdx, rbx, 274877907
	shr	rdx, 38
	imul	r11d, edx, 1000
	mov	edx, ebx
	sub	edx, r11d
	test	edi, edi
	je	.L18
	cmp	edi, 1
	je	.L19
	mov	r11d, esi
	and	r11d, 1
	cmp	r10d, 1
	je	.L20
	test	r11d, r11d
	je	.L10
.L16:
	add	eax, 1000
	jmp	.L5
	.p2align 4,,10
	.p2align 3
.L19:
	cmp	r10d, 1
	je	.L13
	test	r10d, r10d
	je	.L16
.L10:
	add	edx, 1000
	jmp	.L5
	.p2align 4,,10
	.p2align 3
.L20:
	sub	r11d, 1
	xor	edx, edx
	xor	eax, r11d
	jmp	.L5
	.p2align 4,,10
	.p2align 3
.L13:
	xor	edx, edx
	jmp	.L5
.L17:
	mov	QWORD PTR rng[rip], rcx
	pop	rbx
	ret
	.size	fill, .-fill
	.p2align 4
	.globl	absdiff_tern
	.type	absdiff_tern, @function
absdiff_tern:
	endbr64
	mov	edx, edi
	mov	eax, esi
	sub	edx, esi
	sub	eax, edi
	cmp	edi, esi
	cmovg	eax, edx
	ret
	.size	absdiff_tern, .-absdiff_tern
	.p2align 4
	.globl	relu_tern
	.type	relu_tern, @function
relu_tern:
	endbr64
	xor	eax, eax
	test	edi, edi
	cmovns	eax, edi
	ret
	.size	relu_tern, .-relu_tern
	.p2align 4
	.globl	max_tern
	.type	max_tern, @function
max_tern:
	endbr64
	cmp	esi, edi
	mov	eax, edi
	cmovge	eax, esi
	ret
	.size	max_tern, .-max_tern
	.p2align 4
	.globl	absdiff_mask
	.type	absdiff_mask, @function
absdiff_mask:
	endbr64
	sub	edi, esi
	mov	edx, edi
	sar	edx, 31
	xor	edi, edx
	mov	eax, edi
	sub	eax, edx
	ret
	.size	absdiff_mask, .-absdiff_mask
	.p2align 4
	.globl	relu_mask
	.type	relu_mask, @function
relu_mask:
	endbr64
	mov	eax, edi
	sar	eax, 31
	not	eax
	and	eax, edi
	ret
	.size	relu_mask, .-relu_mask
	.p2align 4
	.globl	max_mask
	.type	max_mask, @function
max_mask:
	endbr64
	mov	eax, edi
	sub	eax, esi
	cdq
	and	edx, eax
	mov	eax, edi
	sub	eax, edx
	ret
	.size	max_mask, .-max_mask
	.p2align 4
	.globl	absdiff_if_o2
	.type	absdiff_if_o2, @function
absdiff_if_o2:
	endbr64
	mov	edx, edi
	mov	eax, esi
	sub	edx, esi
	sub	eax, edi
	cmp	edi, esi
	cmovg	eax, edx
	ret
	.size	absdiff_if_o2, .-absdiff_if_o2
	.p2align 4
	.globl	relu_if_o2
	.type	relu_if_o2, @function
relu_if_o2:
	endbr64
	xor	eax, eax
	test	edi, edi
	cmovns	eax, edi
	ret
	.size	relu_if_o2, .-relu_if_o2
	.p2align 4
	.globl	max_if_o2
	.type	max_if_o2, @function
max_if_o2:
	endbr64
	cmp	edi, esi
	mov	eax, esi
	cmovge	eax, edi
	ret
	.size	max_if_o2, .-max_if_o2
	.p2align 4
	.globl	add_pos_safe
	.type	add_pos_safe, @function
add_pos_safe:
	endbr64
	test	rdi, rdi
	lea	rax, dummy[rip]
	cmove	rdi, rax
	xor	eax, eax
	test	esi, esi
	cmovs	esi, eax
	add	DWORD PTR [rdi], esi
	ret
	.size	add_pos_safe, .-add_pos_safe
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"OK"
.LC1:
	.string	"FAIL"
.LC2:
	.string	"random"
.LC3:
	.string	"same"
.LC4:
	.string	"alternate"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"func,data,version,ns_per_call,miss_per_call"
	.section	.rodata.str1.1
.LC9:
	.string	"if"
.LC10:
	.string	"absdiff"
.LC11:
	.string	"%s,%s,%s,%.4f,%.4f\n"
.LC12:
	.string	"tern"
.LC13:
	.string	"mask"
.LC14:
	.string	"relu"
.LC15:
	.string	"max"
.LC16:
	.string	"add_pos: %s\n"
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
	lea	rbp, xs[rip+400000]
	push	rbx
	lea	rbx, ys[rip+400000]
	sub	rsp, 424
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 408[rsp], rax
	xor	eax, eax
	lea	rdi, 112[rsp]
	mov	QWORD PTR 72[rsp], rdi
	mov	r12, rdi
	mov	rsi, r12
	rep stosq
	mov	ecx, -1
	mov	edi, 298
	mov	DWORD PTR 116[rsp], 144
	mov	QWORD PTR 120[rsp], 5
	mov	BYTE PTR 152[rsp], 96
	call	syscall@PLT
	lea	rdi, .LC5[rip]
	mov	DWORD PTR pf_fd[rip], eax
	lea	rax, .LC2[rip]
	mov	QWORD PTR 256[rsp], rax
	lea	rax, .LC3[rip]
	mov	QWORD PTR 264[rsp], rax
	lea	rax, .LC4[rip]
	mov	QWORD PTR 272[rsp], rax
	call	puts@PLT
	lea	rax, 352[rsp]
	mov	QWORD PTR 64[rsp], 0
	mov	QWORD PTR 48[rsp], rax
	lea	rax, 288[rsp]
	mov	QWORD PTR 40[rsp], rax
	lea	rax, 408[rsp]
	mov	QWORD PTR [rsp], rax
	lea	rax, 256[rsp]
	mov	QWORD PTR 88[rsp], rax
.L125:
	mov	eax, DWORD PTR 64[rsp]
	mov	esi, 2
	xor	r15d, r15d
	lea	r14, xs[rip]
	lea	r13, ys[rip]
	mov	edi, eax
	mov	DWORD PTR 84[rsp], eax
	call	fill
	.p2align 4
	.p2align 3
.L38:
	mov	esi, DWORD PTR 0[r13]
	mov	edi, DWORD PTR [r14]
	add	r13, 4
	add	r14, 4
	call	absdiff_if@PLT
	cdqe
	add	r15, rax
	cmp	r13, rbx
	jne	.L38
	mov	rax, QWORD PTR 40[rsp]
	mov	r13, QWORD PTR 48[rsp]
	mov	QWORD PTR 8[rsp], r12
	mov	QWORD PTR sink[rip], r15
	mov	QWORD PTR 16[rsp], rax
.L48:
	mov	QWORD PTR 112[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	test	edi, edi
	js	.L41
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	call	read@PLT
	cmp	rax, 8
	jne	.L41
	mov	rax, QWORD PTR 112[rsp]
	mov	QWORD PTR 32[rsp], rax
.L40:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	xor	r15d, r15d
	lea	r14, xs[rip]
	lea	r12, ys[rip]
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 24[rsp], xmm0
	.p2align 4
	.p2align 3
.L42:
	mov	esi, DWORD PTR [r12]
	mov	edi, DWORD PTR [r14]
	add	r12, 4
	add	r14, 4
	call	absdiff_if@PLT
	cdqe
	add	r15, rax
	cmp	r12, rbx
	jne	.L42
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], r15
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	rax, QWORD PTR 16[rsp]
	mov	QWORD PTR 112[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 24[rsp]
	movsd	QWORD PTR [rax], xmm0
	test	edi, edi
	js	.L45
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	call	read@PLT
	cmp	rax, 8
	jne	.L45
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, QWORD PTR 32[rsp]
	js	.L46
.L184:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L47:
	movsd	QWORD PTR 0[r13], xmm0
	add	r13, 8
	add	QWORD PTR 16[rsp], 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L48
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r12, QWORD PTR 8[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	rax, QWORD PTR 88[rsp]
	mov	rdx, QWORD PTR 64[rsp]
	lea	r8, .LC9[rip]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rsi, .LC11[rip]
	mov	edi, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	mov	rcx, QWORD PTR [rax+rdx*8]
	lea	rdx, .LC10[rip]
	mov	eax, 2
	divsd	xmm1, QWORD PTR .LC8[rip]
	mov	QWORD PTR 56[rsp], rcx
	call	__printf_chk@PLT
	lea	r8, xs[rip]
	lea	rcx, ys[rip]
	xor	r9d, r9d
	.p2align 4
	.p2align 3
.L49:
	mov	esi, DWORD PTR [rcx]
	mov	edi, DWORD PTR [r8]
	add	rcx, 4
	add	r8, 4
	call	absdiff_tern
	cdqe
	add	r9, rax
	cmp	rcx, rbx
	jne	.L49
	mov	r13, QWORD PTR 48[rsp]
	mov	r15, QWORD PTR 40[rsp]
	mov	QWORD PTR 8[rsp], r12
	mov	QWORD PTR sink[rip], r9
.L57:
	mov	r12d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 112[rsp], 0
	test	r12d, r12d
	js	.L50
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, r12d
	mov	edx, 8
	call	read@PLT
	mov	r12d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 112[rsp]
.L50:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	xor	r10d, r10d
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	lea	r8, xs[rip]
	lea	rcx, ys[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	.p2align 4
	.p2align 3
.L51:
	mov	esi, DWORD PTR [rcx]
	mov	edi, DWORD PTR [r8]
	add	rcx, 4
	add	r8, 4
	call	absdiff_tern
	cdqe
	add	r10, rax
	cmp	rcx, rbx
	jne	.L51
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], r10
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	QWORD PTR 112[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 16[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r12d, r12d
	js	.L54
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	mov	edi, r12d
	call	read@PLT
	cmp	rax, 8
	jne	.L54
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, r14
	js	.L55
.L183:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L56:
	movsd	QWORD PTR 0[r13], xmm0
	add	r15, 8
	add	r13, 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L57
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r12, QWORD PTR 8[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	rcx, QWORD PTR 56[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC12[rip]
	lea	rdx, .LC10[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	lea	rsi, .LC11[rip]
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	lea	r8, xs[rip]
	lea	rcx, ys[rip]
	xor	r9d, r9d
	.p2align 4
	.p2align 3
.L58:
	mov	esi, DWORD PTR [rcx]
	mov	edi, DWORD PTR [r8]
	add	rcx, 4
	add	r8, 4
	call	absdiff_mask
	cdqe
	add	r9, rax
	cmp	rcx, rbx
	jne	.L58
	mov	r13, QWORD PTR 48[rsp]
	mov	r15, QWORD PTR 40[rsp]
	mov	QWORD PTR 8[rsp], r12
	mov	QWORD PTR sink[rip], r9
.L66:
	mov	r12d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 112[rsp], 0
	test	r12d, r12d
	js	.L59
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, r12d
	mov	edx, 8
	call	read@PLT
	mov	r12d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 112[rsp]
.L59:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	xor	r10d, r10d
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	lea	r8, xs[rip]
	lea	rcx, ys[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	.p2align 4
	.p2align 3
.L60:
	mov	esi, DWORD PTR [rcx]
	mov	edi, DWORD PTR [r8]
	add	rcx, 4
	add	r8, 4
	call	absdiff_mask
	cdqe
	add	r10, rax
	cmp	rcx, rbx
	jne	.L60
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], r10
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	QWORD PTR 112[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 16[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r12d, r12d
	js	.L63
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	mov	edi, r12d
	call	read@PLT
	cmp	rax, 8
	jne	.L63
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, r14
	js	.L64
.L182:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L65:
	movsd	QWORD PTR 0[r13], xmm0
	add	r15, 8
	add	r13, 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L66
	mov	rdi, QWORD PTR 40[rsp]
	lea	rcx, cmp_d[rip]
	mov	edx, 8
	xor	r14d, r14d
	mov	esi, 7
	mov	r12, QWORD PTR 8[rsp]
	lea	r13, xs[rip]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	rcx, QWORD PTR 56[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC13[rip]
	lea	rdx, .LC10[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	lea	rsi, .LC11[rip]
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	mov	edi, DWORD PTR 84[rsp]
	mov	esi, 1
	call	fill
	.p2align 4
	.p2align 3
.L67:
	mov	edi, DWORD PTR 0[r13]
	add	r13, 4
	call	relu_if@PLT
	cdqe
	add	r14, rax
	cmp	r13, rbp
	jne	.L67
	mov	QWORD PTR 8[rsp], r12
	mov	r13, QWORD PTR 48[rsp]
	mov	QWORD PTR sink[rip], r14
	mov	r14, QWORD PTR 40[rsp]
.L77:
	mov	QWORD PTR 112[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	test	edi, edi
	js	.L70
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	call	read@PLT
	cmp	rax, 8
	jne	.L70
	mov	rax, QWORD PTR 112[rsp]
	mov	QWORD PTR 24[rsp], rax
.L69:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	lea	r12, xs[rip]
	xor	r15d, r15d
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	.p2align 4
	.p2align 3
.L71:
	mov	edi, DWORD PTR [r12]
	add	r12, 4
	call	relu_if@PLT
	cdqe
	add	r15, rax
	cmp	r12, rbp
	jne	.L71
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], r15
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	edi, DWORD PTR pf_fd[rip]
	mov	QWORD PTR 112[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 16[rsp]
	movsd	QWORD PTR [r14], xmm0
	test	edi, edi
	js	.L74
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	call	read@PLT
	cmp	rax, 8
	jne	.L74
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, QWORD PTR 24[rsp]
	js	.L75
.L181:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L76:
	movsd	QWORD PTR 0[r13], xmm0
	add	r14, 8
	add	r13, 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L77
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r12, QWORD PTR 8[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	rcx, QWORD PTR 56[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rdx, .LC14[rip]
	lea	r8, .LC9[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	lea	rsi, .LC11[rip]
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	lea	rdx, xs[rip]
	xor	ecx, ecx
	.p2align 4
	.p2align 3
.L78:
	mov	edi, DWORD PTR [rdx]
	add	rdx, 4
	call	relu_tern
	cdqe
	add	rcx, rax
	cmp	rdx, rbp
	jne	.L78
	mov	r13, QWORD PTR 48[rsp]
	mov	r15, QWORD PTR 40[rsp]
	mov	QWORD PTR 8[rsp], r12
	mov	QWORD PTR sink[rip], rcx
.L86:
	mov	r12d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 112[rsp], 0
	test	r12d, r12d
	js	.L79
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, r12d
	mov	edx, 8
	call	read@PLT
	mov	r12d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 112[rsp]
.L79:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	xor	ecx, ecx
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	lea	rdx, xs[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	.p2align 4
	.p2align 3
.L80:
	mov	edi, DWORD PTR [rdx]
	add	rdx, 4
	call	relu_tern
	cdqe
	add	rcx, rax
	cmp	rdx, rbp
	jne	.L80
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], rcx
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	QWORD PTR 112[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 16[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r12d, r12d
	js	.L83
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	mov	edi, r12d
	call	read@PLT
	cmp	rax, 8
	jne	.L83
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, r14
	js	.L84
.L180:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L85:
	movsd	QWORD PTR 0[r13], xmm0
	add	r15, 8
	add	r13, 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L86
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r12, QWORD PTR 8[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	rcx, QWORD PTR 56[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rdx, .LC14[rip]
	lea	r8, .LC12[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	lea	rsi, .LC11[rip]
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	lea	rdx, xs[rip]
	xor	ecx, ecx
	.p2align 4
	.p2align 3
.L87:
	mov	edi, DWORD PTR [rdx]
	add	rdx, 4
	call	relu_mask
	cdqe
	add	rcx, rax
	cmp	rdx, rbp
	jne	.L87
	mov	r13, QWORD PTR 48[rsp]
	mov	r15, QWORD PTR 40[rsp]
	mov	QWORD PTR 8[rsp], r12
	mov	QWORD PTR sink[rip], rcx
.L95:
	mov	r12d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 112[rsp], 0
	test	r12d, r12d
	js	.L88
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, r12d
	mov	edx, 8
	call	read@PLT
	mov	r12d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 112[rsp]
.L88:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	xor	ecx, ecx
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	lea	rdx, xs[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	.p2align 4
	.p2align 3
.L89:
	mov	edi, DWORD PTR [rdx]
	add	rdx, 4
	call	relu_mask
	cdqe
	add	rcx, rax
	cmp	rdx, rbp
	jne	.L89
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], rcx
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	QWORD PTR 112[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 16[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r12d, r12d
	js	.L92
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	mov	edi, r12d
	call	read@PLT
	cmp	rax, 8
	jne	.L92
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, r14
	js	.L93
.L179:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L94:
	movsd	QWORD PTR 0[r13], xmm0
	add	r15, 8
	add	r13, 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L95
	mov	rdi, QWORD PTR 40[rsp]
	lea	rcx, cmp_d[rip]
	mov	edx, 8
	xor	r15d, r15d
	mov	esi, 7
	mov	r12, QWORD PTR 8[rsp]
	lea	r14, xs[rip]
	lea	r13, ys[rip]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	rcx, QWORD PTR 56[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC13[rip]
	lea	rdx, .LC14[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	lea	rsi, .LC11[rip]
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	mov	edi, DWORD PTR 84[rsp]
	xor	esi, esi
	call	fill
	.p2align 4
	.p2align 3
.L96:
	mov	esi, DWORD PTR 0[r13]
	mov	edi, DWORD PTR [r14]
	add	r13, 4
	add	r14, 4
	call	max_if@PLT
	cdqe
	add	r15, rax
	cmp	r13, rbx
	jne	.L96
	mov	rax, QWORD PTR 40[rsp]
	mov	r13, QWORD PTR 48[rsp]
	mov	QWORD PTR 8[rsp], r12
	mov	QWORD PTR sink[rip], r15
	mov	QWORD PTR 16[rsp], rax
.L106:
	mov	QWORD PTR 112[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	test	edi, edi
	js	.L99
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	call	read@PLT
	cmp	rax, 8
	jne	.L99
	mov	rax, QWORD PTR 112[rsp]
	mov	QWORD PTR 32[rsp], rax
.L98:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	xor	r15d, r15d
	lea	r14, xs[rip]
	lea	r12, ys[rip]
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 24[rsp], xmm0
	.p2align 4
	.p2align 3
.L100:
	mov	esi, DWORD PTR [r12]
	mov	edi, DWORD PTR [r14]
	add	r12, 4
	add	r14, 4
	call	max_if@PLT
	cdqe
	add	r15, rax
	cmp	r12, rbx
	jne	.L100
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], r15
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	rax, QWORD PTR 16[rsp]
	mov	QWORD PTR 112[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 24[rsp]
	movsd	QWORD PTR [rax], xmm0
	test	edi, edi
	js	.L103
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	call	read@PLT
	cmp	rax, 8
	jne	.L103
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, QWORD PTR 32[rsp]
	js	.L104
.L178:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L105:
	movsd	QWORD PTR 0[r13], xmm0
	add	r13, 8
	add	QWORD PTR 16[rsp], 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L106
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r12, QWORD PTR 8[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	rcx, QWORD PTR 56[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC9[rip]
	lea	rdx, .LC15[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	lea	rsi, .LC11[rip]
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	lea	rcx, xs[rip]
	lea	rdx, ys[rip]
	xor	r8d, r8d
	.p2align 4
	.p2align 3
.L107:
	mov	esi, DWORD PTR [rdx]
	mov	edi, DWORD PTR [rcx]
	add	rdx, 4
	add	rcx, 4
	call	max_tern
	cdqe
	add	r8, rax
	cmp	rdx, rbx
	jne	.L107
	mov	r13, QWORD PTR 48[rsp]
	mov	r15, QWORD PTR 40[rsp]
	mov	QWORD PTR 8[rsp], r12
	mov	QWORD PTR sink[rip], r8
.L115:
	mov	r12d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 112[rsp], 0
	test	r12d, r12d
	js	.L108
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, r12d
	mov	edx, 8
	call	read@PLT
	mov	r12d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 112[rsp]
.L108:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	xor	r9d, r9d
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	lea	rcx, xs[rip]
	lea	rdx, ys[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	.p2align 4
	.p2align 3
.L109:
	mov	esi, DWORD PTR [rdx]
	mov	edi, DWORD PTR [rcx]
	add	rdx, 4
	add	rcx, 4
	call	max_tern
	cdqe
	add	r9, rax
	cmp	rdx, rbx
	jne	.L109
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], r9
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	QWORD PTR 112[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 16[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r12d, r12d
	js	.L112
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	mov	edi, r12d
	call	read@PLT
	cmp	rax, 8
	jne	.L112
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, r14
	js	.L113
.L177:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L114:
	movsd	QWORD PTR 0[r13], xmm0
	add	r15, 8
	add	r13, 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L115
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r12, QWORD PTR 8[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	rcx, QWORD PTR 56[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC12[rip]
	lea	rdx, .LC15[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	lea	rsi, .LC11[rip]
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	lea	r8, xs[rip]
	lea	rcx, ys[rip]
	xor	r9d, r9d
	.p2align 4
	.p2align 3
.L116:
	mov	esi, DWORD PTR [rcx]
	mov	edi, DWORD PTR [r8]
	add	rcx, 4
	add	r8, 4
	call	max_mask
	cdqe
	add	r9, rax
	cmp	rcx, rbx
	jne	.L116
	mov	r13, QWORD PTR 48[rsp]
	mov	r15, QWORD PTR 40[rsp]
	mov	QWORD PTR 8[rsp], r12
	mov	QWORD PTR sink[rip], r9
.L124:
	mov	r12d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 112[rsp], 0
	test	r12d, r12d
	js	.L117
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, r12d
	mov	edx, 8
	call	read@PLT
	mov	r12d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 112[rsp]
.L117:
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	xor	r10d, r10d
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	lea	r8, xs[rip]
	lea	rcx, ys[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 16[rsp], xmm0
	.p2align 4
	.p2align 3
.L118:
	mov	esi, DWORD PTR [rcx]
	mov	edi, DWORD PTR [r8]
	add	rcx, 4
	add	r8, 4
	call	max_mask
	cdqe
	add	r10, rax
	cmp	rcx, rbx
	jne	.L118
	mov	rsi, QWORD PTR 8[rsp]
	mov	edi, 1
	mov	QWORD PTR sink[rip], r10
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 120[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC6[rip]
	cvtsi2sd	xmm1, QWORD PTR 112[rsp]
	mov	QWORD PTR 112[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 16[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r12d, r12d
	js	.L121
	mov	rsi, QWORD PTR 8[rsp]
	mov	edx, 8
	mov	edi, r12d
	call	read@PLT
	cmp	rax, 8
	jne	.L121
	mov	rax, QWORD PTR 112[rsp]
	sub	rax, r14
	js	.L122
.L176:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L123:
	movsd	QWORD PTR 0[r13], xmm0
	add	r15, 8
	add	r13, 8
	cmp	r13, QWORD PTR [rsp]
	jne	.L124
	mov	rdi, QWORD PTR 40[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r12, QWORD PTR 8[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 48[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC7[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 312[rsp]
	divsd	xmm0, QWORD PTR .LC8[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	movsd	xmm0, QWORD PTR 8[rsp]
	mov	rcx, QWORD PTR 56[rsp]
	lea	r8, .LC13[rip]
	lea	rdx, .LC15[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 376[rsp]
	lea	rsi, .LC11[rip]
	divsd	xmm1, QWORD PTR .LC8[rip]
	call	__printf_chk@PLT
	add	QWORD PTR 64[rsp], 1
	cmp	QWORD PTR 64[rsp], 3
	jne	.L125
	mov	ebx, -2
	mov	ebp, 1
.L127:
	mov	esi, ebx
	lea	rdi, 104[rsp]
	mov	DWORD PTR 104[rsp], 7
	mov	DWORD PTR 108[rsp], 7
	mov	DWORD PTR 112[rsp], 7
	call	add_pos_if@PLT
	mov	esi, ebx
	lea	rdi, 108[rsp]
	call	add_pos_goto@PLT
	mov	rdi, QWORD PTR 72[rsp]
	mov	esi, ebx
	call	add_pos_safe
	mov	esi, ebx
	xor	edi, edi
	call	add_pos_if@PLT
	mov	esi, ebx
	xor	edi, edi
	call	add_pos_goto@PLT
	mov	esi, ebx
	xor	edi, edi
	call	add_pos_safe
	mov	eax, DWORD PTR 108[rsp]
	cmp	DWORD PTR 104[rsp], eax
	je	.L174
	xor	ebp, ebp
.L126:
	add	ebx, 1
	cmp	ebx, 3
	jne	.L127
	test	ebp, ebp
	lea	rax, .LC0[rip]
	lea	rcx, .LC1[rip]
	mov	rdi, QWORD PTR stderr[rip]
	cmovne	rcx, rax
	lea	rdx, .LC16[rip]
	mov	esi, 2
	xor	eax, eax
	call	__fprintf_chk@PLT
	mov	edi, 1
	mov	esi, 2
	call	absdiff_if_o2
	mov	edx, eax
	call	relu_if_o2
	add	edx, eax
	call	max_if_o2
	add	eax, edx
	cdqe
	mov	QWORD PTR sink[rip], rax
	mov	rax, QWORD PTR 408[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L175
	add	rsp, 424
	xor	eax, eax
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	ret
.L121:
	xor	eax, eax
	sub	rax, r14
	jns	.L176
.L122:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L123
.L112:
	xor	eax, eax
	sub	rax, r14
	jns	.L177
.L113:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L114
.L103:
	xor	eax, eax
	sub	rax, QWORD PTR 32[rsp]
	jns	.L178
.L104:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L105
.L99:
	mov	QWORD PTR 32[rsp], 0
	jmp	.L98
.L92:
	xor	eax, eax
	sub	rax, r14
	jns	.L179
.L93:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L94
.L83:
	xor	eax, eax
	sub	rax, r14
	jns	.L180
.L84:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L85
.L74:
	xor	eax, eax
	sub	rax, QWORD PTR 24[rsp]
	jns	.L181
.L75:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L76
.L70:
	mov	QWORD PTR 24[rsp], 0
	jmp	.L69
.L63:
	xor	eax, eax
	sub	rax, r14
	jns	.L182
.L64:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L65
.L54:
	xor	eax, eax
	sub	rax, r14
	jns	.L183
.L55:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L56
.L45:
	xor	eax, eax
	sub	rax, QWORD PTR 32[rsp]
	jns	.L184
.L46:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L47
.L41:
	mov	QWORD PTR 32[rsp], 0
	jmp	.L40
.L174:
	cmp	DWORD PTR 112[rsp], eax
	sete	al
	movzx	eax, al
	and	ebp, eax
	jmp	.L126
.L175:
	call	__stack_chk_fail@PLT
	.size	main, .-main
	.local	ys
	.comm	ys,400000,32
	.local	xs
	.comm	xs,400000,32
	.local	dummy
	.comm	dummy,4,4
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
	.long	1090021888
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
