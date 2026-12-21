.section .data
msg_uso:
    .ascii "Uso: ./fase1 /ruta/absoluta/imagen.bmp\n"
    .set len_uso, . - msg_uso

msg_err_ruta:
    .ascii "Error: la ruta debe ser absoluta y empezar con '/'\n"
    .set len_err_ruta, . - msg_err_ruta

msg_err_open:
    .ascii "Error: no se pudo abrir el archivo\n"
    .set len_err_open, . - msg_err_open

msg_err_read:
    .ascii "Error: no se pudieon leer los 54 bytes de cabecera\n"
    .set len_err_read, . - msg_err_read

msg_err_firma:
    .ascii "Error: la firma no es 'BM'\n"
    .set len_err_firma, . - msg_err_firma

msg_err_bpp:
    .ascii "Error: el BMP no es de 24 bits por pixel\n"
    .set len_err_bpp, . - msg_err_bpp

msg_err_comp:
    .ascii "Error: el BMP esta comprimido; se requiere compresion 0\n"
    .set len_err_comp, . - msg_err_comp

msg_err_dim:
    .ascii "Error: ancho o alto invalido (deben ser mayores que 0)\n"
    .set len_err_dim, . - msg_err_dim

msg_ok:
    .ascii "Cabecera BMP 24 bits valida. Fase 1 completada.\n"
    .set len_ok, . - msg_ok

.section .bss
.align 4

//bufer de 54 bytes para la cabecra completa
cabecera:
    .skip 54

//variables calculadas
stride:
    .skip 4

matriz_size:
    .skip 4

.section .text
.global _start

_start:
    ldr x0, [sp]  // argc
    cmp x0, #2
    b.lt error_uso  // si argc < 2, error de uso o eso creo xd

    ldr x1, [sp, #16] //x1 = argv[1] = ruta del BMP

    //validacion de que la ruta empiece con "/"
    ldrb w0, [x1]
    cmp w0, #47  
    b.ne error_ruta

    //fromula openat(AT_FDCWD, ruta, O_RDONLY, 0)
    mov x0, #-100          
    //x1 ya tiene la ruta
    mov x2, #0 //O_RDONLY =0
    mov x3, #0  //modo, ignorado
    mov x8, #56  
    svc #0

    cmp x0, #0
    b.lt error_open //si retorna negativo, error de openn

    mov x19, x0  

    //formla read(fd, cabecera, 54)
    mov x0, x19
    ldr x1, =cabecera
    mov x2, #54
    mov x8, #63  //syscall read
    svc #0

    cmp x0, #54
    b.ne error_read //si no leyó exactamente 54 bytes

    //close(fd)
    mov x0, x19
    mov x8, #57         
    svc #0

//VALIDACION DE LA CABECERA BMP 24 BITS

    ldr x1, =cabecera //x1 =base de la cabecera

    //Firma en offset 0x00 "BM"
    ldrh w0, [x1, #0x00]
    mov w2, #0x4D42
    cmp w0, w2
    b.ne error_firma

    //Bits por pixel en ofset 0x1C: 24
    ldrh w0, [x1, #0x1C]
    cmp w0, #24
    b.ne error_bpp

    //Compresion en offset 0x1E: 0
    ldr w0, [x1, #0x1E]
    cmp w0, #0
    b.ne error_comp

    //Ancho en offset 0x12:> 0
    ldr w0, [x1, #0x12]
    cmp w0, #0
    b.le error_dim

    //Alto en offset 0x16: > 0
    ldr w0, [x1, #0x16]
    cmp w0, #0
    b.le error_dim


//CALCULO STRIDE Y TAMAÑO MATRIZ

    //formuila stride = 4 * floor((ancho*3 + 3) / 4)
    ldr w0, [x1, #0x12] //w0 = ancho
    mov w2, #3
    mul w0, w0, w2 // w0 = ancho * 3
    add w0, w0, #3 //w0 = ancho*3 + 3
    lsr w0, w0, #2  // dividir entre 4
    lsl w0, w0, #2 //multiplicar por 4 = stride

    ldr x2, =stride
    str w0, [x2]             

    ldr w1, [x1, #0x16] // w1 = alto
    mul w0, w0, w1  // w0 = stride * alto

    ldr x2, =matriz_size
    str w0, [x2] //guardado tamaño matriz

    b print_ok


//RUTINAS DE ERROR Y SALIDA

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

print_error:
    mov x0, #1                
    mov x8, #64               
    svc #0
    mov x0, #1               
    b exit

print_ok:
    ldr x1, =msg_ok
    ldr x2, =len_ok
    mov x0, #1
    mov x8, #64
    svc #0
    mov x0, #0               

exit:
    mov x8, #93 //syscall exit
    svc #0