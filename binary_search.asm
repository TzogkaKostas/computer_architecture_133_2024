# Based on https://leetcode.com/discuss/interview-question/124724/

.text

# Test code
main:
	# Set up arguments
	la $a0, arr     	# address of the array
	la $t0, arr_length
	lw $a1, 0($t0)  		# array length
	la $t0, target
	lw $a2, 0($t0)     # target value

	# Call count_occurences function
	jal count_occurences

	add $t0, $v0, $zero # move result to $t0 to verify the result
	la $t1, N_OCCURENCES
	sw $v0, 0($t1)

	# Print result
	add $a0, $v0, $zero # move result to $a0
	li $v0, 1           # syscall code for print_int
	syscall

	# Exit program
	li $v0, 10          # syscall code for exit
	syscall

####################################### Count occurences function #######################################
count_occurences:
	# Save registers
	addi $sp, $sp, -8
	sw $ra, 0($sp)
	sw $s0, 4($sp)

	# Call binarySearch to find leftmost occurrence
	li $a3, 1           # leftmost = true
	jal binarySearch     # returns leftmost index or -1 if not found
	add $s0, $v0, $zero # store leftmost index in $s0

	# Check if leftmost index is found
	# blt $s0, $zero, count_return_zero   # if left < 0
	slt $t1, $s0, $zero
	bne $t1, $zero, count_return_zero   # if left < 0

	# Call binarySearch to find rightmost occurrence
	li $a3, 0           # leftmost = false
	jal binarySearch     # returns rightmost index or -1 if not found

	# Calculate count
	sub $v0, $v0, $s0   # count = right - left
	addi $v0, $v0, 1    # count = count + 1

count_return:
	# Restore registers and return
	lw $ra, 0($sp)
	lw $s0, 4($sp)
	addi $sp, $sp, 8
	jr $ra

count_return_zero:
	li $v0, -1           # return 0
	j count_return




####################################### Binary search function #######################################
binarySearch:
	# Save registers
	addi $sp, $sp, -4
	sw $ra, 0($sp)

	# Initialize variables
	li $t0, 0           # lo = 0
	add $t3, $a1, $zero # hi = arr.length - 1
	li $t4, -1          # idx = -1

binarySearch_loop:
	# bgt $t0, $t3, binarySearch_done   # while (lo <= hi)
	slt $t1, $t3, $t0 			# while (lo <= hi)
	bne $t1, $zero, binarySearch_done 

binarySearch_continue:
	add $t5, $t0, $t3           # mid = (lo + hi)
	srl $t5, $t5, 1             # mid >>> 1

	# Calculate the address of arr[mid]
	sll $t6, $t5, 2             # mid * 4 (each word is 4 bytes)
	add $t6, $t6, $a0           # address of arr + offset

	# Load arr[mid]
	lw $t7, 0($t6)

	# Compare target with arr[mid]
	# bgt $a2, $t7, binarySearch_greaterThanMid # Check if target > arr[mid]
	slt $t1, $t7, $a2
	bne $t1, $zero, binarySearch_greaterThanMid # Check if target > arr[mid]

	# blt $a2, $t7, binarySearch_lessThanMid # Check if target < arr[mid]
	slt $t1, $a2, $t7
	bne $t1, $zero, binarySearch_lessThanMid # Check if target < arr[mid]

	# If target == arr[mid]
	add $t4, $t5, $zero         # idx = mid
	beq $a3, $zero, binarySearch_findRightMost   # if !leftmost, go to find rightmost
	addi $t3, $t5, -1           # hi = mid - 1
	j binarySearch_loop

binarySearch_lessThanMid:
	addi $t3, $t5, -1           # hi = mid - 1
	j binarySearch_loop

binarySearch_greaterThanMid:
	addi $t0, $t5, 1            # lo = mid + 1
	j binarySearch_loop

binarySearch_findRightMost:
	addi $t0, $t5, 1            # lo = mid + 1
	j binarySearch_loop

binarySearch_done:
	add $v0, $t4, $zero        # return idx

	# Restore registers and return
	lw $ra, 0($sp)
	addi $sp, $sp, 4
	jr $ra

.data
arr: .word 1, 2, 3, 4, 4, 4, 5, 6, 7, 8
arr_length: .word 10
target: .word 4
leftmost: .word 1
N_OCCURENCES: .word -1
