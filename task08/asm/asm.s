	.file	"asm.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.type	now, @function
now:
	sub	rsp, 40
	mov	edi, 1
	mov	rsi, QWORD PTR fs:40
	mov	QWORD PTR 24[rsp], rsi
	mov	rsi, rsp
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 8[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC0[rip]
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
	.p2align 4
	.globl	add_asm
	.type	add_asm, @function
add_asm:
	endbr64
	mov	rax, rdi
#APP
# 8 "8_asm/asm.c" 1
	add rsi, rax
# 0 "" 2
#NO_APP
	ret
	.size	add_asm, .-add_asm
	.p2align 4
	.globl	add_c
	.type	add_c, @function
add_c:
	endbr64
	lea	rax, [rdi+rsi]
	ret
	.size	add_c, .-add_c
	.p2align 4
	.globl	two_nv
	.type	two_nv, @function
two_nv:
	endbr64
#APP
# 20 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	ecx, edx
	mov	esi, eax
	sal	rcx, 32
#APP
# 20 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	or	rcx, rsi
	sal	rdx, 32
	mov	eax, eax
	or	rdx, rax
	mov	rax, rcx
	sub	rax, rdx
	ret
	.size	two_nv, .-two_nv
	.p2align 4
	.globl	two_v
	.type	two_v, @function
two_v:
	endbr64
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	ecx, edx
	mov	esi, eax
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rcx, 32
	sal	rdx, 32
	mov	eax, eax
	or	rcx, rsi
	or	rdx, rax
	mov	rax, rcx
	sub	rax, rdx
	ret
	.size	two_v, .-two_v
	.p2align 4
	.globl	mem_v
	.type	mem_v, @function
mem_v:
	endbr64
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rdx, 32
	mov	eax, eax
	or	rax, rdx
	ret
	.size	mem_v, .-mem_v
	.p2align 4
	.globl	mem_clb
	.type	mem_clb, @function
mem_clb:
	endbr64
#APP
# 25 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rdx, 32
	mov	eax, eax
	or	rax, rdx
	ret
	.size	mem_clb, .-mem_clb
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC5:
	.string	"add_asm(%ld, %ld) = %ld, a+b = %ld\n"
	.align 8
.LC8:
	.base64	"VFNDOiAlLjNmINCT0JPRhiAocmR0c2MvY2xvY2tfZ2V0dGltZSDQt9CwIDAuMiDRgSk7IF9fcmR0c2MgLSBhc20gPSAlbGxkINGC0LjQutC+0LIKAA=="
	.align 8
.LC10:
	.base64	"0L/Rg9GB0YLQvtC5INGG0LjQutC7OiAlLjJmINGC0LjQutCwL9C40YLQtdGALCDQt9Cw0LLQuNGB0LjQvNGL0LUg0LfQsNCz0YDRg9C30LrQuDogJS4yZiDRgtC40LrQsC/QuNGC0LXRgAoA"
	.align 8
.LC11:
	.base64	"0L/QvtC00YDRj9C0IChtaW4g0LjQtyAxMDApOiByZHRzYyAlbGx1LCByZHRzY3AgJWxsdSwgbGZlbmNlK3JkdHNjICVsbHUg0YLQuNC60L7QsgoA"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	push	r15
	push	r14
	push	r13
	push	r12
	push	rbp
	push	rbx
	sub	rsp, 136
	movdqa	xmm0, XMMWORD PTR .LC1[rip]
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 120[rsp], rax
	xor	eax, eax
	lea	rbx, 48[rsp]
	lea	rbp, 112[rsp]
	movaps	XMMWORD PTR 48[rsp], xmm0
	movdqa	xmm0, XMMWORD PTR .LC2[rip]
	movaps	XMMWORD PTR 64[rsp], xmm0
	movdqa	xmm0, XMMWORD PTR .LC3[rip]
	movaps	XMMWORD PTR 80[rsp], xmm0
	movdqa	xmm0, XMMWORD PTR .LC4[rip]
	movaps	XMMWORD PTR 96[rsp], xmm0
.L13:
	mov	rcx, QWORD PTR 8[rbx]
	mov	rdx, QWORD PTR [rbx]
	add	rbx, 16
	mov	rsi, rcx
	mov	rdi, rdx
	call	add_c
	mov	r9, rax
	call	add_asm
	lea	rsi, .LC5[rip]
	mov	edi, 2
	mov	r8, rax
	xor	eax, eax
	call	__printf_chk@PLT
	cmp	rbp, rbx
	jne	.L13
	call	now
	movsd	QWORD PTR [rsp], xmm0
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rdx, 32
	mov	eax, eax
	mov	rbx, rdx
	or	rbx, rax
	rdtsc
	mov	rbp, rax
	sal	rdx, 32
	lea	r13, 32[rsp]
	or	rbp, rdx
	.p2align 4
	.p2align 3
.L14:
	mov	rsi, r13
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 40[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC0[rip]
	cvtsi2sd	xmm1, QWORD PTR 32[rsp]
	movsd	xmm4, QWORD PTR .LC6[rip]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR [rsp]
	comisd	xmm4, xmm0
	ja	.L14
	call	now
	movapd	xmm1, xmm0
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rdx, 32
	mov	eax, eax
	sub	rbp, rbx
	or	rdx, rax
	sub	rdx, rbx
	js	.L15
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rdx
.L16:
	subsd	xmm1, QWORD PTR [rsp]
	mov	rdx, rbp
	mov	edi, 2
	mov	eax, 1
	lea	rsi, .LC8[rip]
	divsd	xmm0, xmm1
	divsd	xmm0, QWORD PTR .LC7[rip]
	call	__printf_chk@PLT
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	eax, eax
	sal	rdx, 32
	or	rdx, rax
	mov	eax, 10000000
	mov	r10, rdx
	.p2align 3
	.p2align 4
	.p2align 3
.L17:
	sub	rax, 2
	jne	.L17
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	eax, eax
	sal	rdx, 32
	mov	edi, 2654404609
	lea	rsi, chain[rip]
	or	rdx, rax
	mov	eax, 1
	mov	r9, rdx
	mov	rdx, rsi
	.p2align 5
	.p2align 4
	.p2align 3
.L18:
	movzx	ecx, ax
	add	rax, 40503
	add	rdx, 8
	mov	QWORD PTR -8[rdx], rcx
	cmp	rax, rdi
	jne	.L18
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	eax, eax
	sal	rdx, 32
	xor	ecx, ecx
	or	rdx, rax
	mov	eax, 10000000
	mov	r8, rdx
	.p2align 4
	.p2align 4
	.p2align 3
.L19:
	mov	rcx, QWORD PTR [rsi+rcx*8]
	mov	rcx, QWORD PTR [rsi+rcx*8]
	sub	rax, 2
	jne	.L19
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	rdx, 32
	mov	eax, eax
	mov	QWORD PTR vsink[rip], rcx
	mov	r15, r13
	mov	rsi, rdx
	mov	QWORD PTR [rsp], r10
	mov	r14d, 100
	mov	rbx, -1
	or	rsi, rax
	mov	QWORD PTR 8[rsp], r9
	mov	rbp, -1
	mov	r12, -1
	mov	QWORD PTR 16[rsp], r8
	mov	QWORD PTR 24[rsp], rsi
	.p2align 4
	.p2align 3
.L20:
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	r10d, edx
	mov	r8d, eax
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	mov	r11d, edx
	mov	esi, eax
	rdtscp
	mov	r9, rax
	sal	rdx, 32
	or	r9, rdx
	rdtscp
	mov	DWORD PTR [r15], ecx
	mov	rdi, rax
	sal	rdx, 32
	or	rdi, rdx
	lfence
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	lfence
	mov	ecx, edx
	mov	r13d, eax
#APP
# 15 "8_asm/asm.c" 1
	rdtsc
# 0 "" 2
#NO_APP
	sal	r11, 32
	sal	r10, 32
	mov	eax, eax
	or	rsi, r11
	or	r8, r10
	sub	rsi, r8
	cmp	rbx, rsi
	cmova	rbx, rsi
	sub	rdi, r9
	cmp	rbp, rdi
	cmova	rbp, rdi
	sal	rdx, 32
	sal	rcx, 32
	or	rdx, rax
	or	rcx, r13
	sub	rdx, rcx
	cmp	r12, rdx
	cmova	r12, rdx
	sub	r14d, 1
	jne	.L20
	mov	r10, QWORD PTR [rsp]
	mov	r9, QWORD PTR 8[rsp]
	mov	rsi, QWORD PTR 24[rsp]
	sub	rsi, QWORD PTR 16[rsp]
	js	.L21
	pxor	xmm1, xmm1
	cvtsi2sd	xmm1, rsi
.L22:
	movsd	xmm2, QWORD PTR .LC9[rip]
	divsd	xmm1, xmm2
	sub	r9, r10
	js	.L23
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, r9
.L24:
	lea	rsi, .LC10[rip]
	mov	edi, 2
	mov	eax, 2
	divsd	xmm0, xmm2
	call	__printf_chk@PLT
	mov	rdx, rbx
	mov	rcx, rbp
	mov	edi, 2
	lea	rsi, .LC11[rip]
	mov	r8, r12
	xor	eax, eax
	call	__printf_chk@PLT
	call	two_nv
	mov	rdi, rax
	call	two_v
	add	rdi, rax
	call	mem_v
	add	rdi, rax
	call	mem_clb
	add	rax, rdi
	mov	QWORD PTR vsink[rip], rax
	mov	rax, QWORD PTR 120[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L35
	add	rsp, 136
	xor	eax, eax
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	ret
.L15:
	mov	rax, rdx
	and	edx, 1
	pxor	xmm0, xmm0
	shr	rax
	or	rax, rdx
	cvtsi2sd	xmm0, rax
	addsd	xmm0, xmm0
	jmp	.L16
.L23:
	mov	rax, r9
	and	r9d, 1
	pxor	xmm0, xmm0
	shr	rax
	or	rax, r9
	cvtsi2sd	xmm0, rax
	addsd	xmm0, xmm0
	jmp	.L24
.L21:
	mov	rax, rsi
	and	esi, 1
	pxor	xmm1, xmm1
	shr	rax
	or	rax, rsi
	cvtsi2sd	xmm1, rax
	addsd	xmm1, xmm1
	jmp	.L22
.L35:
	call	__stack_chk_fail@PLT
	.size	main, .-main
	.globl	chain
	.bss
	.align 32
	.type	chain, @object
	.size	chain, 524288
chain:
	.zero	524288
	.globl	vsink
	.align 8
	.type	vsink, @object
	.size	vsink, 8
vsink:
	.zero	8
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC0:
	.long	-400107883
	.long	1041313291
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC1:
	.quad	2
	.quad	3
	.align 16
.LC2:
	.quad	-5
	.quad	3
	.align 16
.LC3:
	.quad	-7
	.quad	-8
	.align 16
.LC4:
	.quad	100
	.quad	-200
	.section	.rodata.cst8
	.align 8
.LC6:
	.long	-1717986918
	.long	1070176665
	.align 8
.LC7:
	.long	0
	.long	1104006501
	.align 8
.LC9:
	.long	0
	.long	1097011920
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
