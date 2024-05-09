#################################### MAIN #####################################

	.text
main:
    ##################### Copy U array to UQ and UB array #####################
	la $a0, ARRAY_UQ    # Address of UQ array
	la $a1, ARRAY_U     # Address of U array
	la $t0, ARRAY_U_SIZE
	lw $a2, 0($t0)		# Size of the arrays
	jal copy_array 		# Call the copy_array procedure

	la $a0, ARRAY_UB    # Address of UB array
	jal copy_array 		# Call the copy_array procedure
    ##################### Copy U array to UQ and UB array #####################

    ####################### Run Bubble Sort on UB array #######################
	la $t0, ARRAY_U_SIZE 	# Load array size into $a1
	lw $a1, 0($t0)

	jal bubble_sort 	# Call the sorting function
    ####################### Run Bubble Sort on UB array #######################

    ####################### Run Quick Sort on UQ array ########################
    la $a0, ARRAY_UQ    # Address of UQ array
    li $a1, 0           # set left index
	la $t0, ARRAY_U_SIZE
	lw $a2, 0($t0)
    addi $a2, $a2, -1   # set right index

    jal quicksort       # quickSort(a, 0, array_size);
    ####################### Run Quick Sort on UQ array #######################

    ##################### Matrix Multiplication: P = AxB #####################
    # Initialize matrices
    la $a0, ARRAY_A    	# Load base address of arr0
    la $a1, ARRAY_B   	# Load base address of arr1
    la $a2, ARRAY_P    	# Load base address of arr2
    la $t0, DIMENSION
    lw $a3, 0($t0)  	# Load size into $a3
    
    jal multiply 		# Call multiply function
    ##################### Matrix Multiplication: P = AxB ######################

    #################### Binary Search - Find N occurences ####################
	la $a0, ARRAY_UQ     # Address of UQ array
	la $t0, ARRAY_U_SIZE
	lw $a1, 0($t0)  	 # Size of the array
	la $t0, TARGET_X
	lw $a2, 0($t0)       # target value

	jal count_occurences # Call count_occurences function

	la $t1, N_OCCURENCES
	sw $v0, 0($t1)		 # store the number of occurences
    #################### Binary Search - Find N occurences ####################

	
	li $v0, 10
	syscall # End of program

#################################### MAIN #####################################




############################ BUBBLE SORT PROCEDURE ############################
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

############################ BUBBLE SORT PROCEDURE ############################


############################ QUICK SORT PROCEDURE #############################

# void quickSort( uint32_t a[], int l, int r)
# On entry: a0=a[]
#           a1=l
#           a2=r

quicksort:
    addi $sp, $sp, -20  # allocate space for saving registers in the stack
    sw $ra, 0($sp)      # save return address register in the stack
    sw $s0, 4($sp)      # save $s0 register in the stack
    sw $s1, 8($sp)      # save $s1 register in the stack
    sw $s2, 12($sp)     # save $s2 register in the stack
    sw $s3, 16($sp)     # save $s3 register in the stack
    # bge $a1, $a2, endif1 # if( l < r )
    slt $t5, $a1, $a2
    beq $t5, $zero, endif1 # if( l < r )

    # divide and conquer
    add $s0, $a0, $zero # save value of $a0
    add $s1, $a1, $zero # save value of $a1
    add $s2, $a2, $zero # save value of $a2
    jal partition       # j = partition( a, l, r);
    add $s3, $v0, $zero # save return value in $s3 (j)
    add $a0, $s0, $zero # load saved value of $a0
    add $a1, $s1, $zero # load saved value of $a1
    addi $a2, $s3, -1   # load value of j-1
    jal quicksort       # quickSort( a, l, j-1);
    add $a0, $s0, $zero # load saved value of $a0
    addi $a1, $s3, 1    # load value of j+1
    add $a2, $s2, $zero # load saved value of $a2
    jal quicksort       # quickSort( a, j+1, r);

endif1:
    lw $ra, 0($sp)      # restore contents of $ra from the stack
    lw $s0, 4($sp)      # restore $s0 register from the stack
    lw $s1, 8($sp)      # restore $s1 register from the stack
    lw $s2, 12($sp)     # restore $s2 register from the stack
    lw $s3, 16($sp)     # restore $s3 register from the stack
    addi $sp, $sp, 20   # restore stack pointer
    jr $ra

# int partition(uint32_t a[], int l, int r)
# On entry: a0=a[]
#           a1=l
#           a2=r

