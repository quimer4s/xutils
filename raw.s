# raw - enables raw mode in the terminal
#
# disables ECHO and ICANON from the current terminal
# configuration so the programs using this config
# can behave as games or tui apps
#
# juan diego pm

.section .rodata
	.geng_msg_error: .string "raw: couldn't complete current operation: aborting!\n"
	.geng_len_error: .quad   52

.section .bss
	.geng_default_lflag: .zero 4

.section .text

.equ GENG_STDIN_FILENO,  0
.equ GENG_STDOUT_FILENO, 1
.equ GENG_STDERR_FILENO, 2

.equ GENG_TERMIOS_STRUCT_SZ, 36

.globl util_geng_start
.globl util_geng_finish

#
# no args, no return
#
util_geng_start:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$GENG_TERMIOS_STRUCT_SZ, %rsp
	# getting current terminal configuration
	movq	$GENG_STDIN_FILENO, %rdi
	movq	$0x5401, %rsi
	leaq	-GENG_TERMIOS_STRUCT_SZ(%rbp), %rdx
	movq	$16, %rax
	syscall
	js	.geng_error
	#
	leaq	-GENG_TERMIOS_STRUCT_SZ(%rbp), %rax
	xorq	%rdi, %rdi
	movl	12(%rax), %edi
	movl	%edi, .geng_default_lflag(%rip)
	#
	# tcflag_t  c_iflag     input modes
	# tcflag_t  c_oflag     output modes
	# tcflag_t  c_cflag     control modes
	# tcflag_t  c_lflag     local modes		*
	# cc_t      c_cc[NCCS]  control chars	
	#
	#
	# (ECHO | ICANON)  = (8 | 2) = 10
	# ~(ECHO | ICANON) = ~(8 | 2) = ~10 = -11       *
	#	
	leaq	-GENG_TERMIOS_STRUCT_SZ(%rbp), %rax
	xorq	%rdi, %rdi
	movl	12(%rax), %edi
	andl	$-11, %edi	
	movl	%edi, 12(%rax)
	#	
	movq	$GENG_STDIN_FILENO, %rdi
	movq	$0x5402, %rsi
	leaq	-GENG_TERMIOS_STRUCT_SZ(%rbp), %rdx	
	movq	$16, %rax
	syscall
	js	.geng_error
	leave
	ret
#
# no args, no return
#
util_geng_finish:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$GENG_TERMIOS_STRUCT_SZ, %rsp
	# getting current terminal configuration
	movq	$GENG_STDIN_FILENO, %rdi
	movq	$0x5401, %rsi
	leaq	-GENG_TERMIOS_STRUCT_SZ(%rbp), %rdx
	movq	$16, %rax
	syscall
	js	.geng_error
	#
	xorq	%rdi, %rdi
	movl	.geng_default_lflag(%rip), %edi
	leaq	-GENG_TERMIOS_STRUCT_SZ(%rbp), %rax
	movl	%edi, 12(%rax)
	#
	movq	$GENG_STDIN_FILENO, %rdi
	movq	$0x5402, %rsi
	leaq	-GENG_TERMIOS_STRUCT_SZ(%rbp), %rdx	
	movq	$16, %rax
	syscall
	js	.geng_error
	leave
	ret
.geng_error:
	movq	$1, %rax	
	movq	$GENG_STDERR_FILENO, %rdi
	leaq	.geng_msg_error(%rip), %rsi
	movq	.geng_len_error(%rip), %rdx
	syscall
	js	.geng_error
	movq	$60, %rax
	movq	$1, %rax
	syscall
