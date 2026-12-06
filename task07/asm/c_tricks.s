	.file	"c_tricks.c"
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
	.globl	cnt_cmp
	.type	cnt_cmp, @function
cnt_cmp:
	endbr64
	test	rsi, rsi
	je	.L6
	add	rsi, rdi
	xor	edx, edx
	.p2align 5
	.p2align 4
	.p2align 3
.L5:
	movzx	eax, BYTE PTR [rdi]
	sub	eax, 97
	cmp	al, 25
	setbe	al
	add	rdi, 1
	movzx	eax, al
	add	rdx, rax
	cmp	rsi, rdi
	jne	.L5
	mov	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L6:
	xor	edx, edx
	mov	rax, rdx
	ret
	.size	cnt_cmp, .-cnt_cmp
	.p2align 4
	.globl	cnt_tab
	.type	cnt_tab, @function
cnt_tab:
	endbr64
	test	rsi, rsi
	je	.L11
	add	rsi, rdi
	xor	eax, eax
	lea	rcx, lower_tab[rip]
	.p2align 5
	.p2align 4
	.p2align 3
.L10:
	movzx	edx, BYTE PTR [rdi]
	add	rdi, 1
	movzx	edx, BYTE PTR [rcx+rdx]
	add	rax, rdx
	cmp	rsi, rdi
	jne	.L10
	ret
	.p2align 4,,10
	.p2align 3
.L11:
	xor	eax, eax
	ret
	.size	cnt_tab, .-cnt_tab
	.p2align 4
	.globl	orders_branch
	.type	orders_branch, @function
orders_branch:
	endbr64
	test	rsi, rsi
	je	.L18
	lea	rax, [rsi+rsi*2]
	xor	esi, esi
	lea	r8, [rdi+rax*4]
	xor	eax, eax
	jmp	.L17
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L21:
	movsxd	rcx, DWORD PTR 4[rdi]
	add	rdi, 12
	imul	rdx, rcx
	add	rax, rdx
	cmp	rdi, r8
	je	.L20
.L17:
	mov	ecx, DWORD PTR 8[rdi]
	movsxd	rdx, DWORD PTR [rdi]
	test	ecx, ecx
	jne	.L21
	add	rdi, 12
	add	rsi, rdx
	cmp	rdi, r8
	jne	.L17
.L20:
	sub	rax, rsi
	ret
	.p2align 4,,10
	.p2align 3
.L18:
	xor	eax, eax
	ret
	.size	orders_branch, .-orders_branch
	.p2align 4
	.globl	orders_split
	.type	orders_split, @function
orders_split:
	endbr64
	test	rsi, rsi
	je	.L28
	lea	rdx, [rsi+rsi*2]
	mov	rax, rdi
	lea	r9, bufb[rip]
	xor	ecx, ecx
	lea	r10, [rdi+rdx*4]
	lea	r8, bufs[rip]
	xor	edx, edx
	.p2align 6
	.p2align 4
	.p2align 3
.L24:
	mov	rdi, QWORD PTR [rax]
	lea	rsi, [rcx+rcx*2]
	mov	QWORD PTR [r9+rsi*4], rdi
	mov	edi, DWORD PTR 8[rax]
	mov	DWORD PTR 8[r9+rsi*4], edi
	mov	rdi, QWORD PTR [rax]
	lea	rsi, [rdx+rdx*2]
	mov	QWORD PTR [r8+rsi*4], rdi
	mov	edi, DWORD PTR 8[rax]
	mov	DWORD PTR 8[r8+rsi*4], edi
	movsxd	rdi, DWORD PTR 8[rax]
	add	rcx, rdi
	cmp	edi, 1
	adc	rdx, 0
	add	rax, 12
	cmp	rax, r10
	jne	.L24
	test	rcx, rcx
	je	.L29
	lea	rcx, [rcx+rcx*2]
	lea	rax, bufb[rip]
	xor	esi, esi
	lea	r9, [r9+rcx*4]
	.p2align 5
	.p2align 4
	.p2align 3
