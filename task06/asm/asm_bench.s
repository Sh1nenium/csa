	.file	"asm_bench.c"
	.intel_syntax noprefix
	.text
	.section	.rodata.str1.1,"aMS",@progbits,1
.LC0:
	.string	"%llu\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	push	rbp
	mov	ebp, 1000000
	push	rbx
	xor	ebx, ebx
	sub	rsp, 24
	cmp	edi, 1
	jg	.L23
.L2:
	xor	eax, eax
	mov	edx, 3
	.p2align 4
	.p2align 3
.L6:
#APP
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
# 9 "asm_bench.c" 1
	imul rdx, rdx
# 0 "" 2
#NO_APP
	add	rax, 1
	cmp	rbp, rax
	jg	.L6
	sub	ebx, 1
	je	.L8
.L10:
	xor	ebx, ebx
	mov	r10d, 8
	mov	r11d, 7
	mov	ecx, 6
	mov	esi, 5
	mov	edi, 4
	mov	eax, 1
	mov	r8d, 3
	mov	r9d, 2
	.p2align 4
	.p2align 3
.L11:
#APP
# 18 "asm_bench.c" 1
	imul rax, rax
# 0 "" 2
# 19 "asm_bench.c" 1
	imul r9, r9
# 0 "" 2
# 20 "asm_bench.c" 1
	imul r8, r8
# 0 "" 2
# 21 "asm_bench.c" 1
	imul rdi, rdi
# 0 "" 2
# 22 "asm_bench.c" 1
	imul rsi, rsi
# 0 "" 2
# 23 "asm_bench.c" 1
	imul rcx, rcx
# 0 "" 2
# 24 "asm_bench.c" 1
	imul r11, r11
# 0 "" 2
# 25 "asm_bench.c" 1
	imul r10, r10
# 0 "" 2
# 26 "asm_bench.c" 1
	imul rax, rax
# 0 "" 2
# 27 "asm_bench.c" 1
	imul r9, r9
# 0 "" 2
# 28 "asm_bench.c" 1
	imul r8, r8
# 0 "" 2
# 29 "asm_bench.c" 1
	imul rdi, rdi
# 0 "" 2
# 30 "asm_bench.c" 1
	imul rsi, rsi
# 0 "" 2
# 31 "asm_bench.c" 1
	imul rcx, rcx
# 0 "" 2
# 32 "asm_bench.c" 1
	imul r11, r11
# 0 "" 2
# 33 "asm_bench.c" 1
	imul r10, r10
# 0 "" 2
#NO_APP
	add	rbx, 1
	cmp	rbp, rbx
	jne	.L11
.L9:
	xor	rax, rdx
	xor	rax, r9
	xor	rax, r8
	xor	rax, rdi
	xor	rax, rsi
	xor	rax, rcx
	xor	rax, r11
	xor	rax, r10
	mov	rdx, rax
.L8:
	lea	rsi, .LC0[rip]
	mov	edi, 2
	xor	eax, eax
	call	__printf_chk@PLT
	add	rsp, 24
	xor	eax, eax
	pop	rbx
	pop	rbp
	ret
.L23:
	mov	ecx, edi
	mov	rdi, QWORD PTR 8[rsi]
	mov	QWORD PTR 8[rsp], rsi
	mov	edx, 10
	xor	esi, esi
	mov	DWORD PTR 4[rsp], ecx
	call	__isoc23_strtol@PLT
	mov	rbp, rax
	cmp	DWORD PTR 4[rsp], 2
	jne	.L24
	test	rax, rax
	jg	.L2
.L12:
	mov	edx, 3
.L15:
	mov	r10d, 8
	mov	r11d, 7
	mov	ecx, 6
	mov	esi, 5
	mov	edi, 4
	mov	r8d, 3
	mov	r9d, 2
	mov	eax, 1
	jmp	.L9
.L24:
	mov	r8, QWORD PTR 8[rsp]
	mov	edx, 10
	xor	esi, esi
	mov	rdi, QWORD PTR 16[r8]
	call	__isoc23_strtol@PLT
	mov	ebx, eax
	cmp	eax, 2
	jne	.L25
	xor	edx, edx
	test	rbp, rbp
	jg	.L10
	jmp	.L15
.L25:
	test	rbp, rbp
	jg	.L2
	sub	eax, 1
	mov	edx, 3
	je	.L8
	jmp	.L12
	.size	main, .-main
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
