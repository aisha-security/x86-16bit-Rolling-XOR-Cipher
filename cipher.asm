.MODEL SMALL
.STACK 100H

.DATA
    BANNER_START DB 13, 10
                 DB '============================================================', 13, 10
                 DB '  _  _ ___ _    _     ___    _____ _  _ ___ ___ ___ ', 13, 10
                 DB ' | || | __| |  | |   / _ \  |_   _| || | __| _ \ __|', 13, 10
                 DB ' | __ | _|| |__| |__| (_) |   | | | __ | _||   / _| ', 13, 10
                 DB ' |_||_|___|____|____|\___/    |_| |_||_|___|_|_\___|', 13, 10
                 DB '       WELCOME TO ENCRYPTION / DECRYPTION 101', 13, 10
                 DB '============================================================', 13, 10, '$'
    
    MSG_KEY DB 13, 10, 'ENTER A 1-CHAR XOR KEY: $'
    MSG_INVALID_KEY DB 13, 10, 'INVALID KEY. ALLOWED CHARACTERS: LETTERS, NUMBERS, AND PRINTABLE CHARACTERS.', 13, 10, '$'
    MSG_PROMPT DB 13, 10, 'ENTER A MESSAGE TO ENCRYPT: $'
    MSG_EMPTY DB 13, 10, 'INVALID MESSAGE: EMPTY. TRY AGAIN.', 13, 10, '$'
    ENCRYPT_LABEL DB 13, 10, 'Encrypted (Hex): $'
    DECRYPT_LABEL DB 13, 10, 'Decrypted: $'
    MSG_ENTER_KEY DB 13, 10, 'WAW HOW ORIGINAL, USING ENTER AS A KEY... TRY AN ACTUAL CHARACTER PLEASE', 13, 10, '$'
    MSG_SPACE_KEY DB 13, 10, 'CONGRATULATIONS, SPACEBAR WAS THE JOKER.', 13, 10, '$'
    REDO_MSG DB 13, 10, 'WANT TO REDO? Y/N: $'
    MSG_INVALID_YN DB 13, 10, 13, 10, 'INVALID INPUT. PLEASE PRESS Y OR N.', 13, 10, '$'

    FINISH_MSG   DB 13, 10, 13, 10
                 DB '========================================================', 13, 10
                 DB '   ___  ___   ___  ___  _____   _____ ', 13, 10
                 DB '  / __|/ _ \ / _ \|   \| _ ) \ / / __|', 13, 10
                 DB ' | (_ | (_) | (_) | |) | _ \\ V /| _| ', 13, 10
                 DB '  \___|\___/ \___/|___/|___/ |_| |___|', 13, 10
                 DB '  THANK YOU FOR YOUR TIME, HOPE YOU ENJOYED IT!', 13, 10
                 DB '========================================================', 13, 10, 13, 10, 13, 10, '$'


    INPUT_BUFFER DB 80, 0, 80 dup (?)
    ENCRYPTED_BUFFER DB 80 dup (?)
    DECRYPTED_BUFFER DB 80 dup (?)
    KEY DB ?