.L26:
	movsxd	rcx, DWORD PTR [rax]
	movsxd	rdi, DWORD PTR 4[rax]
	add	rax, 12
	imul	rcx, rdi
	add	rsi, rcx
	cmp	r9, rax
	jne	.L26
.L25:
	test	rdx, rdx
	je	.L22
	lea	rdx, [rdx+rdx*2]
	lea	rax, bufs[rip]
	lea	rdi, [r8+rdx*4]
	xor	edx, edx
	.p2align 4
	.p2align 4
	.p2align 3
.L27:
	movsxd	rcx, DWORD PTR [rax]
	add	rax, 12
	add	rdx, rcx
	cmp	rdi, rax
	jne	.L27
	sub	rsi, rdx
.L22:
	mov	rax, rsi
	ret
	.p2align 4,,10
	.p2align 3
.L28:
	xor	esi, esi
	mov	rax, rsi
	ret
.L29:
	xor	esi, esi
	jmp	.L25
	.size	orders_split, .-orders_split
	.p2align 4
	.globl	inc_if
	.type	inc_if, @function
inc_if:
	endbr64
	mov	ecx, edx
	test	rsi, rsi
	je	.L40
	lea	rsi, [rdi+rsi*4]
	xor	eax, eax
	.p2align 5
	.p2align 4
	.p2align 3
.L39:
	xor	edx, edx
	cmp	DWORD PTR [rdi], ecx
	setg	dl
	add	rdi, 4
	add	rax, rdx
	cmp	rdi, rsi
	jne	.L39
	ret
	.p2align 4,,10
	.p2align 3
.L40:
	xor	eax, eax
	ret
	.size	inc_if, .-inc_if
	.p2align 4
	.globl	inc_arith
	.type	inc_arith, @function
inc_arith:
	endbr64
	mov	ecx, edx
	test	rsi, rsi
	je	.L45
	lea	rsi, [rdi+rsi*4]
	xor	eax, eax
	.p2align 5
	.p2align 4
	.p2align 3
.L44:
	xor	edx, edx
	cmp	DWORD PTR [rdi], ecx
	setg	dl
	add	rdi, 4
	add	rax, rdx
	cmp	rsi, rdi
	jne	.L44
	ret
	.p2align 4,,10
	.p2align 3
.L45:
	xor	eax, eax
	ret
	.size	inc_arith, .-inc_arith
	.p2align 4
	.globl	zero_if
	.type	zero_if, @function
zero_if:
	endbr64
	mov	rax, rsi
	mov	esi, edx
	test	rax, rax
	je	.L51
	lea	r8, [rdi+rax*4]
	xor	edx, edx
	.p2align 5
	.p2align 4
	.p2align 3
.L50:
	movsxd	rax, DWORD PTR [rdi]
	mov	rcx, rax
	add	rax, rdx
	cmp	ecx, esi
	cmovle	rdx, rax
	add	rdi, 4
	cmp	rdi, r8
	jne	.L50
	mov	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L51:
	xor	edx, edx
	mov	rax, rdx
	ret
	.size	zero_if, .-zero_if
	.p2align 4
	.globl	zero_arith
	.type	zero_arith, @function
zero_arith:
	endbr64
	mov	rax, rsi
	mov	esi, edx
	test	rax, rax
	je	.L56
	lea	r9, [rdi+rax*4]
	xor	ecx, ecx
	xor	r8d, r8d
	.p2align 5
	.p2align 4
	.p2align 3
.L55:
	movsxd	rax, DWORD PTR [rdi]
	cmp	eax, esi
	cmovg	rax, r8
	add	rdi, 4
	add	rcx, rax
	cmp	r9, rdi
	jne	.L55
	mov	rax, rcx
	ret
	.p2align 4,,10
	.p2align 3
.L56:
	xor	ecx, ecx
	mov	rax, rcx
	ret
	.size	zero_arith, .-zero_arith
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC1:
	.string	"the quick brown fox jumps over the lazy dog, THE END. 42 "
	.align 8
.LC2:
	.string	"test,data,version,ns_per_el,miss_per_el,result"
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC6:
	.string	"cmp"
.LC7:
	.string	"random_bytes"
.LC8:
	.string	"lower"
