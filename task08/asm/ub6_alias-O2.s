foo:
	mov	eax, 10
	mov	DWORD PTR [rdi], 5
	mov	WORD PTR [rsi], ax
	mov	eax, 5
	ret
