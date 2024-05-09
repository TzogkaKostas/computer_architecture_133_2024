import random
import numpy as np


def get_random_array(size, max_num):
    return [random.randint(1, max_num) for x in range(size)]

def get_random_matrix(size, max_num):
    return np.random.randint(low=1, high=max_num, size=(size, size))


def print_list_for_mips(random_list):
    i=1
    for num in random_list:
        print(num, end=", ")
        if i %25 == 0:
            print("")
        i += 1



ARRAY_U = get_random_array(5000, 1000)
sorted_ARRAY_U = sorted(ARRAY_U)

print("ARRAY_U =", ARRAY_U)
print("sorted_ARRAY_U =", sorted_ARRAY_U)


ARRAY_A = get_random_matrix(100, 10)
print("ARRAY_A =", list(ARRAY_A.flatten()))

ARRAY_B = get_random_matrix(100, 10)
print("ARRAY_B =", list(ARRAY_B.flatten()))

ARRAY_C = ARRAY_A@ARRAY_B
print("ARRAY_C =", list(ARRAY_C.flatten()))




