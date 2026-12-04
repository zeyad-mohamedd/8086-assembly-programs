.MODEL SMALL
.STACK 100H
.DATA
    WELCOME_MSG  DB 'Guess a number between 1-9. You have 5 tries.', 13, 10, 'Your guess: $'
    TOO_HIGH_MSG DB 13, 10, 'Too high.. Try again: $'
    TOO_LOW_MSG  DB 13, 10, 'Too low.. Try again: $'
    WIN_MSG      DB 13, 10, 'Correct.. You win in $'
    TRIES_MSG    DB ' tries$'
    LOSE_MSG     DB 13, 10, 'Out of tries. The number was $'
    BAD_MSG      DB 13, 10, 'Enter a digit from 1 to 9: $'
    AGAIN_MSG    DB 13, 10, 'Play again? (Y/N): $'
    NEWLINE      DB 13, 10, '$'
    SECRET_NUM   DB ?
    ATTEMPTS     DB 0
    MAX_TRIES    EQU 5

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

NEW_GAME:
    MOV ATTEMPTS, 0
    MOV AH, 00H
    INT 1AH
    MOV AX, DX
    XOR DX, DX
    MOV CX, 9
    DIV CX
    INC DL
    MOV SECRET_NUM, DL

    LEA DX, WELCOME_MSG
    MOV AH, 09H
    INT 21H

GUESS_LOOP:
    MOV AH, 01H
    INT 21H
    SUB AL, '0'
    CMP AL, 1
    JB BAD_INPUT
    CMP AL, 9
    JA BAD_INPUT

    INC ATTEMPTS
    CMP AL, SECRET_NUM
    JE WIN
    CMP ATTEMPTS, MAX_TRIES
    JAE LOSE
    CMP AL, SECRET_NUM
    JA TOO_HIGH

    LEA DX, TOO_LOW_MSG
    MOV AH, 09H
    INT 21H
    JMP GUESS_LOOP

TOO_HIGH:
    LEA DX, TOO_HIGH_MSG
    MOV AH, 09H
    INT 21H
    JMP GUESS_LOOP

BAD_INPUT:
    LEA DX, BAD_MSG
    MOV AH, 09H
    INT 21H
    JMP GUESS_LOOP

WIN:
    LEA DX, WIN_MSG
    MOV AH, 09H
    INT 21H
    MOV DL, ATTEMPTS
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    LEA DX, TRIES_MSG
    MOV AH, 09H
    INT 21H
    JMP ASK_AGAIN

LOSE:
    LEA DX, LOSE_MSG
    MOV AH, 09H
    INT 21H
    MOV DL, SECRET_NUM
    ADD DL, '0'
    MOV AH, 02H
    INT 21H

ASK_AGAIN:
    LEA DX, AGAIN_MSG
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    OR AL, 20H
    CMP AL, 'y'
    JNE EXIT
    LEA DX, NEWLINE
    MOV AH, 09H
    INT 21H
    JMP NEW_GAME

EXIT:
    MOV AH, 4CH
    INT 21H
MAIN ENDP
END MAIN
