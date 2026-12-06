	.file	"ilp.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.type	sum_k1, @function
sum_k1:
	endbr64
	test	rsi, rsi
	je	.L4
	lea	rax, [rdi+rsi*4]
	and	esi, 1
	pxor	xmm0, xmm0
	je	.L3
	addss	xmm0, DWORD PTR [rdi]
	add	rdi, 4
	cmp	rdi, rax
	je	.L12
	.p2align 5
	.p2align 4
	.p2align 3
.L3:
	addss	xmm0, DWORD PTR [rdi]
	add	rdi, 8
	addss	xmm0, DWORD PTR -4[rdi]
	cmp	rdi, rax
	jne	.L3
	ret
	.p2align 4,,10
	.p2align 3
.L4:
	pxor	xmm0, xmm0
	ret
.L12:
	ret
	.size	sum_k1, .-sum_k1
	.p2align 4
	.type	sum_k2, @function
sum_k2:
	endbr64
	cmp	rsi, 1
	jbe	.L17
	lea	rcx, -2[rsi]
	pxor	xmm0, xmm0
	mov	rax, rdi
	mov	rdx, rcx
	movaps	xmm1, xmm0
	shr	rdx
	lea	rdx, 8[rdi+rdx*8]
	.p2align 5
	.p2align 4
	.p2align 3
.L15:
	addss	xmm1, DWORD PTR [rax]
	addss	xmm0, DWORD PTR 4[rax]
	add	rax, 8
	cmp	rax, rdx
	jne	.L15
	and	rcx, -2
	add	rcx, 2
.L14:
	cmp	rcx, rsi
	jnb	.L16
	addss	xmm1, DWORD PTR [rdi+rcx*4]
.L16:
	addss	xmm0, xmm1
	ret
	.p2align 4,,10
	.p2align 3
.L17:
	pxor	xmm0, xmm0
	xor	ecx, ecx
	movaps	xmm1, xmm0
	jmp	.L14
	.size	sum_k2, .-sum_k2
	.p2align 4
	.type	sum_k4, @function
sum_k4:
	endbr64
	cmp	rsi, 3
	jbe	.L24
	lea	rcx, -4[rsi]
	pxor	xmm2, xmm2
	mov	rax, rdi
	movaps	xmm1, xmm2
	movaps	xmm3, xmm2
	movaps	xmm0, xmm2
	mov	rdx, rcx
	shr	rdx, 2
	sal	rdx, 4
	lea	rdx, 16[rdi+rdx]
	.p2align 5
	.p2align 4
	.p2align 3
.L21:
	addss	xmm0, DWORD PTR [rax]
	addss	xmm3, DWORD PTR 4[rax]
	add	rax, 16
	addss	xmm1, DWORD PTR -8[rax]
	addss	xmm2, DWORD PTR -4[rax]
	cmp	rdx, rax
	jne	.L21
	and	rcx, -4
	lea	rax, 4[rcx]
.L20:
	cmp	rax, rsi
	jnb	.L22
	lea	rax, [rdi+rax*4]
	lea	rdx, [rdi+rsi*4]
.L23:
	addss	xmm0, DWORD PTR [rax]
	add	rax, 4
	cmp	rdx, rax
	jne	.L23
.L22:
	addss	xmm0, xmm3
	addss	xmm1, xmm2
	addss	xmm0, xmm1
	ret
	.p2align 4,,10
	.p2align 3
.L24:
	pxor	xmm2, xmm2
	xor	eax, eax
	movaps	xmm1, xmm2
	movaps	xmm3, xmm2
	movaps	xmm0, xmm2
	jmp	.L20
	.size	sum_k4, .-sum_k4
	.p2align 4
	.type	sum_k8, @function
sum_k8:
	endbr64
	cmp	rsi, 7
	jbe	.L32
	lea	rcx, -8[rsi]
	pxor	xmm7, xmm7
	mov	rax, rdi
	movaps	xmm3, xmm7
	movaps	xmm6, xmm7
	movaps	xmm1, xmm7
	mov	rdx, rcx
	movaps	xmm5, xmm7
	shr	rdx, 3
	movaps	xmm2, xmm7
	movaps	xmm4, xmm7
	sal	rdx, 5
	movaps	xmm0, xmm7
	lea	rdx, 32[rdi+rdx]
	.p2align 6
	.p2align 4
	.p2align 3
