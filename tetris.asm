[bits 16]
[org 0x7c00]

BACKBUF_SEG equ 0x2000
STATE_BASE  equ 0x0500
piece_cell  equ STATE_BASE+2
piece_shape equ STATE_BASE+4
next_piece  equ STATE_BASE+6
score       equ STATE_BASE+8

SCORE_POS   equ 214
PREVIEW_POS equ 366

reset:
    xor ax, ax
    mov ds, ax
    mov [score], ax
    mov ss, ax
    mov sp, ax

    int 0x10
    inc ah
    mov cx, BACKBUF_SEG
    int 0x10
    mov es, cx

    xor di, di
    mov ax, 0x7020
    mov ch, 4
    rep stosw

    mov di, 182
    mov dl, 20
    xor ah, ah
.fill_well:
    mov cl, 10
    rep stosw
    add di, 60
    dec dx
    jnz .fill_well

    in al, 0x40
    aam 7
    mov [next_piece], al
    jmp main_loop.spawn

main_loop:
.idle:
    hlt
    mov ah, 0x01
    int 0x16
    jz .no_input

    xor ah, ah
    int 0x16

    cmp al, ' '
    je .hard_drop
    sub ah, 0x4B
    cmp ah, 5
    je .step_down
    cmp ah, 0xFD
    je .rotate
    cmp ah, 2
    ja .no_input

.shift:
    movsx dx, ah
    dec dx
    shl dx, 1

    call erase_piece
    add bp, dx
    call draw_piece
    jnc .redraw

    sub bp, dx
    jmp .no_input

.hard_drop:
    call drop_one_row
    jc .spawn
    call present
    jmp .hard_drop

.rotate:
    call erase_piece
    mov ax, [piece_shape]

.rot_init:
    mov bl, 3
.rot_col:
    mov di, bx
    mov cl, 4
.rot_row:
    bt  ax, di
    rcl dx, 1
    add di, 4
    loop .rot_row
    dec bx
    jns .rot_col

.rot_normalize:
    test dx, 0x1111
    jnz .rot_done
    shr dx, 1
    jmp .rot_normalize

.rot_done:
    mov [piece_shape], dx
    push ax
    call draw_piece
    pop ax
    jnc .redraw
    mov [piece_shape], ax

.redraw:
    call present

.no_input:
    test byte [0x046C], 7
    jnz .idle

.step_down:
    call drop_one_row
    jnc .present_frame

.spawn:
    mov bx, 1702
    mov bp, bx
    push es
    pop ds
    mov ax, 0x0020

.scan_row:
    mov di, bx
    mov cl, 10
    repne scasw
    jnz .line_full
    mov si, bx
    mov di, bp
    mov cl, 10
    rep movsw
    sub bp, 80
    jmp short .scan_next
.line_full:
    add word [ss:score], 100
.scan_next:
    sub bx, 80
    cmp bx, 102
    jnz .scan_row

    mov di, 182
.blank_rows:
    cmp di, bp
    ja .lines_done
    mov cl, 10
    rep stosw
    add di, 60
    jmp .blank_rows

.lines_done:
    push ss
    pop ds

    mov ax, [score]
    mov di, SCORE_POS
    mov bl, 10
    mov cl, 6
.score_digit:
    cwd
    div bx
    add dl, '0'
    mov [es:di], dl
    dec di
    dec di
    loop .score_digit

    mov bl, [next_piece]
    call load_shape
    mov [piece_shape], cx
    mov [piece_cell], ax
    mov bp, 188
    call draw_piece
    jc game_over

    in al, 0x40
    add al, [next_piece]
    aam 7
    mov [next_piece], al

    cbw
    mov di, PREVIEW_POS
    push di
    push ax
    mov al, 0x20
    dec si
    call render_shape
    pop bx
    call load_shape
    mov si, cx
    pop di
    call render_shape

.present_frame:
    call present
    jmp main_loop

game_over:
    xor ah, ah
    int 0x16
    jmp reset

load_shape:
    mov cl, [shape_table+bx]
    mov ax, 0x08DB
    add ah, bl
    ret

erase_piece:
    mov ax, 0x0020
    jmp short render_cell

drop_one_row:
    call erase_piece
    add bp, 80
draw_piece:
    mov ax, [piece_cell]
render_cell:
    mov di, bp
    mov si, [piece_shape]
render_shape:
    mov bl, 4
.shape_row:
    mov cl, 4
.shape_col:
    shr si, 1
    jnc .empty_cell
    or ah, ah
    jz .put
    cmp byte [es:di+1], 0
    jne on_collision
.put:
    stosw
    jmp short .next_cell
.empty_cell:
    scasw
.next_cell:
    loop .shape_col
    add di, 72
    dec bx
    jnz .shape_row
    ret

present:
    push es
    push es
    pop ds
    push 0xB800
    pop es
    jmp short blit
on_collision:
    push es
    push 0xB800
    pop ds
blit:
    xor si, si
    xor di, di
    mov ch, 4
    rep movsw
    pop es
finish_blit:
    push ss
    pop ds
    stc
    ret

shape_table db 0x0F, 0x33, 0x72, 0x36, 0x63, 0x74, 0x71

times 510-($-$$) db 0
dw 0xAA55
