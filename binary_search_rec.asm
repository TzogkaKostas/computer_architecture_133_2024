.text

# Test code
main:
    # Set up arguments
    la $a0, arr         # address of the array
    lw $a1, arr_length  # array length
    lw $a2, target      # target value
    lw $a3, leftmost    # boolean indicating leftmost occurrence

    # Call binarySearch function
    jal binarySearch

    # Print result
    li $v0, 1           # syscall code for print_int
    move $a0, $v0       # move result to $a0
    syscall

    # Exit program
    li $v0, 10          # syscall code for exit
    syscall

# Binary search function
binarySearch:
    # Save registers
    addi $sp, $sp, -4
    sw $ra, 0($sp)

    # Initialize variables
    li $t0, 0           # lo = 0
    lw $t3, 0($a1)      # hi = arr.length - 1
    li $t4, -1          # idx = -1

binarySearch_loop:
    ble $t0, $t3, binarySearch_continue   # while (lo <= hi)
    b binarySearch_done

binarySearch_continue:
    add $t5, $t0, $t3          # mid = (lo + hi)
    srl $t5, $t5, 1             # mid >>> 1

    # Calculate the address of arr[mid]
    sll $t6, $t5, 2             # mid * 4 (each word is 4 bytes)
    add $t6, $t6, $a0           # address of arr + offset

    # Check if target > arr[mid]
    lw $t7, ($t6)               # arr[mid]
    blt $a2, $t7, binarySearch_lessThanMid

    # Check if target < arr[mid]
    bgt $a2, $t7, binarySearch_greaterThanMid

    # If target == arr[mid]
    move $t4, $t5               # idx = mid
    beq $a3, $zero, binarySearch_findRightMost   # if !leftmost, go to find rightmost
    sub $t3, $t5, 1             # hi = mid - 1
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
    move $v0, $t4               # return idx

    # Restore registers and return
    lw $ra, 0($sp)
    addi $sp, $sp, 4
    jr $ra

.data
arr: .word 1, 2, 3, 4, 4, 4, 5, 6, 7, 8
arr_length: .word 10
target: .word 4
leftmost: .word 1
