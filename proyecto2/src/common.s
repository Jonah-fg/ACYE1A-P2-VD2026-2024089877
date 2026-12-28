.section .data

.global hex_digits
hex_digits:
    .ascii "0123456789ABCDEF"

.global space_char
space_char:
    .ascii " "

.global nl_char
nl_char:
    .ascii "\n"


//mensajes de error (compartidoss)

.global msg_uso
msg_uso:
    .ascii "Uso: ./programa /ruta/absoluta/imagen.bmp\n"
    .set len_uso, . - msg_uso

.global msg_err_ruta
msg_err_ruta:
    .ascii "Error: la ruta debe ser absoluta y empezar con '/'\n"
    .set len_err_ruta, . - msg_err_ruta

.global msg_err_open
msg_err_open:
    .ascii "Error: no se pudo abrir el archivo\n"
    .set len_err_open, . - msg_err_open

.global msg_err_read
msg_err_read:
    .ascii "Error: no se pudieron leer los 54 bytes de cabecera\n"
    .set len_err_read, . - msg_err_read

.global msg_err_firma
msg_err_firma:
    .ascii "Error: la firma no es 'BM'\n"
    .set len_err_firma, . - msg_err_firma

.global msg_err_bpp
msg_err_bpp:
    .ascii "Error: el BMP no es de 24 bits por pixel\n"
    .set len_err_bpp, . - msg_err_bpp

.global msg_err_comp
msg_err_comp:
    .ascii "Error: el BMP esta comprimido; se requiere compresion 0\n"
    .set len_err_comp, . - msg_err_comp

.global msg_err_dim
msg_err_dim:
    .ascii "Error: ancho o alto invalido\n"
    .set len_err_dim, . - msg_err_dim

.global msg_err_offset
msg_err_offset:
    .ascii "Error: offset de pixeles invalido (< 54)\n"
    .set len_err_offset, . - msg_err_offset

.global msg_err_mmap
msg_err_mmap:
    .ascii "Error: no se pudo asigar memoria (mmap)\n"
    .set len_err_mmap, . - msg_err_mmap

.global msg_err_read_full
msg_err_read_full:
    .ascii "Error: no se pudo leer el archivo competo\n"
    .set len_err_read_full, . - msg_err_read_full

.global msg_err_size
msg_err_size:
    .ascii "Error: tamano calculado no coincide con cabecera\n"
    .set len_err_size, . - msg_err_size

.global msg_err_open_write
msg_err_open_write:
    .ascii "Error: no se pudo abrir el archvo para escitura\n"
    .set len_err_open_write, . - msg_err_open_write

.global msg_err_write
msg_err_write:
    .ascii "Error: no se pudo escribir el archivo\n"
    .set len_err_write, . - msg_err_write


//mensajes de debug
.global msg_ancho
msg_ancho:
    .ascii "Ancho (px):         0x"
    .set len_ancho, . - msg_ancho

.global msg_alto
msg_alto:
    .ascii "Alto (px):          0x"
    .set len_alto, . - msg_alto

.global msg_stride
msg_stride:
    .ascii "Strde (bytes):     0x"
    .set len_stride, . - msg_stride

.global msg_matriz
msg_matriz:
    .ascii "Matriz (bytes):     0x"
    .set len_matriz, . - msg_matriz

.global msg_offset
msg_offset:
    .ascii "Offset pixeles:     0x"
    .set len_offset, . - msg_offset

.global msg_archivo
msg_archivo:
    .ascii "Tam archivo:        0x"
    .set len_archivo, . - msg_archivo


//Variables compartidas .bss
.section .bss
.balign 8

.global cabecera
cabecera:
    .skip 54

.global ancho
ancho:
    .skip 4

.global alto
alto:
    .skip 4

.global stride
stride:
    .skip 4

.global matriz_size
matriz_size:
    .skip 4

.global offset_pixeles
offset_pixeles:
    .skip 4

.global tam_archivo
tam_archivo:
    .skip 4

.global ruta_bmp
ruta_bmp:
    .skip 8

.global ruta_salida
ruta_salida:
    .skip 8

.global buf_bmp
buf_bmp:
    .skip 8

.balign 16
.global imagen_buf
imagen_buf:
    .skip 16777216

//==============================================================================

.section .text
//print_hex_byte: imprime w0 como 2 hex chars

.global print_hex_byte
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


