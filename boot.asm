bits 16
org 0x7C00

    cli
    xor ax, ax
    mov ss, ax
    mov sp, 0x7C00
    mov ds, ax
    mov es, ax
    sti
    cld

    ; BIOS passes the boot drive in DL. Read sectors 2 and 3.
    mov bx, 0x8000
    mov ax, 0x0202
    mov cx, 0x0002
    xor dh, dh
    int 0x13
    jc disk_error

    mov ax, 0x0013
    int 0x10
    xor ax, ax
    mov ds, ax
    mov ax, 0xA000
    mov es, ax
    cld

    ; 224 × 32 bitmap, one bit per pixel, centered at the top.
    mov si, 0x8000
    mov di, 8*320+48
    mov dx, 32
.row:
    mov cx, 28
.byte:
    lodsb
    mov ah, al
    mov bl, 8
.pixel:
    mov al, 5
    shl ah, 1
    jnc .background
    mov al, 15
.background:
    stosb
    dec bl
    jnz .pixel
    loop .byte
    add di, 320-224
    dec dx
    jnz .row

    ; Draw each scanline pixel by pixel in the lower half.
    mov bx, 104*320+160
    mov dx, 1
.triangle:
    mov di, bx
    mov cx, dx
    mov al, 10
    rep stosb
    add bx, 319
    add dx, 2
    cmp dx, 145
    jb .triangle
    jmp idle

disk_error:
    mov ax, 0x0E45
    xor bx, bx
    int 0x10
idle:
    cli
    hlt
    jmp idle

times 510-($-$$) db 0
dw 0xAA55
