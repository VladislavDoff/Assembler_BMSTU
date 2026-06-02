stk segment para stack 'STACK'
    db 200 dup(0)
stk ends

dseg segment para public 'DATA'
    matrix db 51 dup(0)
    mesn db "Input n: ", '$'
    mesm db "Input m: ", '$'
    mesi db "Input matrix: ", 13, 10, '$'
    meso db "Matrix: ", 13, 10, '$'
    lr db 13, 10, '$'
    minmax db 0ffh, 0
           dw 0, 0
    n db 0
    m db 0
dseg ends

cseg segment para public 'CODE'
    assume cs:cseg, ds:dseg, ss:stk

outputmes proc near
    mov ah, 09h
    int 21h
    ret
outputmes endp

inputvar proc near
    call outputmes
    mov ah, 01h
    int 21h
    mov dx, offset lr
    call outputmes
    ret
inputvar endp

inputmatrix proc near
    mov dx, offset mesi
    call outputmes

    mov bx, offset m
    mov al, [bx]
    mov ah, 0

    mov bx, offset n
    mov cl, [bx]
    mov ch, 0

    mov bx, offset matrix
    row_loop_i:
        push cx
        push ax
        push ax

        pop cx
        mov si, 0
        col_loop_i:
            mov ah, 02h
            mov dl, 0
            int 21h
            mov ah, 01h
            int 21h

            mov [bx + si], al
            inc si
            loop col_loop_i

        mov ah, 09h
        mov dx, offset lr 
        int 21h
        add bx, 9

        pop ax
        pop cx
        loop row_loop_i

    ret
inputmatrix endp

outputmatrix proc near
    mov dx, offset meso
    call outputmes

    mov bx, offset m
    mov al, [bx]
    mov ah, 0

    mov bx, offset n
    mov cl, [bx]
    mov ch, 0

    mov bx, offset matrix
    row_loop_o:
        push cx
        push ax
        push ax

        pop cx
        mov si, 0
        col_loop_o:
            mov ah, 02h
            mov dl, 0
            int 21h
            mov dl, [bx + si]
            int 21h

            inc si
            loop col_loop_o

        mov ah, 09h
        mov dx, offset lr 
        int 21h
        add bx, 9

        pop ax
        pop cx
        loop row_loop_o
    ret
outputmatrix endp

find_minmax proc near
    mov bx, offset m
    mov al, [bx]
    mov ah, 0

    mov bx, offset n
    mov cl, [bx]
    mov ch, 0

    mov bx, offset matrix
    find_row_loop:
        push cx
        push ax
        push ax

        pop cx
        push bx
        mov si, 0
        find_col_loop:
            mov di, offset minmax
            
            mov ah, [di]
            mov al, [bx+si]
            cmp ah, al
            ja if_min
            jmp end_if_min
            if_min:
                mov [di], al
                pop dx
                push dx
                mov [di+2], dx 
                jmp end_if_min
            end_if_min: 

            mov ah, [di+1]
            mov al, [bx+si]
            cmp ah, al
            jb if_max
            jmp end_if_min
            if_max:
                mov [di+1], al
                pop dx
                push dx
                mov [di+4], dx
                jmp end_if_max
            end_if_max:

            inc si
            loop find_col_loop

        add bx, 9
        pop dx
        pop ax
        pop cx
        loop find_row_loop
 
    ret
find_minmax endp

swap_minmax proc near
    mov bx, offset minmax
    ; Найти строку минимального
    mov si, [bx + 2]
    ; Найти строку максимального
    mov di, [bx + 4]
    ; Поменять местами
    mov bx, offset m
    mov cl, [bx]
    mov ch, 0
    swap_loop:
        mov ah, [di]
        mov al, [si]
        mov [di], al 
        mov [si], ah
        inc si 
        inc di
        loop swap_loop
    ret 
swap_minmax endp

main:
    mov ax, dseg 
    mov ds, ax

    ; Ввод n
    mov dx, offset mesn
    call inputvar
    sub al, 48
    mov bx, offset n
    mov [bx], al

    ; Ввод m
    mov dx, offset mesm
    call inputvar
    sub al, 48
    mov bx, offset m
    mov [bx], al

    ; Ввод матрицы
    call inputmatrix

    ; Найти минимальный и максимальный 
    call find_minmax 

    ; Swap 
    call swap_minmax

    ; Вывод матрицы
    call outputmatrix

    ; Выход из программы
    mov ah, 4ch
    int 21h
cseg ends
    end main