//print_hex_word: imprime w0 como 8 hex chars

.global print_hex_word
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

.global print_newline
print_newline:
    mov x0, #1
    ldr x1, =nl_char
    mov x2, #1
    mov x8, #64
    svc #0
    ret

.global print_space
print_space:
    mov x0, #1
    ldr x1, =space_char
    mov x2, #1
    mov x8, #64
    svc #0
    ret

//print_error: impresion x1 (msg), x2 (len) y sale con codigo 1
.global print_error
print_error:
    mov x0, #1
    mov x8, #64
    svc #0
    mov x0, #1
    b exit

//exit termina con codigo en x0
.global exit
exit:
    mov x8, #93
    svc #0


//error handlers (todos compartidos se supone)

.global error_uso
error_uso:
    ldr x1, =msg_uso
    ldr x2, =len_uso
    b print_error

.global error_ruta
error_ruta:
    ldr x1, =msg_err_ruta
    ldr x2, =len_err_ruta
    b print_error

.global error_open
error_open:
    ldr x1, =msg_err_open
    ldr x2, =len_err_open
    b print_error

.global error_read
error_read:
    ldr x1, =msg_err_read
    ldr x2, =len_err_read
    b print_error

.global error_firma
error_firma:
    ldr x1, =msg_err_firma
    ldr x2, =len_err_firma
    b print_error

.global error_bpp
error_bpp:
    ldr x1, =msg_err_bpp
    ldr x2, =len_err_bpp
    b print_error

.global error_comp
error_comp:
    ldr x1, =msg_err_comp
    ldr x2, =len_err_comp
    b print_error

.global error_dim
error_dim:
    ldr x1, =msg_err_dim
    ldr x2, =len_err_dim
    b print_error

.global error_offset
error_offset:
    ldr x1, =msg_err_offset
    ldr x2, =len_err_offset
    b print_error

.global error_mmap
error_mmap:
    ldr x1, =msg_err_mmap
    ldr x2, =len_err_mmap
    b print_error

.global error_read_full
error_read_full:
    ldr x1, =msg_err_read_full
    ldr x2, =len_err_read_full
    b print_error

.global error_size
error_size:
    ldr x1, =msg_err_size
    ldr x2, =len_err_size
    b print_error

.global error_open_write
error_open_write:
    ldr x1, =msg_err_open_write
    ldr x2, =len_err_open_write
    b print_error

.global error_write
error_write:
    ldr x1, =msg_err_write
    ldr x2, =len_err_write
    b print_error


//inicio_bmp: lectura y validación del BMP completoo

