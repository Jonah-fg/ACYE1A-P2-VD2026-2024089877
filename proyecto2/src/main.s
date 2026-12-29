.section .bss
.balign 8

inpath_buf:
    .skip 512

.section .data

prompt_ruta:
    .ascii "Ingrese la ruta absoluta del archivo BMP: "
    .set len_prompt_ruta, . - prompt_ruta

prompt_salida:
    .ascii "Ingrese el nombre del archivo de salida: "
    .set len_prompt_salida, . - prompt_salida

prompt_mensaje:
    .ascii "Ingrese el mensaje a ocultar: "
    .set len_prompt_mensaje, . - prompt_mensaje

msg_menu:
    .ascii "\n===================MENU====================\n"
    .ascii "1. Aplicar filtro sepia\n"
    .ascii "2. Aplicar escala de grises\n"
    .ascii "3. Aplicar negativo fotografico\n"
    .ascii "4. Ocultar mensaje en la imagen\n"
    .ascii "5. Extraer mensaje de la imagen\n"
    .ascii "6. Salir\n"
    .ascii "=============================================\n"
    .ascii "Seleccione una opcion: "
    .set len_menu, . - msg_menu

msg_err_op:
    .ascii "Opcion invaida\n"
    .set len_err_op, . - msg_err_op

msg_ok_sepia:
    .ascii "Archivo sepia guardado.\n"
    .set len_ok_sepia, . - msg_ok_sepia

msg_ok_gris:
    .ascii "Archivo escala de grises guadado.\n"
    .set len_ok_gris, . - msg_ok_gris

msg_ok_neg:
    .ascii "Archivo negativo gurdado.\n"
    .set len_ok_neg, . - msg_ok_neg

msg_ok_ocultar:
    .ascii "Mensaje ocultado y archivo guardado.\n"
    .set len_ok_ocultar, . - msg_ok_ocultar

msg_ok_salir:
    .ascii "Saliendo...\n"
    .set len_ok_salir, . - msg_ok_salir

.section .text
.global _start

_start:
    ldr x1, =prompt_ruta
    ldr x2, =len_prompt_ruta
    bl write_str

    ldr x0, =inpath_buf
    mov x1, #512
    bl leer_linea

    ldr x1, =inpath_buf
    bl inicio_bmp

.Lmenu:
    ldr x1, =msg_menu
    ldr x2, =len_menu
    bl write_str

    ldr x0, =choice_buf
    mov x1, #16
    bl leer_linea

    ldr x1, =choice_buf
    ldrb w0, [x1]

    cmp w0, #'1'
    b.eq .Lopt_sepia
    cmp w0, #'2'
    b.eq .Lopt_gris
    cmp w0, #'3'
    b.eq .Lopt_neg
    cmp w0, #'4'
    b.eq .Lopt_ocultar
    cmp w0, #'5'
    b.eq .Lopt_extraer
    cmp w0, #'6'
    b.eq .Lopt_salir

    ldr x1, =msg_err_op
    ldr x2, =len_err_op
    bl write_str
    b .Lmenu

.Lopt_sepia:
    ldr x1, =prompt_salida
    ldr x2, =len_prompt_salida
    bl write_str
    ldr x0, =fname_buf
    mov x1, #512
    bl leer_linea

    ldr x0, =ruta_salida
    ldr x1, =fname_buf
    str x1, [x0]

    ldr x1, =ruta_bmp
    ldr x1, [x1]
    bl inicio_bmp

    bl filtro_sepia

    ldr x0, =ruta_salida
    ldr x0, [x0]
    bl guardar_bmp

    ldr x1, =msg_ok_sepia
    ldr x2, =len_ok_sepia
    bl write_str
    b .Lmenu

.Lopt_gris:
    ldr x1, =prompt_salida
    ldr x2, =len_prompt_salida
    bl write_str
    ldr x0, =fname_buf
    mov x1, #512
    bl leer_linea

    ldr x0, =ruta_salida
    ldr x1, =fname_buf
    str x1, [x0]

    //recargar original
    ldr x1, =ruta_bmp
    ldr x1, [x1]
    bl inicio_bmp

    bl filtro_gris

    ldr x0, =ruta_salida
    ldr x0, [x0]
    bl guardar_bmp

    ldr x1, =msg_ok_gris
    ldr x2, =len_ok_gris
    bl write_str
    b .Lmenu

.Lopt_neg:
    ldr x1, =prompt_salida
    ldr x2, =len_prompt_salida
    bl write_str
    ldr x0, =fname_buf
    mov x1, #512
    bl leer_linea

    ldr x0, =ruta_salida
    ldr x1, =fname_buf
    str x1, [x0]

    //recargar original
    ldr x1, =ruta_bmp
    ldr x1, [x1]
    bl inicio_bmp

    bl filtro_negativo

    ldr x0, =ruta_salida
    ldr x0, [x0]
    bl guardar_bmp

    ldr x1, =msg_ok_neg
    ldr x2, =len_ok_neg
    bl write_str
    b .Lmenu

.Lopt_ocultar:
    ldr x1, =prompt_mensaje
    ldr x2, =len_prompt_mensaje
    bl write_str

    ldr x0, =msg_buf
    mov x1, #4096
    bl leer_linea
    mov w19, w0

    ldr x1, =prompt_salida
    ldr x2, =len_prompt_salida
    bl write_str
    ldr x0, =fname_buf
    mov x1, #512
    bl leer_linea

    ldr x0, =ruta_salida
    ldr x1, =fname_buf
    str x1, [x0]

    mov w0, w19
    bl ocultar_mensaje
    cbnz w0, .Lmenu

    ldr x0, =ruta_salida
    ldr x0, [x0]
    bl guardar_bmp

    ldr x1, =msg_ok_ocultar
    ldr x2, =len_ok_ocultar
    bl write_str
    b .Lmenu

.Lopt_extraer:
    bl extraer_mensaje
    b .Lmenu

.Lopt_salir:
    ldr x1, =msg_ok_salir
    ldr x2, =len_ok_salir
    bl write_str
    mov x0, #0
    b exit