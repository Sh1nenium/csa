.L58:
	vmovss	(%rdi,%rax,4), %xmm0
	vmovss	4(%rcx), %xmm11
	vmovss	12(%rcx), %xmm7
	vmovss	20(%rcx), %xmm10
	vmovss	28(%rcx), %xmm4
	vmovss	36(%rcx), %xmm9
	vmulss	%xmm0, %xmm0, %xmm1
	vmovss	44(%rcx), %xmm6
	vmovss	52(%rcx), %xmm8
	vmovss	56(%rcx), %xmm12
	vfmadd213ss	(%rcx), %xmm0, %xmm11
	vfmadd213ss	8(%rcx), %xmm0, %xmm7
	vfmadd213ss	16(%rcx), %xmm0, %xmm10
	vfmadd213ss	24(%rcx), %xmm0, %xmm4
	vfmadd213ss	32(%rcx), %xmm0, %xmm9
	vfmadd213ss	40(%rcx), %xmm0, %xmm6
	vfmadd213ss	48(%rcx), %xmm0, %xmm8
	vmulss	%xmm1, %xmm1, %xmm2
	vfmadd132ss	60(%rcx), %xmm12, %xmm0
	vfmadd132ss	%xmm1, %xmm11, %xmm7
	vfmadd132ss	%xmm1, %xmm10, %xmm4
	vfmadd132ss	%xmm1, %xmm9, %xmm6
	vmulss	%xmm2, %xmm2, %xmm3
	vfmadd132ss	%xmm0, %xmm8, %xmm1
	vfmadd132ss	%xmm2, %xmm7, %xmm4
	vmulss	%xmm3, %xmm3, %xmm5
	vfmadd132ss	%xmm1, %xmm6, %xmm2
	vfmadd132ss	%xmm2, %xmm4, %xmm3
	vfmadd231ss	64(%rcx), %xmm5, %xmm3
	vmovss	%xmm3, (%rsi,%rax,4)
	incq	%rax
	cmpq	%rax, %rdx
	jne	.L58
