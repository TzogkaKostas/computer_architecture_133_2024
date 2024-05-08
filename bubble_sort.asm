# Based on https://leetcode.com/problems/sort-colors/solutions/1368811/bubble-sort/


.text
main:
	# Load address of array into $a0
	la $a0, array

	# Load array size into $a1
	la $t0, array_length
	lw $a1, 0($t0)

	# Call the sorting function
	jal bubble_sort

	# End of program
	li $v0, 10
	syscall

bubble_sort:
	# Function prologue
	addi $sp, $sp, -4            # Adjust stack pointer
	sw $ra, 0($sp)               # Save return address

	# Initialize loop variables i and j
	li $t0, 1                    # i = 1
	li $t1, 0                    # j = 0

	# Calculate array_length - 2
	addi $t6, $a1, -2            # Store array_length - 2 in $t6

	# Outer loop (i loop)
	i_loop:
		# Check if i >= array_length
		# bge $t0, $a1, end_bubble_sort
		slt $t7, $t0, $a1
		beq $t7, $zero, end_bubble_sort

		# Inner loop (j loop)
		j_loop:
			# Check if j > array_length - 2
			# bgt $t1, $t6, next_i
			slt $t7, $t6, $t1
			bne $t7, $zero, next_i

			# Load array[j] into $t2
			sll $t2, $t1, 2          # Calculate offset: j * 4 (size of int)
			add $t2, $t2, $a0        # Address of array[j]
			lw $t3, 0($t2)           # Load array[j] into $t3

			# Load array[j+1] into $t4
			addi $t4, $t1, 1         # j + 1
			sll $t4, $t4, 2          # Calculate offset: (j + 1) * 4 (size of int)
			add $t4, $t4, $a0        # Address of array[j+1]
			lw $t5, 0($t4)           # Load array[j+1] into $t5

			# Compare array[j] and array[j+1]
			# ble $t3, $t5, no_swap
			slt $t7, $t5, $t3
			beq $t7, $zero, no_swap

			# Swap array[j] and array[j+1]
			sw $t5, 0($t2)           # Store array[j+1] at array[j]
			sw $t3, 0($t4)           # Store array[j] at array[j+1]

		no_swap:
			# Increment j
			addi $t1, $t1, 1
			j j_loop

		next_i:
			# Increment i
			addi $t0, $t0, 1

			# Reset j
			li $t1, 0
			j i_loop

	end_bubble_sort:
		# Function epilogue
		lw $ra, 0($sp)              # Restore return address
		addi $sp, $sp, 4            # Restore stack pointer
		jr $ra                      # Return

.data
array_length:   .word 10                             # Size of the array
array:          .word 7, 3, 9, 5, 2, 6, 3, 4, 10, 8   # Sample array of integers
