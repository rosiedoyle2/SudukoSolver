  .syntax unified
  .cpu cortex-m3
  .fpu softvfp
  .thumb
  
  .global  countInRow
  .global  countInCol
  .global  countIn3x3
  .global  nextInCell
  .global  solveSudoku


@ countInRow subroutine
@ Count the number of occurrences of a specified value in one row of a Sudoku
@   grid.
@
@ Parameters:
@   R0: start address of 2D array representing the Sudoku grid
@   R1: row number
@   R2: value to count
@ Return:
@   R0: number of occurrences of value in specified row
countInRow:
  PUSH    {R4-R12, LR}

  MOV  R8, R2
  MOV  R6, #0                  @ inRow = 0;
  MOV  R4, #9
  MUL  R7, R1, R4              @ location = row*9;
  MOV  R3, #0                  @ count = 0;

.LwhileInRow:
  CMP  R3, R4                  @ while(count<9)
  BGE  .LendWhInRow            @ {
  LDRB  R5, [R0, R7]

  CMP  R8, R5                  @    if(value == address[start+location])
  BNE  .LendIfInRow            @    {
  ADD  R6, R6, #1              @       inRow++;
.LendIfInRow:                  @    }

  ADD  R7, R7, #1              @    location++;
  ADD  R3, R3, #1              @    count++;
  B    .LwhileInRow            @ }
.LendWhInRow:
  MOV  R0, R6                  @ finalCount = inRow;

  POP     {R4-R12, PC}



@ countInCol subroutine
@ Count the number of occurrences of a specified value in one column of a Sudoku
@   grid.
@
@ Parameters:
@   R0: start address of 2D array representing the Sudoku grid
@   R1: column number
@   R2: value to count
@ Return:
@   R0: number of occurrences of value in specified column
countInCol:
  PUSH    {R4-R12, LR}

  MOV   R8, R1
  MOV   R7, #0                  @ inColumn = 0;
  ADD   R5, R8, #72             @ lastAdrInCol = column+72;
.LwhileInCol:                   @ while (location<lastAdrInCol)
  CMP   R8, R5                  @ {
  BGT   .LendwhInCol
  LDRB   R6, [R0, R8]

  CMP   R2, R6                  @    if(value==address[start + location])
  BNE   .LendIfInCol            @    {
  ADD   R7, R7, #1              @       inColumn++;
.LendIfInCol:                   @    }
  
  @ADD  R3, R3, #1               
  ADD  R8, R8, #9               @    location = location + 9;
  B     .LwhileInCol            @ }
.LendwhInCol:

  MOV  R0, R7                   @ finalCount = inColumn;
  
  POP     {R4-R12, PC}



@ countIn3x3 subroutine
@ Count the number of occurrences of a specified value in one 3x3 subgrid
@   of a Sudoku grid.
@
@ Parameters:
@   R0: start address of 2D array representing the Sudoku grid
@   R1: row number of any row in the 3x3 subgrid
@   R2: column number of any column in the 3x3 subgrid
@   R3: value to count
@ Return:
@   R0: number of occurrences of value in specified 3x3 subgrid
countIn3x3:
  PUSH    {R4-R12, LR}
  
  MOV  R9, #3
  udiv R10, R1, R9
  MUL  R10, R10, R9          @ row = (row/3 -remainder)*3
  udiv R11, R2, R9
  MUL  R11, R11, R9          @ column = (column/3 -remainder)*3
  MOV  R9, #0                @ inSquare = 0;              
  MOV  R5, #9
  MUL  R10, R10, R5
  ADD  R10, R10, R11          @ location = ((row*9)+column);

  ADD  R5, R10, #20           @ endOfSquare = location + 20;

.LwhileInSqu1:                @ while (location<=endOfSquare)
  CMP  R10, R5                @ {
  BGE  .LendWhInSqu1

  MOV  R6, #0                @    count = 0;
.LwhileInSqu2:               @    while (count<3)
  CMP  R6, #3                @    {
  BGE  .LendWhInSqu2
  LDRB  R8, [R0, R10]

  CMP  R3, R8                @       if(value = address[start+location])
  BNE .LendIfInSqu           @       {
  ADD  R9, R9, #1            @          inSquare++;
.LendIfInSqu:                @       }

  ADD  R6, R6, #1            @       count++;
  ADD  R10, R10, #1          @       location++;
  B .LwhileInSqu2            @    }
.LendWhInSqu2:   
  ADD  R10, R10, #6            @    location = location + 6;
  B    .LwhileInSqu1         @ }
.LendWhInSqu1: 

  MOV  R0, R9                @ finalCount = inSquare;
  POP     {R4-R12, PC}



@ nextInCell subroutine
@ Find the next higher valid value that can be placed in a specified cell in a
@   Sudoku grid.
@
@ Parameters:
@   R0: start address of 2D array representing the Sudoku grid
@   R1: row number of cell
@   R2: column number of cell
@ Return:
@   R0: next higher value or 0 if there is no valid higher value
nextInCell:
  PUSH    {R4-R12, LR}
  
  MOV  R8, R1
  MOV  R9, R2
  MOV  R7, R0
  MOV  R4, #9
  MUL  R5, R1, R4
  ADD  R5, R5, R2          @location = (row*9)+location;
  
  MOV  R6, #1              @ value = 1;
.LnextNumber:
  CMP  R6, R4              @ while (value<=9)
  BGT  .LendNextNumber     @ {

  MOV  R0, R7
  MOV  R2, R6              
  BL   countInRow          @    inRow = countInRow(value);
  MOV  R2, R9
  CMP  R0, #0              @    if(inRow != 0)
  BGT  .LifNotEqual        @      {loopWhile;}
  MOV  R0, R7                

  MOV  R1, R2
  MOV  R2, R6
  BL   countInCol          @    inCol = countInCol(value);
  MOV  R1, R8
  MOV  R2, R9
  CMP  R0, #0              @    if(inCol != 0)
  BGT  .LifNotEqual        @      {loopWhile;}
  MOV  R0, R7

  MOV  R3, R6
  BL   countIn3x3          @    in3x3 = countIn3x3(value);
  CMP  R0, #0              @    if(in3x3 != 0)
  BGT  .LifNotEqual        @      {loopWhile;}
  MOV  R0, R7
  
  MOV  R0, R6
  B    .LendNextNumber
.LifNotEqual:
  ADD  R6, R6, #1          @    value++;
  B    .LnextNumber        @ }
.LendNextNumber:
 
  POP     {R4-R12, PC}



@ solveSudoku subroutine
@ Solve a Sudoku puzzle.
@
@ Parameters:
@   R0: start address of 2D array representing the Sudoku grid
@   R1: row number of next cell to modify
@   R2: column number of next cell to modify
@ Return:
@   R0: 1 if a solution was found, zero otherwise
solveSudoku:
  PUSH    {LR}

  @
  @ Your subroutine implementation goes here
  @

  POP     {PC}

  .end