.MODEL SMALL
.STACK 100H
.DATA
    P1        DB 'Enter first digit (0-9): $'
    P_OP      DB 13, 10, 'Enter operator (+ - * / %): $'
    P2        DB 13, 10, 'Enter second digit (0-9): $'
    RES_MSG   DB 13, 10, 'Result: $'
    REM_MSG   DB ' remainder $'
    ERR_DIG   DB 13, 10, 'Invalid digit, try again: $'
    ERR_OP    DB 13, 10, 'Invalid operator!$'
    ERR_DIV0  DB 13, 10, 'Error: Division by zero$'
    AGAIN_MSG DB 13, 10, 'Another calculation? (Y/N): $'
    NEWLINE   DB 13, 10, '$'
    REM_VAL   DB 0

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

START_CALC:
    MOV REM_VAL, 0
    LEA DX, P1
    MOV AH, 09H
    INT 21H
    CALL READ_DIGIT
    MOV BL, AL

READ_OP:
    LEA DX, P_OP
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    MOV BH, AL
    CMP BH, '+'
    JE OP_OK
    CMP BH, '-'
    JE OP_OK
    CMP BH, '*'
    JE OP_OK
    CMP BH, '/'
    JE OP_OK
    CMP BH, '%'
    JE OP_OK
    LEA DX, ERR_OP
    MOV AH, 09H
    INT 21H
    JMP READ_OP

OP_OK:
    LEA DX, P2
    MOV AH, 09H
    INT 21H
    CALL READ_DIGIT
    MOV CL, AL

    CMP BH, '+'
    JE DO_ADD
    CMP BH, '-'
    JE DO_SUB
    CMP BH, '*'
    JE DO_MUL
    CMP CL, 0
    JE DIV_ZERO
    CMP BH, '/'
    JE DO_DIV
    JMP DO_MOD

DO_ADD:
    MOV AL, BL
    ADD AL, CL
    XOR AH, AH
    JMP SHOW

DO_SUB:
    MOV AL, BL
    SUB AL, CL
    CBW
    JMP SHOW

DO_MUL:
    MOV AL, BL
    MUL CL
    JMP SHOW

DO_DIV:
    MOV AL, BL
    XOR AH, AH
    DIV CL
    MOV REM_VAL, AH
    XOR AH, AH
    JMP SHOW

DO_MOD:
    MOV AL, BL
    XOR AH, AH
    DIV CL
    MOV AL, AH
    XOR AH, AH
    JMP SHOW

DIV_ZERO:
    LEA DX, ERR_DIV0
    MOV AH, 09H
    INT 21H
    JMP ASK_AGAIN

SHOW:
    PUSH AX
    LEA DX, RES_MSG
    MOV AH, 09H
    INT 21H
    POP AX
    CALL PRINT_SIGNED
    CMP BH, '/'
    JNE ASK_AGAIN
    CMP REM_VAL, 0
    JE ASK_AGAIN
    LEA DX, REM_MSG
    MOV AH, 09H
    INT 21H
    MOV DL, REM_VAL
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
    JMP START_CALC

EXIT:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

READ_DIGIT PROC
RD_AGAIN:
    MOV AH, 01H
    INT 21H
    CMP AL, '0'
    JB RD_BAD
    CMP AL, '9'
    JA RD_BAD
    SUB AL, '0'
    RET
RD_BAD:
    LEA DX, ERR_DIG
    MOV AH, 09H
    INT 21H
    JMP RD_AGAIN
READ_DIGIT ENDP

PRINT_SIGNED PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    TEST AX, AX
    JNS SIGN_POS
    PUSH AX
    MOV DL, '-'
    MOV AH, 02H
    INT 21H
    POP AX
    NEG AX
SIGN_POS:
    MOV BX, 10
    XOR CX, CX
DIGIT_LOOP:
    XOR DX, DX
    DIV BX
    PUSH DX
    INC CX
    TEST AX, AX
    JNZ DIGIT_LOOP
PRINT_DIGITS:
    POP DX
    ADD DL, '0'
    MOV AH, 02H
    INT 21H
    LOOP PRINT_DIGITS
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_SIGNED ENDP
END MAIN