partition:
    addi $sp, $sp, -16  # allocate space for saving registers in the stack
    sw $ra, 0($sp)      # save return address register in the stack
    sw $s0, 4($sp)      # save $s0 register in the stack
    sw $s1, 8($sp)      # save $s1 register in the stack
    sw $s2, 12($sp)     # save $s2 register in the stack
    sll $t4, $a1, 2     # multiply l by 4 to get offset in array
    add $t4, $t4, $a0   # get address of a[l] in t4
    lw  $s0, 0($t4)      # pivot = a[l]; $s0 will be pivot
    add $s1, $a1, $zero # i = l;  $s1 will be i
    addi $s2, $a2, 1    # j = r+1;  $s2 will be j

while1:                 # while( 1)
    # do
    do1:                # do
    addi $s1, $s1, 1    #   ++i;
    sll $t1, $s1, 2     # multiply i by 4 to get offset in array
    add $t1, $t1, $a0   # get address of a[i] in t1
    lw  $t0, 0($t1)     # $t0 = a[i]

    # bgt $t0, $s0, do2   # while( a[i] <= pivot && i <= r );
    slt $t5, $s0, $t0
    bne $t5, $zero, do2 # while( a[i] <= pivot && i <= r );

    # bgt $s1, $a2, do2
    slt $t5, $a2, $s1
    bne $t5, $zero, do2

    j   do1
    # while( a[j] > pivot );
    do2:                # do
    addi $s2, $s2, -1   # –j;
    sll $t2, $s2, 2     # multiply j by 4 to get offset in array
    add $t2, $t2, $a0   # get address of a[j] in t2
    lw  $t0, 0($t2)      # $t0 = a[j]

    # bgt $t0, $s0, do2 # while( a[j] > pivot );
    slt $t5, $s0, $t0
    bne $t5, $zero, do2 # while( a[j] > pivot );

    # bge $s1, $s2, brk1  # if( i >= j ) break;
    slt $t5, $s1, $s2
    beq $t5, $zero, brk1 # if( i >= j ) break;

    lw $t0, 0($t1)       # t = a[i];
    lw $t3, 0($t2)       # a[i] = a[j];
    sw $t3, 0($t1)
    sw $t0, 0($t2)       # a[j] = t;
    j while1            # }

brk1:
    lw $t0, 0($t4)      # t = a[l];
    lw $t3, 0($t2)      # a[l] = a[j];
    sw $t3, 0($t4)
    sw $t0, 0($t2)      # a[j] = t;
    add $v0, $s2, $zero # return j;
    lw $ra, 0($sp)      # restore contents of $ra from the stack
    lw $s0, 4($sp)      # restore $s0 register from the stack
    lw $s1, 8($sp)      # restore $s1 register from the stack
    lw $s2, 12($sp)     # restore $s2 register from the stack
    addi $sp, $sp, 16   # restore stack pointer
    jr $ra

############################ QUICK SORT PROCEDURE #############################


############################ COPY ARRAY PROCEDURE ############################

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

############################ COPY ARRAY PROCEDURE ############################


####################### MATRIC MULTIPLICATION PROCEDURE #######################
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
####################### MATRIC MULTIPLICATION PROCEDURE #######################


####################### BINARY SEARCH (N OCCURENCES) PROCEDURE #######################
# Count occurences function 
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


# Binary search function 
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
####################### BINARY SEARCH (N OCCURENCES) PROCEDURE #######################




################################ DATA SEGMENT ################################

	.data
ARRAY_U_SIZE: 	.word 10                              # ARRAY SIZE
ARRAY_U:    	.word 4, 3, 9, 5, 2, 6, 1, 4, 4, 8    # ARRAY U
ARRAY_UB: 		.space 40                             # ARRAY UB
ARRAY_UQ: 		.space 40                             # ARRAY UQ


DIMENSION:		.word 3							  	  # DIMENSION OF THE ARRAYS
ARRAY_A: 		.word 1, 2, 3, 4, 5, 6, 7, 8, 9  	  # ARRAY A
ARRAY_B: 		.word 9, 8, 7, 6, 5, 4, 3, 2, 1       # ARRAY B
ARRAY_P: 		.space 36                             # ARRAY P

TARGET_X: 		.word 4								  # TARGET VALUE FOR THE BINARY SEARCH
N_OCCURENCES: 	.word -1							  # NUMBER OF OCCURENCES OF THE TARGET VALUE

################################ DATA SEGMENT ################################