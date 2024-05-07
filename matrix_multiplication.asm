
	.text
.globl multMatrices

main:
# Store M, N, P in $a? registers
li   $a0, 2
li   $a1, 2
li   $a2, 2
jal  multiply

li $v0, 10 	# Terminate program run and
syscall 	# Exit









multiply:
  # Register usage:
  # n is $s0, m is $s1, p is $s2,
  # r is $s3, c is $s4, i is $s5,
  # sum is $s6

  # Prologue
  sw   $30, -4($sp)
#   la   $30, -4($sp)
  addi $30, $29, -4
  sw   $ra, -4($30)
  sw   $s0, -8($30)
  sw   $s1, -12($30)
  sw   $s2, -16($30)
  sw   $s3, -20($30)
  sw   $s4, -24($30)
  sw   $s5, -28($30)
  sw   $s6, -32($30)
  addi $sp, $sp, -36

  # Save arguments
#   move $s0, $a0             # n
#   move $s1, $a1             # m
#   move $s2, $a2             # p

  add $s0, $a0, $zero             # n
  add $s1, $a1, $zero             # m
  add $s2, $a2, $zero             # p


  add $s0, $a0, $zero             # n


  li   $s3, 0               # r = 0
  li   $t0, 4               # sizeof(Int)

mult_loop:
#   bge  $s3, $s0, mult_end   # if r >= n, branch
  slt $t1, $s3, $s0
  beq $t1, $zero, mult_end  # if r >= n, branch
  li   $s4, 0               # c = 0

mult_loop2:
#   bge  $s4, $s2, mult_end2  # if c >= p, branch
  slt $t1, $s4, $s2
  beq $t1, $zero, mult_end2 # if c >= p, branch

  li   $s6, 0               # int sum = 0;
  j    mult_loop3

mult_store:
  mul  $t3, $s3, $s2        # t3 = r * p
  mul  $t3, $t3, $t0        # t3 = t3 * 4
  mul  $t4, $s4, $t0        # t4 = c * 4
  add  $t3, $t3, $t4        # t3 = t3 * t4 = (r * p * 4) + (c * 4)
  la   $t1, MATRIX_C
  add  $t1, $t1, $t3
  sw   $s6, 0($t1)             # C[r][c] = sum;
#   sw   $s6, MATRIX_C($t3)          # C[r][c] = sum;


  addi $s4, $s4, 1          # c++

  li   $s5, 0               # i = 0
  j    mult_loop2

mult_loop3:
	# bge  $s5, $s1, mult_store # if i >= m, branch
	slt $t1, $s5, $s1
	beq $t1, $zero, mult_store # if i >= m, branch


  # A[r][i]
  mul  $t5, $s3, $s1        # t5 = r * m
  mul  $t5, $t5, $t0        # t5 = t5 * 4
  mul  $t6, $s5, $t0        # t6 = i * 4
  add  $t5, $t5, $t6        # t5 = (r * m * 4) + (i * 4)
  la   $t1, MATRIX_A
  add  $t1, $t1, $t5
  lw   $t5, 0($t1)
#   lw   $t5, MATRIX_A($t5)


  # B[i][c]
  mul  $t7, $s5, $s2        # t7 = i * n
  mul  $t7, $t7, $t0        # t7 = t7 * 4
  mul  $t8, $s4, $t0        # t8 = 4 * c
  add  $t7, $t7, $t8        # t7 = (i * n * 4) + (c * 4)
  la   $t1, MATRIX_B
  add  $t1, $t1, $t7
  lw   $t7, 0($t1)
#   lw   $t7, MATRIX_B($t7)


  mul  $t7, $t5, $t7        # t7 = t5 * t7
  add  $s6, $s6, $t7        # sum = sum + t7

  addi $s5, $s5, 1          # i++
  j    mult_loop3

mult_end2:
  addi $s3, $s3, 1          # r++
  j    mult_loop

mult_end:
  # Epilogue
  lw   $ra, -4($30)
  lw   $s0, -8($30)
  lw   $s1, -12($30)
  lw   $s2, -16($30)
  lw   $s3, -20($30)
  lw   $s4, -24($30)
  lw   $s5, -28($30)
  lw   $s6, -32($30)
#   la   $sp, 4($30)
  addi $29, $30, 4
  lw   $30, 0($30)
  jr   $ra


   .data
N: .word  2
M: .word  2
P: .word  2
MATRIX_A: .word  1, 2, 3, 4
MATRIX_B: .word  8, 7, 6, 5
MATRIX_C: .space 16