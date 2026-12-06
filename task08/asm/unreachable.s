	.file	"unreachable.c"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	sw
	.type	sw, @function
sw:
	endbr64
	lea	eax, 5[rdi+rdi*4]
	add	eax, eax
	ret
	.size	sw, .-sw
	.p2align 4
	.globl	sw_checked
	.type	sw_checked, @function
sw_checked:
	endbr64
	lea	eax, 5[rdi+rdi*4]
	mov	edx, -1
	add	eax, eax
	cmp	edi, 4
	cmovnb	eax, edx
	ret
	.size	sw_checked, .-sw_checked
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC0:
	.string	"sw(%d) = %d, sw_checked(%d) = %d\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
	endbr64
	lea	r8d, 6[rdi]
	sub	rsp, 8
	lea	rsi, .LC0[rip]
	mov	edi, r8d
	call	sw_checked
	mov	edx, r8d
	mov	r9d, eax
	call	sw
	mov	edi, 2
	mov	ecx, eax
	xor	eax, eax
	call	__printf_chk@PLT
	xor	eax, eax
	add	rsp, 8
	ret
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
