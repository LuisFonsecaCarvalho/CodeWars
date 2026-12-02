# The maximum sum subarray problem consists in finding the maximum sum of a contiguous subsequence in an array or list of integers:

# For example:

# Input: [-2, 1, -3, 4, -1, 2, 1, -5, 4]
# Output: 6 (Sum of [4, -1, 2, 1])

# Easy case is when the list is made up of only positive numbers: the maximum sum is the sum of the whole array.
# If the list is made up of only negative numbers, return 0.
# Your solution should be fast, it will be tested on very large arrays so slow solutions will time out.
# Empty list is considered to have zero greatest sum. Note that the empty list or array is also a valid sublist/subarray.
def max_sequence(arr):
    if len(arr) == 0 or max(arr) < 0: return 0

    arr_sum = []
    sum_val = 0
    for x in range(len(arr)):
        if x-1 >= 0: 
            if arr_sum[x-1] > 0 : 
                sum_val=arr_sum[x-1]
            else: sum_val = 0
        print(f"arr[x] = {arr[x]} , sum_val= {sum_val}, arr_sum = {arr[x]+sum_val}")
        arr_sum.append(arr[x]+sum_val)
            
    return max(arr_sum)
