.section .data

str_ocultar:
    .asciz "ocultar"
    .balign 4
str_extraer:
    .asciz "extraer"
    .balign 4

msg_ok_ocultar:
    .ascii "Mensaje ocultado correcamente.\n"
    .set len_ok_ocultar, . - msg_ok_ocultar

msg_err_cap:
    .ascii "Error: el mensaje no cabe en la imagen\n"
    .set len_err_cap, . - msg_err_cap

msg_err_no_null:
    .ascii "Error: no se encontro byte nulo (mensaje invalido o >100 caracteres)\n"
    .set len_err_no_null, . - msg_err_no_null

msg_err_uso_f5:
    .ascii "Uso: ./fase5 ocultar <entrada.bmp> <salida.bmp> | ./fase5 extraer <entrada.bmp>\n"
    .set len_err_uso_f5, . - msg_err_uso_f5

msg_nl_f5:
    .ascii "\n"
    .set len_nl_f5, . - msg_nl_f5

//============================================================
.section .bss
.balign 8

msg_buf:
    .skip 4096

out_buf:
    .skip 128

//============================================================
.section .text
.global _start

_start:
    ldr x0, [sp]
    cmp x0, #3
    b.lt error_uso_f5

    ldr x20, [sp, #16] //argv[1] = operacion
    ldr x21, [sp, #24]  //argv[2] = entrada

    mov x0, x20
    ldr x1, =str_ocultar
    bl streq
    cbnz w0, .Lop_ocultar

    mov x0, x20
    ldr x1, =str_extraer
    bl streq
    cbnz w0, .Lop_extraer

    b error_uso_f5

.Lop_ocultar:
    ldr x0, [sp]
    cmp x0, #4
    b.lt error_uso_f5

    ldr x22, [sp, #32] //argv[3]=salida
    ldr x0, =ruta_salida
    str x22, [x0]

    mov x1, x21
    bl inicio_bmp

    bl leer_linea            
    bl ocultar_mensaje //usa w0= longitud

    ldr x0, =ruta_salida
    ldr x0, [x0]
    bl guardar_bmp

    ldr x1, =msg_ok_ocultar
    ldr x2, =len_ok_ocultar
    bl write_str

    mov x0, #0
    b exit

.Lop_extraer:
    mov x1, x21
    bl inicio_bmp

    bl extraer_mensaje

    mov x0, #0
    b exit


//streq: comparacion strings null-terminated

streq:
    ldrb w2, [x0]
    ldrb w3, [x1]
    cmp w2, w3
    b.ne .Lstreq_no
    cbz w2, .Lstreq_si
    add x0, x0, #1
    add x1, x1, #1
    b streq
.Lstreq_si:
    mov w0, #1
    ret
.Lstreq_no:
    mov w0, #0
    ret

//------------------------------------------------------------
//leer_linea: lectura de stdin hasta newline o EOF

leer_linea:
    stp x29, x30, [sp, #-16]!

    mov x0, #0  //stdin
    ldr x1, =msg_buf
    mov x2, #4095
    mov x8, #63  //read
    svc #0

    cmp x0, #0
    b.le .Lrl_vacio

    mov w19, w0  //bytes leidos
    ldr x1, =msg_buf
    mov w2, #0

.Lrl_scan:
    cmp w2, w19
    b.ge .Lrl_no_nl
    ldrb w3, [x1, x2]
    cmp w3, #10              
    b.eq .Lrl_nl
    add w2, w2, #1
    b .Lrl_scan

.Lrl_nl:
    mov w3, #0
    strb w3, [x1, x2]
    mov w0, w2
    b .Lrl_ret

.Lrl_no_nl:
    mov w3, #0
    strb w3, [x1, x19]
    mov w0, w19
    b .Lrl_ret

.Lrl_vacio:
    ldr x1, =msg_buf
    mov w3, #0
    strb w3, [x1]
    mov w0, #0

.Lrl_ret:
    ldp x29, x30, [sp], #16
    ret


//ocultar_mensaje: w0=longiud del mensaje

ocultar_mensaje:
    stp x29, x30, [sp, #-96]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]
    stp x25, x26, [sp, #64]
    stp x27, x28, [sp, #80]

    mov w19, w0 //longitud

    //formula capacidad: (len+1)*8 <= ancho*alto*3
    add w0, w19, #1
    lsl w0, w0, #3 //bits necearios

    ldr x1, =ancho
    ldr w1, [x1]
    ldr x2, =alto
    ldr w2, [x2]
    mul w1, w1, w2
    mov w3, #3
    mul w1, w1, w3 //bytes de color disponibles

    cmp w0, w1
    b.gt error_cap_f5

    // formula total_bits = (len+1)*8
    mov w20, w0

    //ancho*3
    ldr x1, =ancho
    ldr w21, [x1]
    mov w2, #3
    mul w21, w21, w2

    //stride
    ldr x1, =stride
    ldr w24, [x1]

    //alto
    ldr x1, =alto
    ldr w27, [x1]

    //formula base de pixeles=buf_bmp + offset_pixeles
    ldr x1, =offset_pixeles
    ldr w2, [x1]
    ldr x1, =buf_bmp
    ldr x22, [x1]
    add x22, x22, x2

    mov w25, #0 //fila
    mov w26, #0               

.Loc_fila:
    cmp w25, w27
    b.ge .Loc_fin
    mov w0, w25
    mul w0, w0, w24
    add x28, x22, w0, uxtw  //rowptr
    mov w2, #0 //col byte
.Loc_col:
    cmp w2, w21
    b.ge .Loc_next_fila
    cmp w26, w20
    b.ge .Loc_fin

    lsr w3, w26, #3           
    and w4, w26, #7         
    ldr x5, =msg_buf
    ldrb w6, [x5, x3] //caracter actual
    lsr w6, w6, w4
    and w6, w6, #1 //bit del mensaje

    ldrb w7, [x28, x2]
    and w7, w7, #0xFE
    orr w7, w7, w6
    strb w7, [x28, x2]

    add w26, w26, #1
    add w2, w2, #1
    b .Loc_col

.Loc_next_fila:
    add w25, w25, #1
    b .Loc_fila

.Loc_fin:
    ldp x27, x28, [sp, #80]
    ldp x25, x26, [sp, #64]
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #96
    ret


//extraer_mensaje

extraer_mensaje:
    stp x29, x30, [sp, #-96]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]
    stp x25, x26, [sp, #64]
    stp x27, x28, [sp, #80]

    ldr x1, =ancho
    ldr w20, [x1]
    mov w2, #3
    mul w20, w20, w2 //ancho*3

    ldr x1, =stride
    ldr w21, [x1]

    ldr x1, =alto
    ldr w23, [x1]

    ldr x1, =offset_pixeles
    ldr w2, [x1]
    ldr x1, =buf_bmp
    ldr x22, [x1]
    add x22, x22, x2

    mov w19, #0 //out_count
    mov w26, #0  //char reconstruido
    mov w27, #0 //bit_index
    mov w24, #0  //la fila

.Lex_fila:
    cmp w24, w23
    b.ge .Lex_no_null
    mov w0, w24
    mul w0, w0, w21
    add x28, x22, w0, uxtw    

    mov w25, #0
.Lex_col:
    cmp w25, w20
    b.ge .Lex_next_fila

    ldrb w0, [x28, x25]
    and w0, w0, #1
    lsl w0, w0, w27
    orr w26, w26, w0

    add w27, w27, #1
    cmp w27, #8
    b.lt .Lex_next_byte

    //caracter completo
    cbz w26, .Lex_found

    cmp w19, #100
    b.ge .Lex_max_error

    ldr x1, =out_buf
    strb w26, [x1, x19]
    add w19, w19, #1

    mov w26, #0
    mov w27, #0

.Lex_next_byte:
    add w25, w25, #1
    b .Lex_col

.Lex_next_fila:
    add w24, w24, #1
    b .Lex_fila

.Lex_found:
    ldr x1, =out_buf
    mov w2, #0
    strb w2, [x1, x19]

    mov x2, x19
    bl write_str

    ldr x1, =msg_nl_f5
    ldr x2, =len_nl_f5
    bl write_str
    ldp x27, x28, [sp, #80]
    ldp x25, x26, [sp, #64]
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #96
    ret

.Lex_no_null:
.Lex_max_error:
    ldr x1, =msg_err_no_null
    ldr x2, =len_err_no_null
    b print_error

//------------------------------------------------------------
error_uso_f5:
    ldr x1, =msg_err_uso_f5
    ldr x2, =len_err_uso_f5
    b print_error

error_cap_f5:
    ldr x1, =msg_err_cap
    ldr x2, =len_err_cap
    b print_error