.L29:
	addss	xmm0, DWORD PTR [rax]
	addss	xmm4, DWORD PTR 4[rax]
	add	rax, 32
	addss	xmm2, DWORD PTR -24[rax]
	addss	xmm5, DWORD PTR -20[rax]
	addss	xmm1, DWORD PTR -16[rax]
	addss	xmm6, DWORD PTR -12[rax]
	addss	xmm3, DWORD PTR -8[rax]
	addss	xmm7, DWORD PTR -4[rax]
	cmp	rdx, rax
	jne	.L29
	and	rcx, -8
	lea	rax, 8[rcx]
.L28:
	cmp	rax, rsi
	jnb	.L30
	lea	rdx, [rdi+rsi*4]
	lea	rax, [rdi+rax*4]
	mov	rcx, rdx
	sub	rcx, rax
	and	ecx, 4
	je	.L31
	addss	xmm0, DWORD PTR [rax]
	add	rax, 4
	cmp	rdx, rax
	je	.L30
	.p2align 5
	.p2align 4
	.p2align 3
.L31:
	addss	xmm0, DWORD PTR [rax]
	add	rax, 8
	addss	xmm0, DWORD PTR -4[rax]
	cmp	rdx, rax
	jne	.L31
.L30:
	addss	xmm0, xmm4
	addss	xmm2, xmm5
	addss	xmm1, xmm6
	addss	xmm3, xmm7
	addss	xmm0, xmm2
	addss	xmm1, xmm3
	addss	xmm0, xmm1
	ret
	.p2align 4,,10
	.p2align 3
.L32:
	pxor	xmm7, xmm7
	xor	eax, eax
	movaps	xmm3, xmm7
	movaps	xmm6, xmm7
	movaps	xmm1, xmm7
	movaps	xmm5, xmm7
	movaps	xmm2, xmm7
	movaps	xmm4, xmm7
	movaps	xmm0, xmm7
	jmp	.L28
	.size	sum_k8, .-sum_k8
	.p2align 4
	.type	poly_horner, @function
poly_horner:
	endbr64
	mov	r8, rdi
	mov	r9, rsi
	mov	rdi, rdx
	mov	rsi, rcx
	test	rdx, rdx
	je	.L40
	xor	ecx, ecx
	lea	r10, 60[rsi]
	lea	rdx, -4[rsi]
	.p2align 4
	.p2align 3
.L43:
	movss	xmm0, DWORD PTR 64[rsi]
	movss	xmm1, DWORD PTR [r8+rcx*4]
	mov	rax, r10
	.p2align 5
	.p2align 4
	.p2align 3
.L42:
	mulss	xmm0, xmm1
	sub	rax, 4
	addss	xmm0, DWORD PTR 4[rax]
	cmp	rdx, rax
	jne	.L42
	movss	DWORD PTR [r9+rcx*4], xmm0
	add	rcx, 1
	cmp	rdi, rcx
	jne	.L43
.L40:
	ret
	.size	poly_horner, .-poly_horner
	.p2align 4
	.type	poly_estrin, @function
poly_estrin:
	endbr64
	test	rdx, rdx
	je	.L49
	xor	eax, eax
	.p2align 4
	.p2align 3
