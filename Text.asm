.386
.model flat, stdcall
.stack 4096
ExitProcess PROTO, dwExitCode: DWORD

INCLUDE Irvine32.inc
TITLE TYPING TUTOR GAME

.data 
    ; Typing tutor strings
    strOne BYTE "Assembly language programming with Irvine32 provides convenient functions for input and output operations.", 0
    strTwo BYTE "The Irvine32 library simplifies assembly programming by offering built-in procedures like WriteChar for displaying characters and ReadChar for receiving user input, making it easier to handle basic tasks.", 0
    strThree BYTE "By using the Irvine32 library, assembly language programmers can focus on core logic without worrying about low-level details of handling input and output, as the library provides functions which are essential for creating interactive programs.", 0

    ; Game variables
    counter BYTE 0
    cord_Y BYTE 0
    Lost BYTE 0
    hoverLvl BYTE 1
    
    ; Menu messages
    msgWlcm BYTE "Welcome to the Typing Tutor Game!", 0
    navMsg BYTE "Please select one of the following game modes using arrow keys", 0
    easyMsg BYTE "EASY MODE", 0
    mediumMsg BYTE "MEDIUM MODE", 0
    hardMsg BYTE "HARD MODE", 0

    ; Loading screen
    startGame BYTE "GAME STARTING IN", 0
    dot BYTE ".", 0
    three BYTE "3", 0
    two BYTE "2", 0
    one BYTE "1", 0
    go BYTE "Ready Set Go!", 0

    ; Results
    mistakeMsg BYTE "Mistakes: ", 0
    accuracyMsg BYTE "Accuracy: ", 0
    wordsCompleteMsg BYTE "Words Completed: ", 0
    lostMsg BYTE "You lost!", 0
    wonMsg BYTE "You won! ", 0

    ; Statistics
    typedWords DWORD 0
    mistakes DWORD 0
    totalMistakes DWORD 0
    accuracy DWORD 0
    totalchars DWORD 0
    correctchars DWORD 0

.code

; Color utilities

set_Green PROC USES eax
    mov eax, green + (black * 16)
    call SetTextColor
    ret
set_Green ENDP

set_Red PROC USES eax
    mov eax, RED + (black * 16)
    call SetTextColor
    ret
set_Red ENDP

restoreColors PROC USES eax
    mov eax, white + (black * 16)
    call SetTextColor
    ret
restoreColors ENDP


; Loading screen countdown

screenLoader PROC uses edx eax ecx
    mov dl, 30
    mov dh, 12
    call gotoxy
    mov edx, OFFSET startGame
    call WriteString

    mov ecx, 3
dots:
    mov eax, 500
    call Delay
    mov edx, OFFSET dot
    call WriteString
    loop dots

    call clrscr
    mov dl, 37
    mov dh, 12
    call gotoxy
    mov edx, OFFSET three
    call WriteString
    mov eax, 500
    call Delay
    call clrscr

    mov dl, 37
    mov dh, 12
    call gotoxy
    mov edx, OFFSET two
    call WriteString
    mov eax, 500
    call Delay
    call clrscr

    mov dl, 37
    mov dh, 12
    call gotoxy
    mov edx, OFFSET one
    call WriteString
    mov eax, 500
    call Delay
    call clrscr

    mov dl, 32
    mov dh, 12
    call gotoxy
    mov edx, OFFSET go
    call WriteString
    mov eax, 500
    call Delay
    call clrscr
    ret
screenLoader ENDP


; Display menu

displayMenu PROC uses edx eax
    mov dl, 20
    mov dh, 8
    call gotoxy
    mov edx, OFFSET msgWlcm
    call WriteString

    mov dl, 10
    mov dh, 10
    call gotoxy
    mov edx, OFFSET navMsg
    call WriteString

    .IF hoverLvl == 1
        call set_Green
    .ENDIF
    mov dl, 34
    mov dh, 13
    call gotoxy
    mov edx, OFFSET easyMsg
    call WriteString
    call restoreColors

    .IF hoverLvl == 2
        call set_Green
    .ENDIF
    mov dl, 34
    mov dh, 15
    call gotoxy
    mov edx, OFFSET mediumMsg
    call WriteString
    call restoreColors

    .IF hoverLvl == 3
        call set_Green
    .ENDIF
    mov dl, 34
    mov dh, 17
    call gotoxy
    mov edx, OFFSET hardMsg
    call WriteString
    call restoreColors
    ret
displayMenu ENDP


; Menu navigation

open_menu PROC uses edx eax
    call displayMenu

searchForKey:
    mov eax, 100
    call Delay
    call ReadKey

    .IF dx == VK_DOWN
        inc hoverLvl
        .IF hoverLvl > 3
            mov hoverLvl, 1
        .ENDIF
    .ELSEIF dx == VK_UP
        dec hoverLvl
        .IF hoverLvl < 1
            mov hoverLvl, 3
        .ENDIF
    .ELSEIF dx == VK_RETURN
        jmp goToGame
    .ENDIF

    call displayMenu
    
    ; Hide cursor
    call getMaxXy
    mov dl, 119
    mov dh, 29
    call gotoxy
    
    jmp searchForKey

goToGame:
    ret
open_menu ENDP


; Display prompt

displayPrompt PROC USES edx
    mov edx, esi
    call WriteString
    ret
