.section .data

msg_ok:
    .ascii "Fase 3 completada, fdiltro negativo aplicado.\n"
    .set len_ok, . - msg_ok

.section .text
.global _start

_start:
    //verificacion argc o como se escriba xddd
    ldr x0, [sp]
    cmp x0, #3 // argc>=3(programa + entrada + salida)
    b.lt error_uso

    //guardado ruta de salida en .bss
    ldr x2, [sp, #24] //argv[2]= salida
    ldr x3, =ruta_salida
    str x2, [x3]

    //ruta de entrada en x1 
    ldr x1, [sp, #16]  

    //lectura y validacion BMP completo
    bl inicio_bmp

    //aplicacion filtro negativo
    ldr x1, =alto
    ldr w2, [x1] //w2=alto

    ldr x1, =stride
    ldr w3, [x1] //w3=stride

    ldr x1, =ancho
    ldr w4, [x1] //w4=ancho
    mov w5, #3
    mul w4, w4, w5 //w4=ancho*3

    ldr x1, =offset_pixeles
    ldr w5, [x1]          

    ldr x1, =buf_bmp
    ldr x1, [x1]  //x1=buffer
    add x6, x1, x5  //x6=inicio pixeles

    mov w7, #0 //fila actual

fila_loop:
    cmp w7, w2
    b.ge fin_filtro

    mov w8, w7
    mul w8, w8, w3
    add x8, x6, x8 //x8 =inicio fila actual
    mov w9, #0

pixel_loop:
    cmp w9, w4
    b.ge next_fila
    ldrb w10, [x8, x9]
    eor w10, w10, #0xFF
    strb w10, [x8, x9]
    add w9, w9, #1
    b pixel_loop

next_fila:
    add w7, w7, #1
    b fila_loop

fin_filtro:
    //Guardado en archivo de salida
    ldr x0, =ruta_salida
    ldr x0, [x0]
    bl guardar_bmp

    //exito
    ldr x1, =msg_ok
    ldr x2, =len_ok
    mov x0, #1
    mov x8, #64
    svc #0

    mov x0, #0
    b exit
