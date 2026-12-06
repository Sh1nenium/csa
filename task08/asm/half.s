	.file	"half.cpp"
	.intel_syntax noprefix
	.text
	.p2align 4
	.globl	_Z4halfi
	.type	_Z4halfi, @function
_Z4halfi:
.LFB33:
	.cfi_startproc
	endbr64
	mov	eax, edi
	shr	eax, 31
	add	eax, edi
	sar	eax
	ret
	.cfi_endproc
.LFE33:
	.size	_Z4halfi, .-_Z4halfi
	.p2align 4
	.globl	_Z11half_assumei
	.type	_Z11half_assumei, @function
_Z11half_assumei:
.LFB34:
	.cfi_startproc
	endbr64
	mov	eax, edi
	sar	eax
	ret
	.cfi_endproc
.LFE34:
	.size	_Z11half_assumei, .-_Z11half_assumei
	.section	.rodata.str1.8,"aMS",@progbits,1
	.align 8
.LC0:
	.string	"half(-1) = %d, half_assume(-1) = %d\n"
	.section	.text.startup,"ax",@progbits
	.p2align 4
	.globl	main
	.type	main, @function
main:
.LFB35:
	.cfi_startproc
	endbr64
	sub	rsp, 8
	.cfi_def_cfa_offset 16
	mov	edi, -1
	lea	rsi, .LC0[rip]
	call	_Z11half_assumei
	mov	ecx, eax
	call	_Z4halfi
	mov	edi, 2
	mov	edx, eax
	xor	eax, eax
	call	__printf_chk@PLT
	xor	eax, eax
	add	rsp, 8
	.cfi_def_cfa_offset 8
	ret
	.cfi_endproc
.LFE35:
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
