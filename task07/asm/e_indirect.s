	.file	"e_indirect.c"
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
	.globl	op0
	.type	op0, @function
op0:
	endbr64
	lea	eax, 1[rdi]
	ret
	.size	op0, .-op0
	.p2align 4
	.globl	op1
	.type	op1, @function
op1:
	endbr64
	lea	eax, -3[rdi]
	ret
	.size	op1, .-op1
	.p2align 4
	.globl	op2
	.type	op2, @function
op2:
	endbr64
	lea	eax, [rdi+rdi*2]
	ret
	.size	op2, .-op2
	.p2align 4
	.globl	op3
	.type	op3, @function
op3:
	endbr64
	mov	eax, edi
	xor	eax, 85
	ret
	.size	op3, .-op3
	.p2align 4
	.globl	op4
	.type	op4, @function
op4:
	endbr64
	mov	eax, edi
	sar	eax
	ret
	.size	op4, .-op4
	.p2align 4
	.globl	op5
	.type	op5, @function
op5:
	endbr64
	lea	eax, 7[rdi]
	ret
	.size	op5, .-op5
	.p2align 4
	.globl	op6
	.type	op6, @function
op6:
	endbr64
	lea	eax, [rdi+rdi*4]
	ret
	.size	op6, .-op6
	.p2align 4
	.globl	op7
	.type	op7, @function
op7:
	endbr64
	mov	eax, edi
	not	eax
	ret
	.size	op7, .-op7
	.section	.text.unlikely,"ax",@progbits
.LCOLDB0:
	.text
.LHOTB0:
	.p2align 4
	.globl	via_switch
	.type	via_switch, @function
via_switch:
	endbr64
	cmp	edi, 7
	ja	.L22
	lea	rax, .L14[rip]
	mov	edi, edi
	movsxd	rdx, DWORD PTR [rax+rdi*4]
	add	rdx, rax
	notrack jmp	rdx
	.section	.rodata
	.align 4
	.align 4
.L14:
	.long	.L21-.L14
	.long	.L20-.L14
	.long	.L19-.L14
	.long	.L18-.L14
	.long	.L17-.L14
	.long	.L16-.L14
	.long	.L15-.L14
	.long	.L13-.L14
	.text
	.p2align 4,,10
	.p2align 3
.L15:
	lea	eax, [rsi+rsi*4]
	ret
	.p2align 4,,10
	.p2align 3
.L13:
	mov	eax, esi
	not	eax
	ret
	.p2align 4,,10
	.p2align 3
.L21:
	lea	eax, 1[rsi]
	ret
	.p2align 4,,10
	.p2align 3
.L20:
	lea	eax, -3[rsi]
	ret
	.p2align 4,,10
	.p2align 3
.L19:
	lea	eax, [rsi+rsi*2]
	ret
	.p2align 4,,10
	.p2align 3
.L18:
	mov	eax, esi
	xor	eax, 85
	ret
	.p2align 4,,10
	.p2align 3
.L17:
	mov	eax, esi
	sar	eax
	ret
	.p2align 4,,10
	.p2align 3
.L16:
	lea	eax, 7[rsi]
	ret
	.section	.text.unlikely
	.type	via_switch.cold, @function
via_switch.cold:
.L22:
	xor	eax, eax
	ret
	.text
	.size	via_switch, .-via_switch
	.section	.text.unlikely
	.size	via_switch.cold, .-via_switch.cold
.LCOLDE0:
	.text
.LHOTE0:
	.p2align 4
	.globl	via_ptr
	.type	via_ptr, @function
via_ptr:
	endbr64
	movsxd	rdi, edi
	lea	rax, table[rip]
	mov	rax, QWORD PTR [rax+rdi*8]
	mov	edi, esi
	jmp	rax
	.size	via_ptr, .-via_ptr
	.p2align 4
	.globl	via_direct
	.type	via_direct, @function
via_direct:
	endbr64
	mov	edi, esi
	jmp	op3
	.size	via_direct, .-via_direct
	.p2align 4
	.globl	via_inline
	.type	via_inline, @function
via_inline:
	endbr64
	mov	eax, esi
	xor	eax, 85
	ret
	.size	via_inline, .-via_inline
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC1:
	.string	"bad key %d\n"
	.section	.text.unlikely
	.globl	bad_key
	.type	bad_key, @function
bad_key:
	endbr64
	push	rax
	pop	rax
	lea	rdx, .LC1[rip]
	mov	esi, 2
	push	rax
	mov	ecx, edi
	mov	rdi, QWORD PTR stderr[rip]
	xor	eax, eax
	call	__fprintf_chk@PLT
	mov	edi, 1
	call	exit@PLT
	.size	bad_key, .-bad_key
	.section	.rodata.str1.1
.LC2:
	.string	"const"
.LC3:
	.string	"cycle"
.LC4:
	.string	"random"
.LC5:
	.string	"switch"
