	.file	"optbench.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.type	cmp, @function
cmp:
	endbr64
	vmovsd	xmm0, QWORD PTR [rdi]
	vmovsd	xmm1, QWORD PTR [rsi]
	xor	eax, eax
	vcomisd	xmm0, xmm1
	seta	al
	xor	edx, edx
	vcomisd	xmm1, xmm0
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
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L4:
	vmovdqa	ymm0, YMMWORD PTR [rcx+rax]
	vpaddd	ymm0, ymm0, YMMWORD PTR [rdx+rax]
	vmovdqa	YMMWORD PTR [rsi+rax], ymm0
	add	rax, 32
	cmp	rax, 4000000
	jne	.L4
	vzeroupper
	ret
	.size	add_arrays.constprop.0, .-add_arrays.constprop.0
	.p2align 4
	.globl	add_arrays
	.type	add_arrays, @function
add_arrays:
	endbr64
	test	rcx, rcx
	je	.L38
	lea	r8, -1[rcx]
	cmp	r8, 2
	jbe	.L17
	lea	rax, -4[rdi]
	mov	r9, rax
	sub	r9, rsi
	cmp	r9, 24
	jbe	.L17
	sub	rax, rdx
	cmp	rax, 24
	jbe	.L17
	cmp	r8, 6
	mov	r8, rcx
	jbe	.L18
	shr	r8, 3
	xor	eax, eax
	sal	r8, 5
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L10:
	vmovdqu	ymm0, YMMWORD PTR [rdx+rax]
	vpaddd	ymm0, ymm0, YMMWORD PTR [rsi+rax]
	vmovdqu	YMMWORD PTR [rdi+rax], ymm0
	add	rax, 32
	cmp	rax, r8
	jne	.L10
	test	cl, 7
	je	.L36
	mov	r8, rcx
	mov	rax, rcx
	and	r8d, 7
	and	rax, -8
	lea	r9, -1[r8]
	cmp	r9, 2
	jbe	.L39
	vzeroupper
.L9:
	vmovdqu	xmm0, XMMWORD PTR [rdx+rax*4]
	vpaddd	xmm0, xmm0, XMMWORD PTR [rsi+rax*4]
	vmovdqu	XMMWORD PTR [rdi+rax*4], xmm0
	test	r8b, 3
	je	.L38
	and	r8, -4
	add	rax, r8
.L12:
	mov	r8d, DWORD PTR [rdx+rax*4]
	add	r8d, DWORD PTR [rsi+rax*4]
	mov	DWORD PTR [rdi+rax*4], r8d
	lea	r8, 1[rax]
	cmp	r8, rcx
	jnb	.L38
	mov	r8d, DWORD PTR 4[rdx+rax*4]
	add	r8d, DWORD PTR 4[rsi+rax*4]
	mov	DWORD PTR 4[rdi+rax*4], r8d
	lea	r8, 2[rax]
	cmp	r8, rcx
	jnb	.L38
	mov	edx, DWORD PTR 8[rdx+rax*4]
	add	edx, DWORD PTR 8[rsi+rax*4]
	mov	DWORD PTR 8[rdi+rax*4], edx
	ret
.L36:
	vzeroupper
.L38:
	ret
.L39:
	vzeroupper
	jmp	.L12
	.p2align 4,,10
	.p2align 3
.L17:
	xor	eax, eax
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L14:
	mov	r8d, DWORD PTR [rdx+rax*4]
	add	r8d, DWORD PTR [rsi+rax*4]
	mov	DWORD PTR [rdi+rax*4], r8d
	inc	rax
	cmp	rcx, rax
	jne	.L14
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
	lea	r10, 8[rsp]
	and	rsp, -32
	lea	rsi, b[rip]
	mov	edx, 8
	push	QWORD PTR -8[r10]
	lea	rcx, c[rip]
	vpbroadcastd	ymm2, edx
	push	rbp
	mov	rbp, rsp
	push	r15
	push	r14
	push	r13
	push	r12
	push	r10
	push	rbx
	sub	rsp, 64
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR -56[rbp], rax
	xor	eax, eax
	vmovdqa	ymm0, YMMWORD PTR .LC0[rip]
	.p2align 6
	.p2align 4,,10
	.p2align 3
.L41:
	vpslld	ymm1, ymm0, 1
	vmovdqa	YMMWORD PTR [rsi+rax], ymm0
	vpaddd	ymm0, ymm0, ymm2
	vmovdqa	YMMWORD PTR [rcx+rax], ymm1
	add	rax, 32
	cmp	rax, 4000000
	jne	.L41
	vzeroupper
	call	add_arrays.constprop.0
	lea	r15, -96[rbp]
	lea	r12, -56[rbp]
.L42:
	lea	rsi, -112[rbp]
	mov	edi, 1
	add	r15, 8
	call	clock_gettime@PLT
	vxorpd	xmm3, xmm3, xmm3
	mov	edi, 1
	vcvtsi2sd	xmm0, xmm3, QWORD PTR -104[rbp]
	vmovapd	xmm1, xmm0
	vcvtsi2sd	xmm0, xmm3, QWORD PTR -112[rbp]
	vfmadd132sd	xmm1, xmm0, QWORD PTR .LC2[rip]
	vmovq	r14, xmm1
	call	add_arrays.constprop.0
	lea	rsi, -112[rbp]
	call	clock_gettime@PLT
	vxorpd	xmm3, xmm3, xmm3
	vmovq	xmm4, r14
	vcvtsi2sd	xmm0, xmm3, QWORD PTR -104[rbp]
	vcvtsi2sd	xmm1, xmm3, QWORD PTR -112[rbp]
	vfmadd132sd	xmm0, xmm1, QWORD PTR .LC2[rip]
	vsubsd	xmm0, xmm0, xmm4
	vmovsd	QWORD PTR -8[r15], xmm0
	cmp	r12, r15
	jne	.L42
	mov	eax, DWORD PTR a[rip+3999996]
	mov	esi, 5
	lea	rdi, -96[rbp]
	lea	rcx, cmp[rip]
	mov	edx, 8
	mov	DWORD PTR sink[rip], eax
	call	qsort@PLT
	vmovsd	xmm0, QWORD PTR .LC3[rip]
	lea	rsi, .LC5[rip]
	mov	edi, 2
	mov	eax, 1
	vmulsd	xmm0, xmm0, QWORD PTR -80[rbp]
	vdivsd	xmm0, xmm0, QWORD PTR .LC4[rip]
	call	__printf_chk@PLT
	mov	rax, QWORD PTR -56[rbp]
	sub	rax, QWORD PTR fs:40
	jne	.L47
	add	rsp, 64
	xor	eax, eax
	pop	rbx
	pop	r10
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	pop	rbp
	lea	rsp, -8[r10]
	ret
.L47:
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
	.section	.rodata.cst32,"aM",@progbits,32
	.align 32
.LC0:
	.long	0
	.long	1
	.long	2
	.long	3
	.long	4
	.long	5
	.long	6
	.long	7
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