.global inicio_bmp
inicio_bmp:

    stp x29, x30, [sp, #-48]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]

    //guardado de la ruta
    ldr x2, =ruta_bmp
    str x1, [x2]

    //validaion primer byte='/'
    ldrb w0, [x1]
    cmp w0, #47
    b.ne error_ruta

    //formula openat(AT_FDCWD, ruta, O_RDONLY, 0)
    mov x0, #-100
    mov x2, #0
    mov x3, #0
    mov x8, #56
    svc #0
    cmp x0, #0
    b.lt error_open
    mov x19, x0

    //formula read(fd, cabecera, 54)
    mov x0, x19
    ldr x1, =cabecera
    mov x2, #54
    mov x8, #63
    svc #0
    cmp x0, #54
    b.ne error_read

    //firma "BM"
    ldr x1, =cabecera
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

    // ancho>0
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

    //offset_pixeles>= 54
    ldr w0, [x1, #0x0A]
    cmp w0, #54
    b.lt error_offset
    ldr x2, =offset_pixeles
    str w0, [x2]

    //formula stride = 4 * floor((ancho*3 + 3) / 4)
    ldr w0, [x1, #0x12]
    mov w2, #3
    mul w0, w0, w2
    add w0, w0, #3
    lsr w0, w0, #2
    lsl w0, w0, #2
    ldr x2, =stride
    str w0, [x2]

    //formla matriz_size = stride * alto
    ldr w1, [x1, #0x16]
    mul w0, w0, w1
    ldr x2, =matriz_size
    str w0, [x2]

    //formula tam_archivo =offset_pixeles + matriz_size
    ldr x2, =offset_pixeles
    ldr w1, [x2]
    add w0, w0, w1
    ldr x2, =cabecera
    ldr w2, [x2, #0x02]
    cmp w0, w2
    b.ne error_size
    ldr x2, =tam_archivo
    str w0, [x2]

    mov w20, w0  

    //buffer estatico de 16 MiB en .bss
    ldr x21, =imagen_buf
    ldr x2, =buf_bmp
    str x21, [x2]

    mov x0, x19
    mov x1, #0
    mov x2, #0
    mov x8, #62
    svc #0

    //read full
    mov x0, x19
    mov x1, x21
    mov x2, x20
    mov x8, #63
    svc #0
    cmp x0, x20
    b.ne error_read_full

    //close
    mov x0, x19
    mov x8, #57
    svc #0

    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #48
    ret


//guardar_bmp: escritura del buffer de vuelta al archivo original

.global guardar_bmp
guardar_bmp:
    stp x29, x30, [sp, -48]!
    stp x19, x22, [sp, #16]
    mov x22, x0 //x22 = ruta salida 
    
    //formula openat(AT_FDCWD, ruta_bmp, O_WRONLY, 0)
    mov x0, -100
    mov x1, x22
    mov x2, #0x241 //O_WRONLY(1), O_CREAT(0x40), O_TRUNC(0x200)
    mov x3, #0644 //los permisos rw-r--r--
    mov x8, #56
    svc #0
    cmp x0, #0
    b.lt error_open_write
    mov x19, x0

    //write(fd, buf_bmp, tam_archivo)
    mov x0, x19
    ldr x1, =buf_bmp
    ldr x1, [x1]
    ldr x2, =tam_archivo
    ldr w2, [x2] //32 bits, zero-extnded
    mov x8, #64
    svc #0
    ldr x2, =tam_archivo
    ldr w2, [x2]           
    cmp x0, x2
    b.ne error_write

    mov x0, x19
    mov x8, #57
    svc #0

    ldp x19, x22, [sp, #16]
    ldp x29, x30, [sp], #48
    ret


//imprime string x1 (len x2) a stdout
.global write_str
write_str:
    mov x0, #1
    mov x8, #64
    svc #0
    ret

.global print_dec
print_dec:
    sub sp, sp, #32
    mov x9, sp
    add x9, x9, #30         //puntero al último byte del buffer
    mov w10, #10            // divisor
.Lpd_loop:
    udiv w2, w0, w10        // w2 = w0 / 10
    msub w3, w2, w10, w0    // w3 = w0 - w2*10 = residuo
    add w3, w3, #'0'        //a ASCII
    strb w3, [x9]
    sub x9, x9, #1
    mov w0, w2
    cbnz w0, .Lpd_loop
    add x9, x9, #1          //apuntar al primer dígito
    add x10, sp, #31
    sub x2, x10, x9         //longitud
    mov x1, x9
    mov x0, #1
    mov x8, #64
    svc #0
    add sp, sp, #32
    ret

//---------------------------------------------------------------------------------
//adiciones para Fase 6

.section .bss
.balign 8

.global msg_buf
msg_buf:
    .skip 4096

.global fname_buf
fname_buf:
    .skip 512

.global choice_buf
choice_buf:
    .skip 16

.section .text


//leer_linea: lee una linea de stdin al buffer x0
//retorna w0=longitud (sin el newline)
.global leer_linea
leer_linea:
    stp x29, x30, [sp, #-32]!
    stp x19, x20, [sp, #16]

    mov x19, x0 //buffer dest
    mov w20, w1 //maxlen

    mov x0, #0 //stdin
    mov x1, x19
    sub x2, x20, #1 //maxlen-1
    mov x8, #63              
    svc #0

    cmp x0, #0
    b.le .Lrl_vacio

    mov w20, w0 //bytes leidos
    mov w2, #0

.Lrl_scan:
    cmp w2, w20
    b.ge .Lrl_no_nl
    ldrb w3, [x19, x2]
    cmp w3, #10           
    b.eq .Lrl_nl
    add w2, w2, #1
    b .Lrl_scan

.Lrl_nl:
    mov w3, #0
    strb w3, [x19, x2]
    mov w0, w2
    b .Lrl_end

.Lrl_no_nl:
    mov w3, #0
    strb w3, [x19, x20]
    mov w0, w20
    b .Lrl_end

.Lrl_vacio:
    mov w3, #0
    strb w3, [x19]
    mov w0, #0

.Lrl_end:
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #32
    ret

