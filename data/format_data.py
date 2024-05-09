from mips_data import *


def print_array_only_for_qtspim(array, array_name, filename, max_per_line):
    with open(filename, 'w') as f:
        print("%s_SIZE: .word %d" %(array_name, 4*len(array)), file=f)
        print(array_name, ": \n\t\t.word ", end="", file=f)
        i = 1
        for num in array:
            if i != len(array):
                print(num, end=", ", file=f)
            else:
                print(num, file=f)
        
            if i%max_per_line == 0 and i//max_per_line < len(array)//max_per_line:
                print(" \\\n\t\t.word ", end="", file=f)
            i += 1


def print_array(array, array_name, filename, max_per_line):
    with open(filename, 'w') as f:
        print("%s_SIZE: \t\t.word %d" %(array_name, 4*len(array)), file=f)
        print(array_name + ": \t\t.word ", ", ".join(map(str, array)), file=f)

print_array(ARRAY_U, "ARRAY_U", "ARRAY_U.data", 25)
print_array(sorted_ARRAY_U, "sorted_ARRAY_U", "sorted_ARRAY_U.data", 25)
print_array(ARRAY_A, "ARRAY_A", "ARRAY_A.data", 50)
print_array(ARRAY_B, "ARRAY_B", "ARRAY_B.data", 50)
print_array(ARRAY_C, "ARRAY_C", "ARRAY_C.data", 50)