.LC6:
	.string	"fptr"
.LC7:
	.string	"direct"
.LC8:
	.string	"inline"
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC9:
	.string	"seq,version,ns_per_call,miss_per_call"
	.section	.rodata.str1.1
.LC13:
	.string	"%s,%s,%.4f,%.4f\n"
	.section	.text.unlikely
.LCOLDB14:
	.section	.text.startup,"ax",@progbits
.LHOTB14:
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
	lea	r13, keys[rip]
	push	r12
	push	rbp
	push	rbx
	lea	rbx, keys[rip+1000000]
	sub	rsp, 456
	mov	rax, QWORD PTR fs:40
	mov	QWORD PTR 440[rsp], rax
	xor	eax, eax
	lea	rdi, 64[rsp]
	lea	rsi, 64[rsp]
	rep stosq
	mov	ecx, -1
	mov	edi, 298
	mov	DWORD PTR 68[rsp], 144
	mov	QWORD PTR 72[rsp], 5
	mov	BYTE PTR 104[rsp], 96
	call	syscall@PLT
	lea	rdi, .LC9[rip]
	mov	DWORD PTR pf_fd[rip], eax
	lea	rax, .LC2[rip]
	mov	QWORD PTR 208[rsp], rax
	lea	rax, .LC3[rip]
	mov	QWORD PTR 216[rsp], rax
	lea	rax, .LC4[rip]
	mov	QWORD PTR 224[rsp], rax
	lea	rax, .LC5[rip]
	mov	QWORD PTR 368[rsp], rax
	lea	rax, .LC6[rip]
	mov	QWORD PTR 384[rsp], rax
	lea	rax, via_ptr[rip]
	mov	QWORD PTR 392[rsp], rax
	lea	rax, .LC7[rip]
	mov	QWORD PTR 400[rsp], rax
	lea	rax, via_direct[rip]
	mov	QWORD PTR 408[rsp], rax
	lea	rax, .LC8[rip]
	mov	QWORD PTR 416[rsp], rax
	lea	rax, via_inline[rip]
	mov	QWORD PTR 424[rsp], rax
	call	puts@PLT
	xor	eax, eax
.L29:
	mov	rdx, QWORD PTR rng[rip]
	xor	esi, esi
	xor	edi, edi
	.p2align 4
	.p2align 3
.L32:
	mov	ecx, 3
	test	rax, rax
	je	.L30
	mov	ecx, esi
	and	ecx, 7
	cmp	rax, 1
	je	.L30
	mov	rcx, rdx
	mov	edi, 1
	sal	rcx, 13
	xor	rdx, rcx
	mov	rcx, rdx
	shr	rcx, 7
	xor	rcx, rdx
	mov	rdx, rcx
	sal	rdx, 17
	xor	rdx, rcx
	mov	rcx, rdx
	shr	rcx, 32
	and	ecx, 7
.L30:
	mov	BYTE PTR 0[r13+rsi], cl
	add	rsi, 1
	cmp	rsi, 1000000
	jne	.L32
	test	dil, dil
	je	.L33
	mov	QWORD PTR rng[rip], rdx
.L33:
	lea	r13, keys[rip]
	mov	rdx, r13
	.p2align 5
	.p2align 4
	.p2align 3
.L35:
	movzx	ecx, BYTE PTR [rdx]
	cmp	cl, 7
	ja	.L61
	add	rdx, 1
	cmp	rdx, rbx
	jne	.L35
	lea	rdx, 432[rsp]
	mov	QWORD PTR 40[rsp], r13
	lea	r15, 368[rsp]
	mov	r13, rax
	mov	QWORD PTR 24[rsp], rdx
	lea	rdx, 240[rsp]
	lea	rbp, via_switch[rip]
	mov	QWORD PTR 8[rsp], rdx
	lea	rdx, 304[rsp]
	mov	QWORD PTR 16[rsp], rdx
	lea	rdx, 208[rsp]
	mov	QWORD PTR 32[rsp], rdx
.L36:
	lea	r12, keys[rip]
	mov	esi, 1
	.p2align 4
	.p2align 3
.L37:
	movzx	edi, BYTE PTR [r12]
	add	r12, 1
	call	rbp
	movsxd	rsi, eax
	cmp	r12, rbx
	jne	.L37
	mov	QWORD PTR sink[rip], rsi
	xor	r12d, r12d
	mov	QWORD PTR 48[rsp], r15
	mov	QWORD PTR 56[rsp], r13
