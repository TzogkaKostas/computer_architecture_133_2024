.text
main:
	# Load addresses of arrays and size into $a0, $a1, $a2
	la $a0, destination_array   # Address of destination array
	la $a1, source_array        # Address of source array
	la $t0, array_length
	lw $a2, 0($t0)		        # Size of the arrays

	# Call the copy_array procedure
	jal copy_array

	# End of program
	li $v0, 10
	syscall

copy_array:
	# Function prologue
	addi $sp, $sp, -4        # Adjust stack pointer
	sw $ra, 0($sp)           # Save return address

	# Loop counter
	li $t0, 0                # i = 0

copy_loop:
	# Check if i < array size
	# bge $t0, $a2, end_copy   # Exit loop if i >= array size
	slt $t4, $t0, $a2
	beq $t4, $zero, end_copy   # Exit loop if i >= array size

	# Calculate offsets for source and destination arrays
	sll $t1, $t0, 2          # Calculate offset: i * 4 (size of int)
	add $t1, $t1, $a1        # Address of source array[i]
	
	sll $t2, $t0, 2          # Calculate offset: i * 4 (size of int)
	add $t2, $t2, $a0        # Address of destination array[i]

	# Load element from source array
	lw $t3, 0($t1)

	# Store element to destination array
	sw $t3, 0($t2)

	# Increment loop counter
	addi $t0, $t0, 1

	# Continue loop
	j copy_loop

end_copy:
	# Function epilogue
	lw $ra, 0($sp)           # Restore return address
	addi $sp, $sp, 4         # Restore stack pointer
	jr $ra                   # Return

.data
source_array:       .word 7, 3, 9, 5, 2, 6, 1, 4, 10, 8   # Sample source array of integers
array_length:       .word 10                             # Size of the array
destination_array: .space 40                             # Space for destination array