.LC9:
	.string	"%s,%s,%s,%.4f,%.4f,%ld\n"
.LC10:
	.string	"table"
.LC11:
	.string	"text"
.LC12:
	.string	"branch"
.LC13:
	.string	"random"
.LC14:
	.string	"orders"
.LC15:
	.string	"split"
.LC16:
	.string	"if"
.LC17:
	.string	"inc"
.LC18:
	.string	"arith"
.LC19:
	.string	"zero"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	push	r15
	mov	ecx, 18
	mov	r8d, -1
	xor	edx, edx
	push	r14
	xor	r9d, r9d
	push	r13
	lea	r13, bytes[rip]
	push	r12
	push	rbp
	push	rbx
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
	movdqa	xmm0, XMMWORD PTR .LC0[rip]
	mov	rdx, QWORD PTR rng[rip]
	xor	ecx, ecx
	mov	DWORD PTR pf_fd[rip], eax
	lea	rsi, ord[rip]
	lea	r8, .LC1[rip]
	movabs	rdi, -8090677225311206849
	movups	XMMWORD PTR lower_tab[rip+97], xmm0
	movups	XMMWORD PTR lower_tab[rip+107], xmm0
	.p2align 4
	.p2align 3
.L59:
	mov	rax, rdx
	sal	rax, 13
	xor	rax, rdx
	mov	rdx, rax
	shr	rdx, 7
	xor	rdx, rax
	mov	rax, rdx
	sal	rax, 17
	xor	rax, rdx
	mov	rdx, rax
	shr	rdx, 32
	mov	BYTE PTR 0[r13+rcx], dl
	mov	rdx, rax
	sal	rdx, 13
	xor	rdx, rax
	mov	rax, rdx
	shr	rax, 7
	xor	rax, rdx
	mov	r9, rax
	sal	r9, 17
	xor	r9, rax
	mov	r11, r9
	shr	r11, 32
	mov	rax, r11
	mul	rdi
	shr	rdx, 5
	imul	rdx, rdx, 57
	sub	r11, rdx
	lea	rdx, txt[rip]
	movzx	eax, BYTE PTR [r8+r11]
	mov	BYTE PTR [rdx+rcx], al
	mov	rdx, r9
	sal	rdx, 13
	xor	rdx, r9
	mov	rax, rdx
	shr	rax, 7
	xor	rax, rdx
	mov	rdx, rax
	sal	rdx, 17
	xor	rdx, rax
	mov	rax, rdx
	sal	rax, 13
	xor	rax, rdx
	mov	r9, rax
	shr	r9, 7
	xor	r9, rax
	mov	rax, r9
	sal	rax, 17
	xor	rax, r9
	mov	r9, rax
	sal	r9, 13
	xor	r9, rax
	mov	r11, r9
	shr	r11, 7
	add	rsi, 12
	xor	r11, r9
	mov	r9, r11
	sal	r9, 17
	xor	r9, r11
	mov	r11, rdx
	shr	r11, 32
	imul	rdx, r11, 1374389535
	shr	rdx, 37
	imul	edx, edx, 100
	sub	r11d, edx
	mov	rdx, rax
	shr	rdx, 32
	mov	DWORD PTR -12[rsi], r11d
	imul	rax, rdx, 274877907
	shr	rax, 38
	imul	eax, eax, 1000
	sub	edx, eax
	mov	rax, r9
	mov	DWORD PTR -8[rsi], edx
	mov	rdx, r9
	shr	rax, 32
	sal	rdx, 13
	and	eax, 1
	xor	rdx, r9
	mov	DWORD PTR -4[rsi], eax
	mov	rax, rdx
	shr	rax, 7
	xor	rax, rdx
	mov	rdx, rax
	sal	rdx, 17
	xor	rdx, rax
	mov	r9, rdx
	shr	r9, 32
	imul	rax, r9, 1374389535
	shr	rax, 37
	imul	eax, eax, 100
	sub	r9d, eax
	lea	rax, vals[rip]
	mov	DWORD PTR [rax+rcx*4], r9d
	add	rcx, 1
	cmp	rcx, 1000000
	jne	.L59
	lea	rdi, .LC2[rip]
	mov	QWORD PTR rng[rip], rdx
	lea	rbp, 312[rsp]
	call	puts@PLT
	mov	esi, 1000000
	mov	rdi, r13
	call	cnt_cmp
	mov	QWORD PTR sink[rip], rax
	lea	rax, 256[rsp]
	mov	QWORD PTR 32[rsp], rax
	mov	r12, rax
	lea	rax, 192[rsp]
	mov	QWORD PTR 24[rsp], rax
	mov	r15, rax
	jmp	.L66
	.p2align 4,,10
	.p2align 3
.L61:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, ecx
	call	read@PLT
	cmp	rax, 8
	jne	.L63
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L64
.L164:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L65:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L163
.L66:
	mov	ecx, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	ecx, ecx
	js	.L60
	mov	edi, ecx
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	ecx, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L60:
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	DWORD PTR 16[rsp], ecx
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	mov	rdi, r13
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	mov	esi, 1000000
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	cnt_cmp
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 40[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	ecx, DWORD PTR 16[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	ecx, ecx
	jns	.L61
.L63:
	xor	eax, eax
	sub	rax, r14
	jns	.L164
.L64:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L65
.L163:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 40[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rcx, .LC7[rip]
	lea	rdx, .LC8[rip]
	lea	rsi, .LC9[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	r8, .LC6[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	esi, 1000000
	mov	rdi, r13
	call	cnt_tab
	mov	QWORD PTR sink[rip], rax
	jmp	.L73
	.p2align 4,,10
	.p2align 3
.L68:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, ecx
	call	read@PLT
	cmp	rax, 8
	jne	.L70
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L71
.L166:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L72:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L165
.L73:
	mov	ecx, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	ecx, ecx
	js	.L67
	mov	edi, ecx
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	ecx, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L67:
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	DWORD PTR 16[rsp], ecx
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	mov	rdi, r13
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	mov	esi, 1000000
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	cnt_tab
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 40[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	ecx, DWORD PTR 16[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	ecx, ecx
	jns	.L68
.L70:
	xor	eax, eax
	sub	rax, r14
	jns	.L166
.L71:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L72
.L165:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 40[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rdx, .LC8[rip]
	lea	rsi, .LC9[rip]
	mov	edi, 2
	lea	r8, .LC10[rip]
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	rcx, .LC7[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	esi, 1000000
	lea	rdi, txt[rip]
	call	cnt_cmp
	mov	QWORD PTR sink[rip], rax
	jmp	.L80
	.p2align 4,,10
	.p2align 3
.L75:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r13d
	call	read@PLT
	cmp	rax, 8
	jne	.L77
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L78
.L168:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L79:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L167
.L80:
	mov	r13d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	r13d, r13d
	js	.L74
	mov	edi, r13d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r13d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L74:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, 1000000
	lea	rdi, txt[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	cnt_cmp
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 16[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r13d, r13d
	jns	.L75
.L77:
	xor	eax, eax
	sub	rax, r14
	jns	.L168
.L78:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L79
.L167:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rcx, .LC11[rip]
	lea	rdx, .LC8[rip]
	lea	rsi, .LC9[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	r8, .LC6[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	esi, 1000000
	lea	rdi, txt[rip]
	call	cnt_tab
	mov	QWORD PTR sink[rip], rax
	jmp	.L87
	.p2align 4,,10
	.p2align 3
.L82:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r13d
	call	read@PLT
	cmp	rax, 8
	jne	.L84
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L85
.L170:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L86:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L169
.L87:
	mov	r13d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	r13d, r13d
	js	.L81
	mov	edi, r13d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r13d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L81:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, 1000000
	lea	rdi, txt[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	cnt_tab
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 16[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r13d, r13d
	jns	.L82
.L84:
	xor	eax, eax
	sub	rax, r14
	jns	.L170
.L85:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L86
.L169:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC10[rip]
	lea	rcx, .LC11[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	rdx, .LC8[rip]
	lea	rsi, .LC9[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	esi, 1000000
	lea	rdi, ord[rip]
	call	orders_branch
	mov	QWORD PTR sink[rip], rax
	jmp	.L94
	.p2align 4,,10
	.p2align 3
.L89:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r13d
	call	read@PLT
	cmp	rax, 8
	jne	.L91
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L92
.L172:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L93:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L171
.L94:
	mov	r13d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	r13d, r13d
	js	.L88
	mov	edi, r13d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r13d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L88:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, 1000000
	lea	rdi, ord[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	orders_branch
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 16[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r13d, r13d
	jns	.L89
.L91:
	xor	eax, eax
	sub	rax, r14
	jns	.L172
.L92:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L93
.L171:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC12[rip]
	lea	rcx, .LC13[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	rdx, .LC14[rip]
	lea	rsi, .LC9[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	esi, 1000000
	lea	rdi, ord[rip]
	call	orders_split
	mov	QWORD PTR sink[rip], rax
	jmp	.L101
	.p2align 4,,10
	.p2align 3
.L96:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r13d
	call	read@PLT
	cmp	rax, 8
	jne	.L98
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L99
.L174:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L100:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L173
.L101:
	mov	r13d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	r13d, r13d
	js	.L95
	mov	edi, r13d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r13d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L95:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, 1000000
	lea	rdi, ord[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	orders_split
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 16[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r13d, r13d
	jns	.L96
.L98:
	xor	eax, eax
	sub	rax, r14
	jns	.L174
.L99:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L100
.L173:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rcx, .LC13[rip]
	lea	rdx, .LC14[rip]
	lea	rsi, .LC9[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	r8, .LC15[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	edx, 49
	mov	esi, 1000000
	lea	rdi, vals[rip]
	call	inc_if
	mov	QWORD PTR sink[rip], rax
	jmp	.L108
	.p2align 4,,10
	.p2align 3
.L103:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r13d
	call	read@PLT
	cmp	rax, 8
	jne	.L105
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L106
.L176:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L107:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L175
.L108:
	mov	r13d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	r13d, r13d
	js	.L102
	mov	edi, r13d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r13d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L102:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	mov	edx, 49
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, 1000000
	lea	rdi, vals[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	inc_if
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 16[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r13d, r13d
	jns	.L103
.L105:
	xor	eax, eax
	sub	rax, r14
	jns	.L176
.L106:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L107
.L175:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	rcx, .LC13[rip]
	lea	rdx, .LC17[rip]
	lea	rsi, .LC9[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	r8, .LC16[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	edx, 49
	mov	esi, 1000000
	lea	rdi, vals[rip]
	call	inc_arith
	mov	QWORD PTR sink[rip], rax
	jmp	.L115
	.p2align 4,,10
	.p2align 3
.L110:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r13d
	call	read@PLT
	cmp	rax, 8
	jne	.L112
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L113
.L178:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L114:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L177
.L115:
	mov	r13d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	r13d, r13d
	js	.L109
	mov	edi, r13d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r13d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L109:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	mov	edx, 49
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, 1000000
	lea	rdi, vals[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	inc_arith
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 16[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r13d, r13d
	jns	.L110
.L112:
	xor	eax, eax
	sub	rax, r14
	jns	.L178
.L113:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L114
.L177:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC18[rip]
	lea	rcx, .LC13[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	rdx, .LC17[rip]
	lea	rsi, .LC9[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	edx, 49
	mov	esi, 1000000
	lea	rdi, vals[rip]
	call	zero_if
	mov	QWORD PTR sink[rip], rax
	jmp	.L122
	.p2align 4,,10
	.p2align 3
.L117:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r13d
	call	read@PLT
	cmp	rax, 8
	jne	.L119
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L120
.L180:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L121:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L179
.L122:
	mov	r13d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	r13d, r13d
	js	.L116
	mov	edi, r13d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r13d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L116:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	mov	edx, 49
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, 1000000
	lea	rdi, vals[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	zero_if
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 16[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r13d, r13d
	jns	.L117
.L119:
	xor	eax, eax
	sub	rax, r14
	jns	.L180
.L120:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L121
.L179:
	mov	r15, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	rdi, r15
	call	qsort@PLT
	mov	r12, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	mov	rdi, r12
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC16[rip]
	lea	rcx, .LC13[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	rdx, .LC19[rip]
	lea	rsi, .LC9[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	edx, 49
	mov	esi, 1000000
	lea	rdi, vals[rip]
	call	zero_arith
	mov	QWORD PTR sink[rip], rax
	jmp	.L129
	.p2align 4,,10
	.p2align 3
.L124:
	mov	edx, 8
	lea	rsi, 48[rsp]
	mov	edi, r13d
	call	read@PLT
	cmp	rax, 8
	jne	.L126
	mov	rax, QWORD PTR 48[rsp]
	sub	rax, r14
	js	.L127
.L182:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L128:
	movsd	QWORD PTR [r12], xmm0
	add	r12, 8
	add	r15, 8
	cmp	rbp, r12
	je	.L181
.L129:
	mov	r13d, DWORD PTR pf_fd[rip]
	xor	r14d, r14d
	mov	QWORD PTR 48[rsp], 0
	test	r13d, r13d
	js	.L123
	mov	edi, r13d
	mov	edx, 8
	lea	rsi, 48[rsp]
	call	read@PLT
	mov	r13d, DWORD PTR pf_fd[rip]
	cmp	rax, 8
	cmove	r14, QWORD PTR 48[rsp]
.L123:
	lea	rsi, 48[rsp]
	mov	edi, 1
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	mulsd	xmm0, QWORD PTR .LC3[rip]
	mov	edx, 49
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	esi, 1000000
	lea	rdi, vals[rip]
	addsd	xmm0, xmm1
	movsd	QWORD PTR 8[rsp], xmm0
	call	zero_arith
	lea	rsi, 48[rsp]
	mov	edi, 1
	mov	QWORD PTR 16[rsp], rax
	mov	QWORD PTR sink[rip], rax
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, QWORD PTR 56[rsp]
	pxor	xmm1, xmm1
	mulsd	xmm0, QWORD PTR .LC3[rip]
	cvtsi2sd	xmm1, QWORD PTR 48[rsp]
	mov	QWORD PTR 48[rsp], 0
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR 8[rsp]
	movsd	QWORD PTR [r15], xmm0
	test	r13d, r13d
	jns	.L124
.L126:
	xor	eax, eax
	sub	rax, r14
	jns	.L182
.L127:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L128
.L181:
	mov	rdi, QWORD PTR 24[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	call	qsort@PLT
	mov	rdi, QWORD PTR 32[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC4[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	mulsd	xmm0, QWORD PTR 216[rsp]
	divsd	xmm0, QWORD PTR .LC5[rip]
	movsd	QWORD PTR 8[rsp], xmm0
	call	qsort@PLT
	mov	r9, QWORD PTR 16[rsp]
	movsd	xmm0, QWORD PTR 8[rsp]
	lea	r8, .LC18[rip]
	lea	rcx, .LC13[rip]
	mov	edi, 2
	mov	eax, 2
	movsd	xmm1, QWORD PTR 280[rsp]
	lea	rdx, .LC19[rip]
	lea	rsi, .LC9[rip]
	divsd	xmm1, QWORD PTR .LC5[rip]
	call	__printf_chk@PLT
	mov	rax, QWORD PTR 312[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L183
	add	rsp, 328
	xor	eax, eax
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	ret
.L183:
	call	__stack_chk_fail@PLT
	.size	main, .-main
	.local	vals
	.comm	vals,4000000,32
	.local	ord
	.comm	ord,12000000,32
	.local	bytes
	.comm	bytes,1000000,32
	.local	txt
	.comm	txt,1000000,32
	.local	bufs
	.comm	bufs,12000000,32
	.local	bufb
	.comm	bufb,12000000,32
	.local	lower_tab
	.comm	lower_tab,256,32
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
	.section	.rodata.cst16,"aM",@progbits,16
	.align 16
.LC0:
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.byte	1
	.section	.rodata.cst8,"aM",@progbits,8
	.align 8
.LC3:
	.long	-400107883
	.long	1041313291
	.align 8
.LC4:
	.long	0
	.long	1104006501
	.align 8
.LC5:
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
