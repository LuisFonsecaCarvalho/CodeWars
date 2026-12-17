def validate_sudoku(puzzle):
    """Return whether puzzle is a completed, valid 9x9 Sudoku grid."""
    if len(puzzle) != 9 or any(len(row) != 9 for row in puzzle):
        return False

    expected = set(range(1, 10))
    if any(
        type(value) is not int or value not in expected
        for row in puzzle
        for value in row
    ):
        return False

    if any(set(row) != expected for row in puzzle):
        return False

    if any(
        {puzzle[row][col] for row in range(9)} != expected
        for col in range(9)
    ):
        return False

    return all(
        {
            puzzle[row][col]
            for row in range(box_row, box_row + 3)
            for col in range(box_col, box_col + 3)
        } == expected
        for box_row in range(0, 9, 3)
        for box_col in range(0, 9, 3)
    )


def sudoku(puzzle):
    """Return a solved copy of a 9x9 Sudoku puzzle."""
    if len(puzzle) != 9 or any(len(row) != 9 for row in puzzle):
        raise ValueError("Puzzle must be a 9x9 grid.")

    board = [row[:] for row in puzzle]
    rows = [set() for _ in range(9)]
    columns = [set() for _ in range(9)]
    boxes = [set() for _ in range(9)]

    for row in range(9):
        for col in range(9):
            value = board[row][col]
            if type(value) is not int or value not in range(10):
                raise ValueError("Puzzle values must be integers from 0 to 9.")
            if value == 0:
                continue

            box = (row // 3) * 3 + col // 3
            if (
                value in rows[row]
                or value in columns[col]
                or value in boxes[box]
            ):
                raise ValueError("Puzzle contains conflicting clues.")

            rows[row].add(value)
            columns[col].add(value)
            boxes[box].add(value)

    def solve():
        best_cell = None
        best_candidates = None

        for row in range(9):
            for col in range(9):
                if board[row][col] != 0:
                    continue

                box = (row // 3) * 3 + col // 3
                candidates = (
                    set(range(1, 10))
                    - rows[row]
                    - columns[col]
                    - boxes[box]
                )
                if not candidates:
                    return False
                if best_candidates is None or len(candidates) < len(best_candidates):
                    best_cell = (row, col, box)
                    best_candidates = candidates
                    if len(candidates) == 1:
                        break
            if best_candidates is not None and len(best_candidates) == 1:
                break

        if best_cell is None:
            return True

        row, col, box = best_cell
        for value in best_candidates:
            board[row][col] = value
            rows[row].add(value)
            columns[col].add(value)
            boxes[box].add(value)

            if solve():
                return True

            board[row][col] = 0
            rows[row].remove(value)
            columns[col].remove(value)
            boxes[box].remove(value)

        return False

    if not solve():
        raise ValueError("Puzzle has no solution.")

    return board