displayPrompt ENDP


; Return to start position

returnToStart PROC USES edx
    mov dl, 0
    mov dh, 0
    call Gotoxy
    ret
returnToStart ENDP


; Position cursor

positionCursor PROC USES edx
    mov dh, cord_Y
    mov dl, counter
    call gotoxy
    ret
positionCursor ENDP


; Handle backspace

dealBSpace PROC USES edx
    cmp counter, 0
    jne NOT_EDGE
    cmp cord_Y, 0
    je NO_ACTION

    call getMaxXY
    mov counter, dl
    dec cord_Y

NOT_EDGE:
    mov al, BYTE PTR [esi]
    cmp al, BYTE PTR [esi + 1]
    je REMOVE_CORRECT
    jmp REMOVE_MISTAKE

REMOVE_CORRECT:
    dec correctChars
    jmp CONTINUE_BACKSPACE

REMOVE_MISTAKE:
    dec mistakes
    dec totalMistakes

CONTINUE_BACKSPACE:
    dec counter
    dec esi
    call restoreColors
    call positionCursor

NO_ACTION:
    ret
dealBSpace ENDP

; ------------------------
; Main typing test
; ------------------------
runTest PROC USES eax esi
    mov typedWords, 0
    mov mistakes, 0
    mov totalMistakes, 0
    mov correctChars, 0
    mov totalchars, LENGTHOF strOne

L_INPUT:
    call ReadChar
    
    cmp al, 8
    jne NOT_BACKSPACE
    call dealBSpace
    jmp done

NOT_BACKSPACE:
    cmp BYTE PTR [esi], al
    jne MISMATCH_CHAR

    call set_Green
    inc correctChars
    jmp MATCH_CHAR

MISMATCH_CHAR:
    call set_Red
    inc mistakes
    inc totalMistakes

MATCH_CHAR:
    mov al, BYTE PTR [esi]
    call WriteChar
    inc esi
    inc counter

    cmp BYTE PTR [esi], 0
    je CHECK_LAST_WORD

    cmp al, " "
    je INCREMENT_WORDS

    call getMaxXY
    dec dl
    cmp dl, counter
    jae IN_BOUND

    inc cord_Y
    mov counter, 0

IN_BOUND:
    jmp L_INPUT

INCREMENT_WORDS:
    mov eax, mistakes
    cmp eax, 0
    je WORD_IS_CORRECT
    mov mistakes, 0
    jmp L_INPUT

WORD_IS_CORRECT:
    inc typedWords
    mov mistakes, 0
    jmp L_INPUT

DONE:
    call positionCursor
    jmp L_INPUT

CHECK_LAST_WORD:
    mov eax, mistakes
    cmp eax, 0
    je WORD_IS_CORRECT_FINAL
    jmp FINISHED_TYPING

WORD_IS_CORRECT_FINAL:
    inc typedWords

FINISHED_TYPING:
    mov eax, correctchars
    mov ebx, totalchars

    mov ecx, 100
    mul ecx
    xor edx, edx
    div ebx
    mov accuracy, eax

    .IF totalmistakes > 0
        mov lost, 1
    .ENDIF

    mov counter, 0
    ret
runTest ENDP

; ------------------------
; Typing tutor game
; ------------------------
typingTutorGame PROC USES esi ecx
    .IF hoverLvl == 1
        mov esi, OFFSET strOne
        mov ecx, LENGTHOF strOne
    .ELSEIF hoverLvl == 2
        mov esi, OFFSET strTwo
        mov ecx, LENGTHOF strTwo
    .ELSEIF hoverLvl == 3
        mov esi, OFFSET strThree
        mov ecx, LENGTHOF strThree
    .ENDIF

    dec ecx
    call displayPrompt
    call returnToStart
    call runTest
    call restoreColors
    ret
typingTutorGame ENDP


; Display final message

msgFinish PROC
    call clrscr
    mov dl, 35
    mov dh, 10
    call gotoxy
    .IF Lost == 1
        mov edx, OFFSET lostMsg
    .ELSE
        mov edx, OFFSET wonMsg
    .ENDIF
    call WriteString
    ret
msgFinish ENDP

; ------------------------
; Final game report
; ------------------------
finalGameReport PROC uses EDX EAX
    mov dl, 29
    mov dh, 12
    call gotoxy
    mov edx, OFFSET mistakeMsg
    call WriteString
    mov eax, totalmistakes
    call WriteDec
    call crlf

    mov dl, 29
    mov dh, 13
    call gotoxy
    mov edx, OFFSET accuracyMsg
    call WriteString
    mov eax, accuracy
    call WriteDec
    call crlf

    mov dl, 29
    mov dh, 14
    call gotoxy
    mov edx, OFFSET wordsCompleteMsg
    call WriteString
    mov eax, typedWords
    call WriteDec
    call crlf
    ret
finalGameReport ENDP

; ------------------------
; Main program
; ------------------------
main PROC
    call restoreColors
    call clrscr
    call getMaxXy
    mov dl, 119
    mov dh, 29
    call gotoxy
    call open_menu
    call clrscr
    call screenLoader
    call typingTutorGame
    call msgFinish
    call crlf
    call finalGameReport
    mov eax, 1000
    call delay

    INVOKE ExitProcess, 0
main ENDP

END main