.CODE
    START:

        MOV AX, @DATA
        MOV DS, AX

        LEA DX, BANNER_START
        CALL PRINT_STR

    MAIN_LOOP:
        ASK_KEY:
            LEA DX, MSG_KEY
            CALL PRINT_STR

            MOV AH, 01H
            INT 21H

            CMP AL, 00H
            JE EXTENDED_KEY
            CMP AL, 0E0H
            JE EXTENDED_KEY

            CMP AL, 20H
            JE SPACE_JOKE

            CMP AL, 0DH
            JE ENTER_JOKE

            CMP AL, 21H
            JB INVALID_KEY
            CMP AL, 7EH
            JA INVALID_KEY

            JMP FINISH

        EXTENDED_KEY:
            INT 21H
        
        INVALID_KEY:
            LEA DX, MSG_INVALID_KEY
            CALL PRINT_STR
            JMP ASK_KEY

        ENTER_JOKE:
            LEA DX, MSG_ENTER_KEY
            CALL PRINT_STR
            JMP ASK_KEY  

        SPACE_JOKE:
            LEA DX, MSG_SPACE_KEY
            PUSH AX
            CALL PRINT_STR
            POP AX
            JMP FINISH

        FINISH:

        MOV KEY, AL

        ASK_MSG:
            
            LEA DX, MSG_PROMPT
            CALL PRINT_STR
            LEA DX, INPUT_BUFFER
            MOV AH, 0AH
            INT 21H

            MOV CL, [INPUT_BUFFER + 1]
            MOV CH, 0
            JCXZ IS_EMPTY
            JMP FINISH2
        

        IS_EMPTY:
            LEA DX, MSG_EMPTY
            CALL PRINT_STR
            JMP ASK_MSG
            
        FINISH2:

        LEA SI, INPUT_BUFFER + 2
        LEA DI, ENCRYPTED_BUFFER
        MOV BL, KEY
        MOV BH, 01H
        MOV DL, 02H

        ENCRYPTION:
            MOV AL, [SI]
            XOR AL, BL
            ROL AL, 1
            MOV [DI], AL
            ADD BL, BH
            XCHG BH, DL
            INC SI
            INC DI
        LOOP ENCRYPTION 

        LEA DX, ENCRYPT_LABEL
        CALL PRINT_STR

        MOV CL, [INPUT_BUFFER + 1]
        MOV CH, 00H
        
        LEA SI, ENCRYPTED_BUFFER

        PRINT_HEX:
            MOV AL, [SI]
            CALL PRINT_HEX_BYTE
            MOV DL, ' '
            MOV AH, 02H
            INT 21H
            INC SI
        LOOP PRINT_HEX

        MOV CL, [INPUT_BUFFER + 1]
        MOV CH, 00H
        LEA SI, ENCRYPTED_BUFFER
        LEA DI, DECRYPTED_BUFFER
        MOV BL, KEY
        MOV BH, 01H
        MOV DL, 02H

        DECRYPTION:
            MOV AL, [SI]
            ROR AL, 1
            XOR AL, BL
            MOV [DI], AL
            ADD BL, BH
            XCHG BH, DL
            INC SI
            INC DI 
        LOOP DECRYPTION

        LEA DX, DECRYPT_LABEL
        CALL PRINT_STR

        MOV CL, [INPUT_BUFFER + 1]
        MOV CH, 00H
        LEA SI, DECRYPTED_BUFFER
        
        PRINT_DECRYPTED:
            MOV DL, [SI]
            MOV AH, 02H
            INT 21H
            INC SI
        LOOP PRINT_DECRYPTED

        ASK_REDO:
            LEA DX, REDO_MSG
            CALL PRINT_STR
            MOV AH, 01H
            INT 21H

            CMP AL, 00H
            JE EXTENDED_REDO
            CMP AL, 0E0H
            JE EXTENDED_REDO

            CMP AL, 'Y'
            JE DO_REDO
            CMP AL, 'y'
            JE DO_REDO
            CMP AL, 'N'
            JE THE_END
            CMP AL, 'n'
            JE THE_END

            LEA DX, MSG_INVALID_YN
            CALL PRINT_STR
            JMP ASK_REDO

        EXTENDED_REDO:
            INT 21H
            LEA DX, MSG_INVALID_YN
            CALL PRINT_STR
            JMP ASK_REDO

        THE_END:
            LEA DX, FINISH_MSG
            CALL PRINT_STR
            JMP CLEAR_ALL
        DO_REDO:
            JMP MAIN_LOOP
;======================================================
        CLEAR_ALL:
            MOV AH, 4CH
            INT 21H

        NIBBLE_TO_ASCII PROC
            CMP AL, 9
            JBE IS_DIGIT
            ADD AL, 7
        IS_DIGIT:
            ADD AL, '0'
            RET
        NIBBLE_TO_ASCII ENDP

        PRINT_HEX_BYTE PROC
            PUSH AX
            PUSH BX
            PUSH CX
            PUSH DX
            MOV BL, AL

            MOV AL, BL
            MOV CL, 4
            SHR AL, CL
            CALL NIBBLE_TO_ASCII
            MOV DL, AL
            MOV AH, 02H
            INT 21H

            MOV AL, BL
            AND AL, 0FH
            CALL NIBBLE_TO_ASCII
            MOV DL, AL
            MOV AH, 02H
            INT 21H

            POP DX
            POP CX
            POP BX
            POP AX
            RET
        PRINT_HEX_BYTE ENDP

        PRINT_STR PROC
            MOV AH, 09H
            INT 21H
            RET
        PRINT_STR ENDP
    END START