.L51:
	movss	xmm1, DWORD PTR [rdi+rax*4]
	movss	xmm0, DWORD PTR 60[rcx]
	movss	xmm2, DWORD PTR 52[rcx]
	movss	xmm6, DWORD PTR 36[rcx]
	mulss	xmm0, xmm1
	movaps	xmm5, xmm1
	mulss	xmm5, xmm1
	addss	xmm0, DWORD PTR 56[rcx]
	mulss	xmm2, xmm1
	addss	xmm2, DWORD PTR 48[rcx]
	mulss	xmm6, xmm1
	addss	xmm6, DWORD PTR 32[rcx]
	mulss	xmm0, xmm5
	movaps	xmm4, xmm5
	mulss	xmm4, xmm5
	addss	xmm0, xmm2
	movss	xmm2, DWORD PTR 44[rcx]
	movaps	xmm3, xmm4
	mulss	xmm2, xmm1
	addss	xmm2, DWORD PTR 40[rcx]
	mulss	xmm0, xmm4
	mulss	xmm3, xmm4
	mulss	xmm2, xmm5
	addss	xmm2, xmm6
	movss	xmm6, DWORD PTR 20[rcx]
	mulss	xmm6, xmm1
	addss	xmm0, xmm2
	movss	xmm2, DWORD PTR 28[rcx]
	addss	xmm6, DWORD PTR 16[rcx]
	mulss	xmm2, xmm1
	addss	xmm2, DWORD PTR 24[rcx]
	mulss	xmm0, xmm3
	mulss	xmm3, xmm3
	mulss	xmm3, DWORD PTR 64[rcx]
	mulss	xmm2, xmm5
	addss	xmm2, xmm6
	mulss	xmm2, xmm4
	movss	xmm4, DWORD PTR 12[rcx]
	mulss	xmm4, xmm1
	addss	xmm4, DWORD PTR 8[rcx]
	mulss	xmm1, DWORD PTR 4[rcx]
	addss	xmm1, DWORD PTR [rcx]
	mulss	xmm4, xmm5
	addss	xmm1, xmm4
	addss	xmm1, xmm2
	addss	xmm0, xmm1
	addss	xmm0, xmm3
	movss	DWORD PTR [rsi+rax*4], xmm0
	add	rax, 1
	cmp	rdx, rax
	jne	.L51
.L49:
	ret
	.size	poly_estrin, .-poly_estrin
	.p2align 4
	.type	poly_horner4, @function
poly_horner4:
	endbr64
	push	rbp
	mov	r10, rdi
	mov	r11, rsi
	mov	r8, rcx
	push	rbx
	mov	rbx, rdx
	cmp	rdx, 3
	jbe	.L63
	mov	rcx, rdi
	lea	rdi, -4[rdx]
	lea	r9, 60[r8]
	mov	rax, rdi
	lea	rdx, -4[r8]
	shr	rax, 2
	sal	rax, 4
	lea	rbp, 16[r10+rax]
	.p2align 4
	.p2align 3
.L59:
	movss	xmm1, DWORD PTR 64[r8]
	movss	xmm8, DWORD PTR [rcx]
	mov	rax, r9
	movss	xmm7, DWORD PTR 4[rcx]
	movss	xmm6, DWORD PTR 8[rcx]
	movss	xmm5, DWORD PTR 12[rcx]
	movaps	xmm2, xmm1
	movaps	xmm3, xmm1
	movaps	xmm4, xmm1
	.p2align 6
	.p2align 4
	.p2align 3
.L58:
	mulss	xmm1, xmm8
	movss	xmm0, DWORD PTR [rax]
	sub	rax, 4
	mulss	xmm4, xmm7
	mulss	xmm3, xmm6
	mulss	xmm2, xmm5
	addss	xmm1, xmm0
	addss	xmm4, xmm0
	addss	xmm3, xmm0
	addss	xmm2, xmm0
	cmp	rdx, rax
	jne	.L58
	add	rcx, 16
	movss	DWORD PTR [rsi], xmm1
	add	rsi, 16
	movss	DWORD PTR -12[rsi], xmm4
	movss	DWORD PTR -8[rsi], xmm3
	movss	DWORD PTR -4[rsi], xmm2
	cmp	rbp, rcx
	jne	.L59
	and	rdi, -4
	lea	rcx, 4[rdi]
.L57:
	cmp	rcx, rbx
	jnb	.L56
	lea	r9, 60[r8]
	lea	rdx, -4[r8]
.L62:
	movss	xmm0, DWORD PTR 64[r8]
	movss	xmm1, DWORD PTR [r10+rcx*4]
	mov	rax, r9
	.p2align 5
	.p2align 4
	.p2align 3
.L61:
	mulss	xmm0, xmm1
	sub	rax, 4
	addss	xmm0, DWORD PTR 4[rax]
	cmp	rdx, rax
	jne	.L61
	movss	DWORD PTR [r11+rcx*4], xmm0
	add	rcx, 1
	cmp	rbx, rcx
	jne	.L62
