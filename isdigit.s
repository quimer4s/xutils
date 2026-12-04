.section .text

.globl util_isdigit

util_isdigit:
	cmpb	$48, %dil
	jl	.no
	cmpb	$57, %dil
	jg	.no
	movq	$1, %rax
.fini:
	ret
.no:
	movq	$0, %rax
	jmp	.fini
