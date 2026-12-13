# raw - enables raw mode in the terminal
#
# disables ECHO and ICANON from the current terminal
# configuration so the programs using this config
# can behave as games or tui apps
#
# juan diego pm

.section .rodata
	.raw_msg_error: .string "raw: couldn't complete current operation: aborting!\n"
	.raw_len_error: .quad   52

.section .bss
	.raw_default_lflag: .zero 4

.section .text

.equ RAW_STDIN_FILENO,  0
.equ RAW_STDOUT_FILENO, 1
.equ RAW_STDERR_FILENO, 2

.equ RAW_TERMIOS_STRUCT_SZ, 36

.globl util_raw_start
.globl util_raw_finish

#
# no args, no return
#
util_raw_start:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$RAW_TERMIOS_STRUCT_SZ, %rsp
	# getting current terminal configuration
	movq	$RAW_STDIN_FILENO, %rdi
	movq	$0x5401, %rsi
	leaq	-RAW_TERMIOS_STRUCT_SZ(%rbp), %rdx
	movq	$16, %rax
	syscall
	js	.raw_error
	#
	leaq	-RAW_TERMIOS_STRUCT_SZ(%rbp), %rax
	xorq	%rdi, %rdi
	movl	12(%rax), %edi
	movl	%edi, .raw_default_lflag(%rip)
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
	leaq	-RAW_TERMIOS_STRUCT_SZ(%rbp), %rax
	xorq	%rdi, %rdi
	movl	12(%rax), %edi
	andl	$-11, %edi	
	movl	%edi, 12(%rax)
	#	
	movq	$RAW_STDIN_FILENO, %rdi
	movq	$0x5402, %rsi
	leaq	-RAW_TERMIOS_STRUCT_SZ(%rbp), %rdx	
	movq	$16, %rax
	syscall
	js	.raw_error
	leave
	ret
#
# no args, no return
#
util_raw_finish:
	pushq	%rbp
	movq	%rsp, %rbp
	subq	$RAW_TERMIOS_STRUCT_SZ, %rsp
	# getting current terminal configuration
	movq	$RAW_STDIN_FILENO, %rdi
	movq	$0x5401, %rsi
	leaq	-RAW_TERMIOS_STRUCT_SZ(%rbp), %rdx
	movq	$16, %rax
	syscall
	js	.raw_error
	#
	xorq	%rdi, %rdi
	movl	.raw_default_lflag(%rip), %edi
	leaq	-RAW_TERMIOS_STRUCT_SZ(%rbp), %rax
	movl	%edi, 12(%rax)
	#
	movq	$RAW_STDIN_FILENO, %rdi
	movq	$0x5402, %rsi
	leaq	-RAW_TERMIOS_STRUCT_SZ(%rbp), %rdx	
	movq	$16, %rax
	syscall
	js	.raw_error
	leave
	ret
.raw_error:
	movq	$1, %rax	
	movq	$RAW_STDERR_FILENO, %rdi
	leaq	.raw_msg_error(%rip), %rsi
	movq	.raw_len_error(%rip), %rdx
	syscall
	js	.raw_error
	movq	$60, %rax
	movq	$1, %rax
	syscall