.L56:
	pop	rbx
	pop	rbp
	ret
.L63:
	xor	ecx, ecx
	jmp	.L57
	.size	poly_horner4, .-poly_horner4
	.p2align 4
	.type	median5, @function
median5:
	xor	esi, esi
	mov	rdx, rdi
	cmp	rsi, 4
	je	.L70
.L77:
	mov	eax, 3
	sub	eax, esi
	add	rax, rsi
	lea	rcx, 8[rdi+rax*8]
	mov	rax, rdx
.L73:
	movsd	xmm1, QWORD PTR 8[rax]
	movsd	xmm0, QWORD PTR [rdx]
	comisd	xmm0, xmm1
	jbe	.L71
	movsd	QWORD PTR [rdx], xmm1
	movsd	QWORD PTR 8[rax], xmm0
.L71:
	add	rax, 8
	cmp	rax, rcx
	jne	.L73
	add	rsi, 1
	add	rdx, 8
	cmp	rsi, 4
	jne	.L77
.L70:
	movsd	xmm0, QWORD PTR 16[rdi]
	ret
	.size	median5, .-median5
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC4:
	.string	"sum  %-4s %8.3f ns/el\n"
	.text
	.p2align 4
	.type	bench_sum, @function
bench_sum:
	push	r15
	push	r14
	mov	r14, rdi
	lea	rdi, a[rip]
	push	r13
	push	r12
	push	rbp
	push	rbx
	sub	rsp, 88
	mov	rbp, QWORD PTR fs:40
	mov	QWORD PTR 72[rsp], rbp
	mov	rbp, rsi
	mov	esi, 1000000
	lea	r15, 32[rsp]
	lea	r12, 72[rsp]
	call	rbp
	movss	DWORD PTR sink[rip], xmm0
