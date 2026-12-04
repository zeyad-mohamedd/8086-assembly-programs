.MODEL SMALL
.STACK 100H
.DATA
    KEY_PROMPT DB 'Enter key (one character): $'
    MSG_PROMPT DB 13, 10, 'Enter message (max 30 characters): $'
    ORIG_LBL   DB 13, 10, 'Original         : $'
    ENC_LBL    DB 13, 10, 'Encrypted (hex)  : $'
    DEC_LBL    DB 13, 10, 'Decrypted        : $'
    EMPTY_MSG  DB 13, 10, 'No message entered.$'
    KEY        DB ?
    COUNT_LEN  DB 0
    INBUF      DB 31, 0, 31 DUP(0)
    ENCMSG     DB 32 DUP(0)
    DECMSG     DB 32 DUP('$')

.CODE
MAIN PROC
    MOV AX, @DATA
    MOV DS, AX

    LEA DX, KEY_PROMPT
    MOV AH, 09H
    INT 21H
    MOV AH, 01H
    INT 21H
    MOV KEY, AL

    LEA DX, MSG_PROMPT
    MOV AH, 09H
    INT 21H
    LEA DX, INBUF
    MOV AH, 0AH
    INT 21H

    MOV AL, INBUF+1
    MOV COUNT_LEN, AL
    CMP AL, 0
    JE NO_INPUT

    XOR BH, BH
    MOV BL, COUNT_LEN
    LEA SI, INBUF+2
    ADD SI, BX
    MOV BYTE PTR [SI], '$'

    LEA SI, INBUF+2
    LEA DI, ENCMSG
    XOR CH, CH
    MOV CL, COUNT_LEN
ENCRYPT_LOOP:
    MOV AL, [SI]
    XOR AL, KEY
    MOV [DI], AL
    INC SI
    INC DI
    LOOP ENCRYPT_LOOP

    LEA SI, ENCMSG
    LEA DI, DECMSG
    XOR CH, CH
    MOV CL, COUNT_LEN
DECRYPT_LOOP:
    MOV AL, [SI]
    XOR AL, KEY
    MOV [DI], AL
    INC SI
    INC DI
    LOOP DECRYPT_LOOP
    MOV BYTE PTR [DI], '$'

    LEA DX, ORIG_LBL
    MOV AH, 09H
    INT 21H
    LEA DX, INBUF+2
    MOV AH, 09H
    INT 21H

    LEA DX, ENC_LBL
    MOV AH, 09H
    INT 21H
    LEA SI, ENCMSG
    XOR CH, CH
    MOV CL, COUNT_LEN
HEX_LOOP:
    MOV AL, [SI]
    CALL PRINT_HEX
    MOV DL, ' '
    MOV AH, 02H
    INT 21H
    INC SI
    LOOP HEX_LOOP

    LEA DX, DEC_LBL
    MOV AH, 09H
    INT 21H
    LEA DX, DECMSG
    MOV AH, 09H
    INT 21H
    JMP EXIT

NO_INPUT:
    LEA DX, EMPTY_MSG
    MOV AH, 09H
    INT 21H

EXIT:
    MOV AH, 4CH
    INT 21H
MAIN ENDP

PRINT_HEX PROC
    PUSH AX
    PUSH BX
    PUSH CX
    PUSH DX
    MOV BL, AL
    MOV CL, 4
    SHR AL, CL
    CALL HEX_DIGIT
    MOV AL, BL
    AND AL, 0FH
    CALL HEX_DIGIT
    POP DX
    POP CX
    POP BX
    POP AX
    RET
PRINT_HEX ENDP

HEX_DIGIT PROC
    CMP AL, 9
    JBE IS_DECIMAL
    ADD AL, 7
IS_DECIMAL:
    ADD AL, '0'
    MOV DL, AL
    MOV AH, 02H
    INT 21H
    RET
HEX_DIGIT ENDP
END MAIN
