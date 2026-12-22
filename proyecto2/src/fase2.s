.section
.data

hex_digits:
    .ascii "0123456789ABCDEF"

space_char:
    .ascii " "

nl_char:
    .ascii "\n"

//ensajes de error
msg_uso:
    .ascii "Uso: ./fase2 /ruta/absoluta/imagen.bmp\n"
    .set len_uso, . - msg_uso

msg_err_ruta:
    .ascii "Error: la ruta debe ser absoluta y empezar con '/'\n"
    .set len_err_ruta, . - msg_err_ruta

msg_err_open:
    .ascii "error: no se pudo abrir el archivo\n"
    .set len_err_open, . - msg_err_open

msg_err_read:
    .ascii "error: no se pudieron leer los 54 bytes de cabecera\n"
    .set len_err_read, . - msg_err_read

msg_err_firma:
    .ascii "Error: la firma no es 'BM'\n"
    .set len_err_firma, . - msg_err_firma

msg_err_bpp:
    .ascii "Error: el BMP no es de 24 bits por pixel\n"
    .set len_err_bpp, . - msg_err_bpp

msg_err_comp:
    .ascii "Error: el BMP esta comprmido; se requiere compresion 0\n"
    .set len_err_comp, . - msg_err_comp

msg_err_dim:
    .ascii "Error: ancho o alto invalido\n"
    .set len_err_dim, . - msg_err_dim

msg_err_offset:
    .ascii "error: offset de pixees invalido (< 54)\n"
    .set len_err_offset, . - msg_err_offset

msg_err_mmap:
    .ascii "Error: no se pudo asignar memoria (mmap)\n"
    .set len_err_mmap, . - msg_err_mmap

msg_err_read_full:
    .ascii "Error: no se pudo leer el archivo completo\n"
    .set len_err_read_full, . - msg_err_read_full

msg_err_size:
    .ascii "Error: tamano calcuado no coincide con cabecera\n"
    .set len_err_size, . - msg_err_size

//ensajes de debug
msg_ancho:
    .ascii "Ancho (px):         0x"
    .set len_ancho, . - msg_ancho

msg_alto:
    .ascii "Alto (px):          0x"
    .set len_alto, . - msg_alto

msg_stride:
    .ascii "Stride (bytes):     0x"
    .set len_stride, . - msg_stride

msg_matriz:
    .ascii "Matriz (bytes):     0x"
    .set len_matriz, . - msg_matriz

msg_offset:
    .ascii "Offset pixeles:     0x"
    .set len_offset, . - msg_offset

msg_archivo:
    .ascii "Tam archivo:        0x"
    .set len_archivo, . - msg_archivo

msg_pixel0:
    .ascii "Primer pixel B,G,R: "
    .set len_pixel0, . - msg_pixel0

msg_lastpixel:
    .ascii "Ultimo pixel B,G,R: "
    .set len_lastpixel, . - msg_lastpixel

msg_ok:
    .ascii "Fase 2 completada. Archivo leido y validado.\n"
    .set len_ok, . - msg_ok

.section .bss
.balign 8

cabecera: .skip 54
ancho: .skip 4
alto: .skip 4
stride: .skip 4
matriz_size: .skip 4
offset_pixeles: .skip 4
tam_archivo: .skip 4

.section .text
.global _start

