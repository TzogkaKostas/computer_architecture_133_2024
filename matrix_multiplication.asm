# Based on https://www.scaler.com/topics/matrix-multiplication-in-cpp/ and https://jarrettbillingsley.github.io/teaching/classes/cs0447/guides/correspondences.html
	.text
.globl main

main:
    # Initialize matrices
    la $a0, arr0    		# Load base address of arr0
    la $a1, arr1   			# Load base address of arr1
    la $a2, arr2    		# Load base address of arr2
    la $t0, array_size    	# Load size into $t0
    lw $a3, 0($t0)  		# Load size into $a3

    # Call multiply function
    jal multiply

    # Exit program
    li $v0, 10      # syscall 10 (exit)
    syscall

# Function to multiply two matrices
multiply:
    # Arguments:
    # $a0: base address of arr0
    # $a1: base address of arr1
    # $a2: base address of arr2
    # $a3: dimension of the matrix (size)

    # Save return address
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    # Initialize loop variables
    li $t0, 0   # i = 0

outer_loop:
    # bge $t0, $a3, end_outer_loop # Exit outer loop if i >= size
	slt $t9, $t0, $a3
	beq $t9, $zero, end_outer_loop # Exit outer loop if i >= size

    # Initialize arr2[i][j] to 0
    li $t1, 0   # j = 0

inner_loop:
    # bge $t1, $a3, end_inner_loop # Exit inner loop if j >= size
	slt $t9, $t1, $a3
	beq $t9, $zero, end_inner_loop # Exit inner loop if j >= size

    # Initialize k and sum to 0
    li $t2, 0   # k = 0
    li $t3, 0   # sum = 0

    # Loop for matrix multiplication
multiply_loop:
    # bge $t2, $a3, end_multiply_loop # Exit multiply loop if k >= size
	slt $t9, $t2, $a3
	beq $t9, $zero, end_multiply_loop # Exit multiply loop if k >= size

	# Calculate offset for arr0[i][k]
	mul $t7, $t0, $a3      # i * size
	sll $t7, $t7, 2        # i * size * 4
	sll $t9, $t2, 2        # k*4
	add $t7, $t7, $t9      # i * size * 4 + 4*k
	add $t7, $a0, $t7      # arr0 + i * size * 4 + 4*k
    lw $t4, 0($t7)         # Load arr0[i][k]

	# Calculate offset for arr1[k][j]
	mul $t8, $t2, $a3      # k * size
	sll $t8, $t8, 2        # k * size * 4
	sll $t9, $t1, 2        # j*4
	add $t8, $t8, $t9      # k * size * 4 + j*4
	add $t8, $a1, $t8      # arr1 + k * size * 4 + j*4
    lw $t5, 0($t8)         # Load arr1[k][j]

    mul $t6, $t4, $t5      # arr0[i][k] * arr1[k][j]
    add $t3, $t3, $t6      # sum += arr0[i][k] * arr1[k][j]

    # Increment pointers
    addi $t2, $t2, 1       # Increment k

    j multiply_loop     # Repeat multiply loop

end_multiply_loop:
	# Calculate offset for arr2[i][j]
	mul $t9, $t0, $a3      # i * size
	sll $t9, $t9, 2        # i * size * 4
	sll $t7, $t1, 2        # j*4
	add $t9, $t9, $t7      # i * size * 4 + j*4
	add $t9, $a2, $t9      # arr2 + i * size * 4 + j*4

    # Store sum in arr2[i][j]
    sw $t3, 0($t9)         # Store sum in arr2[i][j]

    # Increment j
    addi $t1, $t1, 1    # Increment j

    j inner_loop        # Repeat inner loop

end_inner_loop:
    # Increment i
    addi $t0, $t0, 1    # Increment i

    # Reset j to 0
    li $t1, 0           # Reset j

    j outer_loop        # Repeat outer loop

end_outer_loop:
    # Restore return address
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra              # Return to the caller

.data
    array_size: .word 3     # Dimension of the matrices
    arr0: 		.word 1, 2, 3, 4, 5, 6, 7, 8, 9  # Sample matrix arr0
    arr1: 		.word 9, 8, 7, 6, 5, 4, 3, 2, 1  # Sample matrix arr1
    arr2: 		.space 36   # Space for arr2 (size*size matrix)

