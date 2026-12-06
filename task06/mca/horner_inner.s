.L42:
	vfmadd213ss	(%rax), %xmm1, %xmm0
	subq	$8, %rax
	vfmadd213ss	4(%rax), %xmm1, %xmm0
	cmpq	%rax, %rdx
	jne	.L42