_start:
    //argumentos 
    ldr x0, [sp]
    cmp x0, #2
    b.lt error_uso

    ldr x1, [sp, #16]
    ldrb w0, [x1]
    cmp w0, #47
    b.ne error_ruta

    //openat
    mov x0, -100
    mov x2, #0
    mov x3, #0
    mov x8, #56
    svc #0
    cmp x0, #0
    b.lt error_open
    mov x19, x0 //x19= fd

    //lectura 54 bytes de cabecera
    mov x0, x19
    ldr x1, =cabecera
    mov x2, #54
    mov x8, #63
    svc #0
    cmp x0, #54
    b.ne error_read

    //validaciojn cabecera 
    ldr x1, =cabecera

    //"BM"
    ldrh w0, [x1, #0x00]
    mov w2, #0x4D42
    cmp w0, w2
    b.ne error_firma

    ldrh w0, [x1, #0x1C]
    cmp w0, #24
    b.ne error_bpp

    //compresion==0
    ldr w0, [x1, #0x1E]
    cmp w0, #0
    b.ne error_comp

    //ancho>0
    ldr w0, [x1, #0x12]
    cmp w0, #0
    b.le error_dim
    ldr x2, =ancho
    str w0, [x2]

    //alto>0
    ldr w0, [x1, #0x16]
    cmp w0, #0
    b.le error_dim
    ldr x2, =alto
    str w0, [x2]

    //offset_pixels (campo 0x0A)>=54 o algo asi
    ldr w0, [x1, #0x0A]
    cmp w0, #54
    b.lt error_offset
    ldr x2, =offset_pixeles
    str w0, [x2]

//calculo stride, matriz_size, tam_archivo
    //stride=4 * floor((ancho*3 + 3) / 4)
    ldr w0, [x1, #0x12]
    mov w2, #3
    mul w0, w0, w2
    add w0, w0, #3
    lsr w0, w0, #2
    lsl w0, w0, #2
    ldr x2, =stride
    str w0, [x2]

    //formula matriz_size=stride*alto
    ldr w1, [x1, #0x16]
    mul w0, w0, w1
    ldr x2, =matriz_size
    str w0, [x2]

    //formula tam_archivo =offset_pixeles + matriz_size
    ldr x2, =offset_pixeles
    ldr w1, [x2]
    add w0, w0, w1 //w0 = tam_archivo

    ldr x1, =cabecera
    ldr w2, [x1, #0x02]
    cmp w0, w2
    b.ne error_size

    ldr x2, =tam_archivo
    str w0, [x2]

    //mmap: reservacion buffer del tamano del archivo
    mov x20, x0 //x20=tam_arhivo 
    mov x0, #0              
    mov x1, x20             
    mov x2, #3  //PROT_READ | PROT_WRITE
    mov x3, #0x22 //MAP_PRIVATE | MAP_ANONYMOUS
    mov x4, -1 //fd
    mov x5, #0 
    mov x8, #222 //map
    svc #0
    cmp x0, #0
    b.lt error_mmap
    mov x21, x0  //x21=buffer apuntador

    //lseek back to 0
    mov x0, x19
    mov x1, #0
    mov x2, #0  //SEEK_SET
    mov x8, #62 //syscall lseek
    svc #0

    //read full file en el buffer
    mov x0, x19
    mov x1, x21
    mov x2, x20
    mov x8, #63
    svc #0
    cmp x0, x20
    b.ne error_read_full

    mov x0, x19
    mov x8, #57
    svc #0

    //debug impresion de campos 
    //ancho
    ldr x1, =msg_ancho
    ldr x2, =len_ancho
    mov x0, #1
    mov x8, #64
    svc #0
    ldr x2, =ancho
    ldr w0, [x2]
    bl print_hex_word
    bl print_newline

    //alto
    ldr x1, =msg_alto
    ldr x2, =len_alto
    mov x0, #1
    mov x8, #64
    svc #0
    ldr x2, =alto
    ldr w0, [x2]
    bl print_hex_word
    bl print_newline

    //strid
    ldr x1, =msg_stride
    ldr x2, =len_stride
    mov x0, #1
    mov x8, #64
    svc #0
    ldr x2, =stride
    ldr w0, [x2]
    bl print_hex_word
    bl print_newline

    //matriz_size
    ldr x1, =msg_matriz
    ldr x2, =len_matriz
    mov x0, #1
    mov x8, #64
    svc #0
    ldr x2, =matriz_size
    ldr w0, [x2]
    bl print_hex_word
    bl print_newline

    //offset_pixeles
    ldr x1, =msg_offset
    ldr x2, =len_offset
    mov x0, #1
    mov x8, #64
    svc #0
    ldr x2, =offset_pixeles
    ldr w0, [x2]
    bl print_hex_word
    bl print_newline

    //tam_archivo
    ldr x1, =msg_archivo
    ldr x2, =len_archivo
    mov x0, #1
    mov x8, #64
    svc #0
    mov w0, w20
    bl print_hex_word
    bl print_newline

//Primer pixel

    ldr x1, =msg_pixel0
    ldr x2, =len_pixel0
    mov x0, #1
    mov x8, #64
    svc #0

    ldr x2, =offset_pixeles
    ldr w3, [x2]
    add x4, x21, x3 //buffer+offset_pixeles

    ldrb w0, [x4]
    bl print_hex_byte
    bl print_space
    ldrb w0, [x4, #1]
    bl print_hex_byte
    bl print_space
    ldrb w0, [x4, #2]
    bl print_hex_byte
    bl print_newline

//ultimo pixel
 
    ldr x1, =msg_lastpixel
    ldr x2, =len_lastpixel
    mov x0, #1
    mov x8, #64
    svc #0

    //formula last_row_offset =(alto-1)* stride
    ldr x2, =alto
    ldr w3, [x2]
    sub w3, w3, #1
    ldr x2, =stride
    ldr w4, [x2]
    mul w3, w3, w4

    //formula last_pixel_in_row = (ancho - 1) * 3
    ldr x2, =ancho
    ldr w4, [x2]
    sub w4, w4, #1
    mov w5, #3
    mul w4, w4, w5

    add w3, w3, w4
    ldr x2, =offset_pixeles
    ldr w4, [x2]
    add w3, w3, w4 //offset total dese buffer

    add x4, x21, x3  

    ldrb w0, [x4]
    bl print_hex_byte
    bl print_space
    ldrb w0, [x4, #1]
    bl print_hex_byte
    bl print_space
    ldrb w0, [x4, #2]
    bl print_hex_byte
    bl print_newline

    //exitoooo
    ldr x1, =msg_ok
    ldr x2, =len_ok
    mov x0, #1
    mov x8, #64
    svc #0

    mov x0, #0
    b exit



//Helpers


//rint_hex_byte:imprime w0 como 2 hex chars
print_hex_byte:
    sub sp, sp, #16
    ldr x1, =hex_digits

    lsr w2, w0, #4
    and w2, w2, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #0]

    and w2, w0, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #1]

    mov x0, #1
    mov x1, sp
    mov x2, #2
    mov x8, #64
    svc #0

    add sp, sp, #16
    ret

//print_hex_word: imprme w0 32 bits como 8 hex chars
print_hex_word:
    sub sp, sp, #16
    ldr x1, =hex_digits

    lsr w2, w0, #28
    and w2, w2, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #0]

    lsr w2, w0, #24
    and w2, w2, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #1]

    lsr w2, w0, #20
    and w2, w2, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #2]

    lsr w2, w0, #16
    and w2, w2, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #3]

    lsr w2, w0, #12
    and w2, w2, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #4]

    lsr w2, w0, #8
    and w2, w2, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #5]

    lsr w2, w0, #4
    and w2, w2, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #6]

    and w2, w0, #0xF
    ldrb w3, [x1, x2]
    strb w3, [sp, #7]

    mov x0, #1
    mov x1, sp
    mov x2, #8
    mov x8, #64
    svc #0

    add sp, sp, #16
    ret

print_newline:
    mov x0, #1
    ldr x1, =nl_char
    mov x2, #1
    mov x8, #64
    svc #0
    ret

print_space:
    mov x0, #1
    ldr x1, =space_char
    mov x2, #1
    mov x8, #64
    svc #0
    ret


//ERRORES

error_uso:
    ldr x1, =msg_uso
    ldr x2, =len_uso
    b print_error

error_ruta:
    ldr x1, =msg_err_ruta
    ldr x2, =len_err_ruta
    b print_error

error_open:
    ldr x1, =msg_err_open
    ldr x2, =len_err_open
    b print_error

error_read:
    ldr x1, =msg_err_read
    ldr x2, =len_err_read
    b print_error

error_firma:
    ldr x1, =msg_err_firma
    ldr x2, =len_err_firma
    b print_error

error_bpp:
    ldr x1, =msg_err_bpp
    ldr x2, =len_err_bpp
    b print_error

error_comp:
    ldr x1, =msg_err_comp
    ldr x2, =len_err_comp
    b print_error

error_dim:
    ldr x1, =msg_err_dim
    ldr x2, =len_err_dim
    b print_error

error_offset:
    ldr x1, =msg_err_offset
    ldr x2, =len_err_offset
    b print_error

error_mmap:
    ldr x1, =msg_err_mmap
    ldr x2, =len_err_mmap
    b print_error

error_read_full:
    ldr x1, =msg_err_read_full
    ldr x2, =len_err_read_full
    b print_error

error_size:
    ldr x1, =msg_err_size
    ldr x2, =len_err_size
    b print_error

print_error:
    mov x0, #1
    mov x8, #64
    svc #0
    mov x0, #1
    b exit

exit:
    mov x8, #93
    svc #0