# Write a function that accepts two square (NxN) matrices (two dimensional arrays), and returns the product of the two. Only square matrices will be given.

# How to multiply two square matrices:

# We are given two matrices, A and B, of size 2x2 (note: tests are not limited to 2x2). Matrix C, the solution, will be equal to the product of A and B. To fill in cell [0][0] of matrix C, you need to compute: A[0][0] * B[0][0] + A[0][1] * B[1][0].

# More general: To fill in cell [n][m] of matrix C, you need to first multiply the elements in the nth row of matrix A by the elements in the mth column of matrix B, then take the sum of all those products. This will give you the value for cell [m][n] in matrix C.
# Example

#   A         B          C
# |1 2|  x  |3 2|  =  | 5 4|
# |3 2|     |1 1|     |11 8|

# Detailed calculation:

# C[0][0] = A[0][0] * B[0][0] + A[0][1] * B[1][0] = 1*3 + 2*1 =  5
# C[0][1] = A[0][0] * B[0][1] + A[0][1] * B[1][1] = 1*2 + 2*1 =  4
# C[1][0] = A[1][0] * B[0][0] + A[1][1] * B[1][0] = 3*3 + 2*1 = 11
# C[1][1] = A[1][0] * B[0][1] + A[1][1] * B[1][1] = 3*2 + 2*1 =  8

# Link to Wikipedia explaining matrix multiplication (look at the square matrix example): http://en.wikipedia.org/wiki/Matrix_multiplication

# A more visual explanation of matrix multiplication: http://matrixmultiplication.xyz

def matrix_mult(a: list[list[int]], b: list[list[int]]) -> list[list[int]]: 
    rows = len(a)
    columns = len(b[0])
    c = []
    print(f"columns {columns} and rows {rows}")
    
    # To multiply 2 matrix the number of columns for A most be equal to number or rows from B
    if(rows != columns):
        return None
    
    for x in range(rows):
        c.append([])
        for y in range(columns):
            sum_val=0
            #a[x][y] * b[x][y] + a[x][y+1]*b[x+1][y]+...
            for i in range(rows):
                sum_val += a[x][i]*b[i][y]
            print(f"matix c[{x}] [{y}], result:{sum_val}")
            c[x].append(sum_val)
    
    print(f"c is :{c}")
    return c

matrix_mult(
          [ [1, 2],
            [3, 2] ],
        #      x
          [ [3, 2],
            [1, 1] ])


# One line solutiuon using list comprehension:
def matrix_mult(a: list[list[int]], b: list[list[int]]) -> list[list[int]]: 
    return [[sum(a[i][k]*b[k][j] for k in range(len(a))) for j in range(len(a))] for i in range(len(a))]