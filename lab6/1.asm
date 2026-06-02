.model tiny
.code
.186

org 100h

main:
    jmp INIT

    CURRENT DB 0
    IS_INIT DB '1'
    SPEED DB 1Fh
    interrupt DD 0

my_interrupt:
    PUSHA
    push es
    push ds
    PUSHF

    call cs:interrupt

    mov ah, 02h
    int 1Ah

    cmp dh, CURRENT
    mov CURRENT, dh
    je END_LOOP

    mov al, 0F3h
    out 60H, al
    mov al, SPEED
    out 60H, al

    dec SPEED

    test SPEED, 01Fh
    jz RESET_SPEED
    jmp END_LOOP

    RESET_SPEED:
        mov SPEED, 01FH

    END_LOOP:
        pop DS
        pop ES
        POPA
        iret
INIT:
    mov ax, 3508h
    int 21h

    cmp es:IS_INIT, '1'
    je exit

    mov WORD PTR interrupt, bx
    mov WORD PTR interrupt + 2, es

    mov AX, 2508H                      
    mov DX, OFFSET my_interrupt
    int 21h

    mov DX, OFFSET INIT
    int 27h

EXIT:
    PUSHA
    push es
    push ds

    mov ax, 2508h
    mov dx, WORD PTR es:interrupt
    mov ds, WORD PTR es:interrupt + 2
    int 21h

    mov al, 0F3h
    out 60h, al
    mov al, 0
    out 60H, al

    pop ds
    pop es
    POPA

    mov ah, 49h
    int 21h

    mov ax, 4C00h
    int 21h

END main