.L79:
	lea	rsi, 16[rsp]
	mov	edi, 1
	add	r15, 8
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 24[rsp]
	mulsd	xmm0, QWORD PTR .LC1[rip]
	cvtsi2sd	xmm1, QWORD PTR 16[rsp]
	mov	esi, 1000000
	lea	rdi, a[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	rbp
	lea	rsi, 16[rsp]
	mov	edi, 1
	movss	DWORD PTR sink[rip], xmm0
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 24[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC1[rip]
	cvtsi2sd	xmm1, QWORD PTR 16[rsp]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR -8[r15], xmm0
	cmp	r15, r12
	jne	.L79
	lea	rdi, 32[rsp]
	call	median5
	mov	rax, QWORD PTR 72[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L84
	mulsd	xmm0, QWORD PTR .LC2[rip]
	mov	rdx, r14
	mov	edi, 2
	mov	eax, 1
	divsd	xmm0, QWORD PTR .LC3[rip]
	add	rsp, 88
	lea	rsi, .LC4[rip]
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	jmp	__printf_chk@PLT
.L84:
	call	__stack_chk_fail@PLT
	.size	bench_sum, .-bench_sum
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"poly %-7s %8.3f ns/el, checksum=%g\n"
	.text
	.p2align 4
	.type	bench_poly, @function
bench_poly:
	push	r15
	lea	rcx, c[rip]
	mov	edx, 1000000
	push	r14
	push	r13
	push	r12
	push	rbp
	push	rbx
	lea	rbx, y[rip]
	lea	r15, 4000000[rbx]
	sub	rsp, 104
	mov	QWORD PTR 24[rsp], rdi
	lea	r14, 88[rsp]
	lea	rbp, 32[rsp]
	lea	rdi, x[rip]
	mov	r12, QWORD PTR fs:40
	mov	QWORD PTR 88[rsp], r12
	mov	r12, rsi
	mov	rsi, rbx
	call	r12
	lea	rax, 48[rsp]
	mov	QWORD PTR 16[rsp], rax
	mov	r13, rax
.L87:
	mov	rsi, rbp
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	mov	rsi, rbx
	cvtsi2sd	xmm0, QWORD PTR 40[rsp]
	mulsd	xmm0, QWORD PTR .LC1[rip]
	mov	edx, 1000000
	cvtsi2sd	xmm1, QWORD PTR 32[rsp]
	lea	rcx, c[rip]
	lea	rdi, x[rip]
	lea	rbx, y[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	r12
	mov	rsi, rbp
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	mov	rax, rbx
	cvtsi2sd	xmm0, QWORD PTR 40[rsp]
	mulsd	xmm0, QWORD PTR .LC1[rip]
	cvtsi2sd	xmm1, QWORD PTR 32[rsp]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	pxor	xmm1, xmm1
	movsd	QWORD PTR 0[r13], xmm0
	.p2align 5
	.p2align 4
	.p2align 3
.L86:
	addss	xmm1, DWORD PTR [rax]
	add	rax, 8
	addss	xmm1, DWORD PTR -4[rax]
	cmp	r15, rax
	jne	.L86
	add	r13, 8
	cmp	r13, r14
	jne	.L87
	mov	rdi, QWORD PTR 16[rsp]
	movss	DWORD PTR sink[rip], xmm1
	cvtss2sd	xmm1, xmm1
	movsd	QWORD PTR 8[rsp], xmm1
	call	median5
	movsd	xmm1, QWORD PTR 8[rsp]
	mov	rax, QWORD PTR 88[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L94
	mov	rdx, QWORD PTR 24[rsp]
	mov	edi, 2
	mov	eax, 2
	lea	rsi, .LC5[rip]
	mulsd	xmm0, QWORD PTR .LC2[rip]
	divsd	xmm0, QWORD PTR .LC3[rip]
	add	rsp, 104
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	jmp	__printf_chk@PLT
.L94:
	call	__stack_chk_fail@PLT
	.size	bench_poly, .-bench_poly
	.section	.rodata.str1.1
.LC9:
	.string	"k1"
.LC10:
	.string	"k2"
.LC11:
	.string	"k4"
.LC12:
	.string	"k8"
.LC13:
	.string	"horner"
.LC14:
	.string	"estrin"
.LC15:
	.string	"horner4"
.LC17:
	.string	"maxdiff horner/estrin = %g\n"
.LC18:
	.string	"maxdiff horner/horner4 = %g\n"
.LC19:
	.string	"sum diff k1/k8 = %g\n"
.LC20:
	.string	"sink = %g\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	movabs	rsi, 2361183241434822607
	push	rbp
	xor	ecx, ecx
	push	rbx
	sub	rsp, 8
	movss	xmm3, DWORD PTR .LC6[rip]
	movss	xmm2, DWORD PTR .LC7[rip]
	movss	xmm1, DWORD PTR .LC8[rip]
	.p2align 4
	.p2align 3
.L96:
	mov	rdx, rcx
	pxor	xmm0, xmm0
	shr	rdx, 3
	mov	rax, rdx
	mul	rsi
	mov	rax, rcx
	shr	rdx, 4
	imul	rdx, rdx, 1000
	sub	rax, rdx
	cvtsi2ss	xmm0, rax
	lea	rax, a[rip]
	divss	xmm0, xmm3
	movss	DWORD PTR [rax+rcx*4], xmm0
	pxor	xmm0, xmm0
	lea	rax, x[rip]
	cvtsi2ss	xmm0, rcx
	addss	xmm0, xmm0
	divss	xmm0, xmm2
	subss	xmm0, xmm1
	movss	DWORD PTR [rax+rcx*4], xmm0
	add	rcx, 1
	cmp	rcx, 1000000
	jne	.L96
	mov	eax, 1
	lea	rdx, c[rip-4]
	.p2align 5
	.p2align 4
	.p2align 3
.L97:
	pxor	xmm2, xmm2
	movaps	xmm0, xmm1
	cvtsi2ss	xmm2, eax
	divss	xmm0, xmm2
	movss	DWORD PTR [rdx+rax*4], xmm0
	add	rax, 1
	cmp	rax, 18
	jne	.L97
	lea	rsi, sum_k1[rip]
	lea	rdi, .LC9[rip]
	call	bench_sum
	lea	rsi, sum_k2[rip]
	lea	rdi, .LC10[rip]
	call	bench_sum
	lea	rsi, sum_k4[rip]
	lea	rdi, .LC11[rip]
	call	bench_sum
	lea	rsi, sum_k8[rip]
	lea	rdi, .LC12[rip]
	call	bench_sum
	lea	rsi, poly_horner[rip]
	lea	rdi, .LC13[rip]
	call	bench_poly
	lea	rsi, poly_estrin[rip]
	lea	rdi, .LC14[rip]
	call	bench_poly
	lea	rbp, y[rip]
	lea	rsi, poly_horner4[rip]
	lea	rdi, .LC15[rip]
	lea	rbx, y2[rip]
	call	bench_poly
	lea	rcx, c[rip]
	mov	rsi, rbp
	mov	edx, 1000000
	lea	rdi, x[rip]
	call	poly_horner
	lea	rcx, c[rip]
	mov	rsi, rbx
	mov	edx, 1000000
	lea	rdi, x[rip]
	call	poly_estrin
	pxor	xmm1, xmm1
	xor	eax, eax
	.p2align 6
	.p2align 4
	.p2align 3
.L98:
	movss	xmm0, DWORD PTR 0[rbp+rax*4]
	subss	xmm0, DWORD PTR [rbx+rax*4]
	add	rax, 1
	andps	xmm0, XMMWORD PTR .LC16[rip]
	maxss	xmm0, xmm1
	movaps	xmm1, xmm0
	cmp	rax, 1000000
	jne	.L98
	lea	rsi, .LC17[rip]
	mov	edi, 2
	mov	eax, 1
	cvtss2sd	xmm0, xmm0
	call	__printf_chk@PLT
	lea	rcx, c[rip]
	mov	rsi, rbx
	mov	edx, 1000000
	lea	rdi, x[rip]
	call	poly_horner4
	pxor	xmm1, xmm1
	xor	eax, eax
	.p2align 6
	.p2align 4
	.p2align 3
.L99:
	movss	xmm0, DWORD PTR 0[rbp+rax*4]
	subss	xmm0, DWORD PTR [rbx+rax*4]
	add	rax, 1
	andps	xmm0, XMMWORD PTR .LC16[rip]
	maxss	xmm0, xmm1
	movaps	xmm1, xmm0
	cmp	rax, 1000000
	jne	.L99
	lea	rsi, .LC18[rip]
	mov	edi, 2
	mov	eax, 1
	cvtss2sd	xmm0, xmm0
	call	__printf_chk@PLT
	lea	rax, a[rip]
	pxor	xmm8, xmm8
	lea	rdx, 4000000[rax]
	.p2align 5
	.p2align 4
	.p2align 3
.L100:
	addss	xmm8, DWORD PTR [rax]
	add	rax, 8
	addss	xmm8, DWORD PTR -4[rax]
	cmp	rdx, rax
	jne	.L100
	mov	esi, 1000000
	lea	rdi, a[rip]
	call	sum_k8
	mov	edi, 2
	mov	eax, 1
	lea	rsi, .LC19[rip]
	subss	xmm8, xmm0
	andps	xmm8, XMMWORD PTR .LC16[rip]
	pxor	xmm0, xmm0
	cvtss2sd	xmm0, xmm8
	call	__printf_chk@PLT
	mov	edi, 2
	movss	xmm0, DWORD PTR sink[rip]
	lea	rsi, .LC20[rip]
	mov	eax, 1
	cvtss2sd	xmm0, xmm0
	call	__printf_chk@PLT
	add	rsp, 8
	xor	eax, eax
	pop	rbx
	pop	rbp
	ret
	.size	main, .-main
	.local	sink
	.comm	sink,4,4
	.local	c
	.comm	c,68,32
	.local	y2
	.comm	y2,4000000,32
	.local	y
	.comm	y,4000000,32
	.local	x
	.comm	x,4000000,32
	.local	a
	.comm	a,4000000,32
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC1:
	.long	-400107883
	.long	1041313291
	.align 8
.LC2:
	.long	0
	.long	1104006501
	.align 8
.LC3:
	.long	0
	.long	1093567616
	.section	.rodata.cst4,"aM",@progbits,4
	.align 4
.LC6:
	.long	1148846080
	.align 4
.LC7:
	.long	1232348160
	.align 4
.LC8:
	.long	1065353216
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC16:
	.long	2147483647
	.long	0
	.long	0
	.long	0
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