.L47:
	mov	QWORD PTR 64[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	test	edi, edi
	js	.L40
	mov	edx, 8
	lea	rsi, 64[rsp]
	call	read@PLT
	cmp	rax, 8
	jne	.L40
	mov	r13, QWORD PTR 64[rsp]
.L39:
	lea	rsi, 64[rsp]
	mov	edi, 1
	lea	r15, keys[rip]
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 72[rsp]
	mulsd	xmm0, QWORD PTR .LC10[rip]
	cvtsi2sd	xmm1, QWORD PTR 64[rsp]
	mov	esi, 1
	addsd	xmm0, xmm1
	movsd	QWORD PTR [rsp], xmm0
	.p2align 4
	.p2align 3
.L41:
	movzx	edi, BYTE PTR [r15]
	add	r15, 1
	call	rbp
	movsxd	rsi, eax
	cmp	r15, rbx
	jne	.L41
	mov	QWORD PTR sink[rip], rsi
	mov	edi, 1
	lea	rsi, 64[rsp]
	call	clock_gettime@PLT
	pxor	xmm0, xmm0
	pxor	xmm1, xmm1
	cvtsi2sd	xmm0, QWORD PTR 72[rsp]
	mulsd	xmm0, QWORD PTR .LC10[rip]
	cvtsi2sd	xmm1, QWORD PTR 64[rsp]
	mov	rax, QWORD PTR 8[rsp]
	mov	QWORD PTR 64[rsp], 0
	mov	edi, DWORD PTR pf_fd[rip]
	addsd	xmm0, xmm1
	subsd	xmm0, QWORD PTR [rsp]
	movsd	QWORD PTR [rax+r12], xmm0
	test	edi, edi
	js	.L44
	mov	edx, 8
	lea	rsi, 64[rsp]
	call	read@PLT
	cmp	rax, 8
	jne	.L44
	mov	rax, QWORD PTR 64[rsp]
	sub	rax, r13
	js	.L45
.L63:
	pxor	xmm0, xmm0
	cvtsi2sd	xmm0, rax
.L46:
	mov	rax, QWORD PTR 16[rsp]
	movsd	QWORD PTR [rax+r12], xmm0
	add	r12, 8
	cmp	r12, 56
	jne	.L47
	mov	rdi, QWORD PTR 8[rsp]
	mov	edx, 8
	mov	esi, 7
	lea	rcx, cmp_d[rip]
	mov	r15, QWORD PTR 48[rsp]
	mov	r13, QWORD PTR 56[rsp]
	call	qsort@PLT
	mov	rdi, QWORD PTR 16[rsp]
	mov	edx, 8
	movsd	xmm0, QWORD PTR .LC11[rip]
	lea	rcx, cmp_d[rip]
	mov	esi, 7
	add	r15, 16
	mulsd	xmm0, QWORD PTR 264[rsp]
	divsd	xmm0, QWORD PTR .LC12[rip]
	movsd	QWORD PTR [rsp], xmm0
	call	qsort@PLT
	mov	rax, QWORD PTR 32[rsp]
	mov	rcx, QWORD PTR -16[r15]
	lea	rsi, .LC13[rip]
	movsd	xmm0, QWORD PTR [rsp]
	mov	edi, 2
	movsd	xmm1, QWORD PTR 328[rsp]
	divsd	xmm1, QWORD PTR .LC12[rip]
	mov	rdx, QWORD PTR [rax+r13*8]
	mov	eax, 2
	call	__printf_chk@PLT
	cmp	r15, QWORD PTR 24[rsp]
	je	.L48
	mov	rbp, QWORD PTR 8[r15]
	jmp	.L36
.L44:
	xor	eax, eax
	sub	rax, r13
	jns	.L63
.L45:
	mov	rdx, rax
	and	eax, 1
	pxor	xmm0, xmm0
	shr	rdx
	or	rdx, rax
	cvtsi2sd	xmm0, rdx
	addsd	xmm0, xmm0
	jmp	.L46
.L40:
	xor	r13d, r13d
	jmp	.L39
.L48:
	lea	rax, 1[r13]
	mov	r13, QWORD PTR 40[rsp]
	cmp	rax, 3
	jne	.L29
	mov	rax, QWORD PTR 440[rsp]
	sub	rax, QWORD PTR fs:40
	jne	.L64
	add	rsp, 456
	xor	eax, eax
	pop	rbx
	pop	rbp
	pop	r12
	pop	r13
	pop	r14
	pop	r15
	ret
.L64:
	call	__stack_chk_fail@PLT
	.section	.text.unlikely
	.type	main.cold, @function
main.cold:
.L61:
	movzx	edi, cl
	call	bad_key
	.section	.text.startup
	.size	main, .-main
	.section	.text.unlikely
	.size	main.cold, .-main.cold
.LCOLDE14:
	.section	.text.startup
.LHOTE14:
	.local	keys
	.comm	keys,1000000,32
	.section	.data.rel.ro.local,"aw"
	.align 32
	.type	table, @object
	.size	table, 64
table:
	.quad	op0
	.quad	op1
	.quad	op2
	.quad	op3
	.quad	op4
	.quad	op5
	.quad	op6
	.quad	op7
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
.LC10:
	.long	-400107883
	.long	1041313291
	.align 8
.LC11:
	.long	0
	.long	1104006501
	.align 8
.LC12:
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
