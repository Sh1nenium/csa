	.file	"branchy.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	sum_if
	.type	sum_if, @function
sum_if:
	endbr64
	mov	ecx, edx
	test	rsi, rsi
	je	.L5
	lea	rsi, [rdi+rsi*4]
	xor	edx, edx
	.p2align 5
	.p2align 4
	.p2align 3
.L4:
	movsxd	rax, DWORD PTR [rdi]
	cmp	eax, ecx
	jge	.L3
	add	rdx, rax
.L3:
	add	rdi, 4
	cmp	rdi, rsi
	jne	.L4
	mov	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L5:
	xor	edx, edx
	mov	rax, rdx
	ret
	.size	sum_if, .-sum_if
	.p2align 4
	.globl	absdiff_if
	.type	absdiff_if, @function
absdiff_if:
	endbr64
	cmp	edi, esi
	jg	.L11
	mov	eax, esi
	sub	eax, edi
	ret
	.p2align 4,,10
	.p2align 3
.L11:
	mov	eax, edi
	sub	eax, esi
	ret
	.size	absdiff_if, .-absdiff_if
	.p2align 4
	.globl	relu_if
	.type	relu_if, @function
relu_if:
	endbr64
	xor	eax, eax
	test	edi, edi
	cmovns	eax, edi
	ret
	.size	relu_if, .-relu_if
	.p2align 4
	.globl	max_if
	.type	max_if, @function
max_if:
	endbr64
	cmp	edi, esi
	mov	eax, esi
	cmovge	eax, edi
	ret
	.size	max_if, .-max_if
	.p2align 4
	.globl	add_pos_if
	.type	add_pos_if, @function
add_pos_if:
	endbr64
	test	rdi, rdi
	je	.L14
	test	esi, esi
	jle	.L14
	add	DWORD PTR [rdi], esi
.L14:
	ret
	.size	add_pos_if, .-add_pos_if
	.p2align 4
	.globl	add_pos_goto
	.type	add_pos_goto, @function
add_pos_goto:
	endbr64
	test	esi, esi
	jle	.L22
	test	rdi, rdi
	je	.L22
	add	DWORD PTR [rdi], esi
.L23:
.L22:
	ret
	.size	add_pos_goto, .-add_pos_goto
	.p2align 4
	.globl	lb_branchy
	.type	lb_branchy, @function
lb_branchy:
	endbr64
	mov	ecx, edx
	xor	edx, edx
	jmp	.L26
	.p2align 5
	.p2align 4,,10
	.p2align 3
.L27:
	mov	rax, rsi
	sub	rax, rdx
	shr	rax
	add	rax, rdx
	cmp	DWORD PTR [rdi+rax*4], ecx
	jl	.L29
	mov	rsi, rax
.L26:
	cmp	rdx, rsi
	jb	.L27
	mov	rax, rdx
	ret
	.p2align 4,,10
	.p2align 3
.L29:
	lea	rdx, 1[rax]
	jmp	.L26
	.size	lb_branchy, .-lb_branchy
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
