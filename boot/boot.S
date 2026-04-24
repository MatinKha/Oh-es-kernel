/*
.short 0xfe
.align 64, 0xee

.short 0xff
.short 0xfe
.short 0xff
.short 0xff
.short 0xff
.short 0xff
.short 255
.short 123
.short 123
.short 123
.short 123
*/

/* Declare constants for the multiboot header. */
.set MAGIC,    0xE85250D6       /* 'magic number' lets bootloader find the header */
.set ARCHITECTURE, 0x00000000
.set HEADER_LEN, header_end - header_start
.set CHECKSUM, -(MAGIC + HEADER_LEN + ARCHITECTURE) /* checksum of above, to prove we are multiboot */

.set STACK_SIZE, 0x4096

/*  Multiboot header. */
.section .text
.global  start, _start
start:
_start:
	jmp multiboot_entry

	/*  Align 64 bits boundary. */
	.align  8
header_start:

.long MAGIC
.long ARCHITECTURE
.long HEADER_LEN
.long CHECKSUM


.align 8
.short 5
.short 0
.long 20
.long 0x00000000
.long 0x00000000
.long 0x00000000

entry_address_tag_start:        
	.align 8
        .short 9
        .short 0
        .long entry_address_tag_end - entry_address_tag_start
        /*  entry_addr */
        .long multiboot_entry
entry_address_tag_end:
/* terminating tag */
.align 8
.short 0
.short 0
.long 8


header_end:

.code32
multiboot_entry:
/*entering long mode*/
cli


# disable paging
movl %cr0, %eax
and $~(1 << 31), %eax
movl %eax, %cr0

# enable PAE
movl %cr4, %eax
or $0x20, %eax
movl %eax, %cr4

# enable IA32e
movl ia32_efer, %eax
or $0x10000000, %eax
movl %eax, ia32_efer


#setup paging OMFG


sti
.code64
lea	_stack,%rsp
push	$0
jmp kernel_main

# Print halt message
lea halt_message(%rip), %rdi
xor %eax, %eax    # required for variadic functions
# call printf

loop:   hlt
        jmp     loop

halt_message:
        .asciz  "Halted."
		.section .bss

.bss
.align 16
.skip STACK_SIZE
_stack:
