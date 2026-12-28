
//esteganografia.s-Ocultar y extraer mensaje LSB

.section .data

msg_err_cap:
    .ascii "Error: el mensaje no cabe en la imagen\n"
    .set len_err_cap, . - msg_err_cap

msg_err_no_null:
    .ascii "Error: no se encotro byte nulo (mensaje invalido o >100 caracteres)\n"
    .set len_err_no_null, . - msg_err_no_null

msg_nl_est:
    .ascii "\n"
    .set len_nl_est, . - msg_nl_est

.section .bss
.balign 8

out_buf:
    .skip 128

.section .text

//ocultar_mensaje
.global ocultar_mensaje
ocultar_mensaje:
    stp x29, x30, [sp, #-96]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]
    stp x25, x26, [sp, #64]
    stp x27, x28, [sp, #80]

    mov w19, w0

    add w0, w19, #1
    lsl w0, w0, #3

    ldr x1, =ancho
    ldr w1, [x1]
    ldr x2, =alto
    ldr w2, [x2]
    mul w1, w1, w2
    mov w3, #3
    mul w1, w1, w3

    cmp w0, w1
    b.gt .Loc_error

    mov w20, w0

    ldr x1, =ancho
    ldr w21, [x1]
    mov w2, #3
    mul w21, w21, w2

    ldr x1, =stride
    ldr w24, [x1]

    ldr x1, =alto
    ldr w27, [x1]

    ldr x1, =offset_pixeles
    ldr w2, [x1]
    ldr x1, =buf_bmp
    ldr x22, [x1]
    add x22, x22, x2

    mov w25, #0
    mov w26, #0

.Loc_fila:
    cmp w25, w27
    b.ge .Loc_ok
    mov w0, w25
    mul w0, w0, w24
    add x28, x22, w0, uxtw
    mov w2, #0
.Loc_col:
    cmp w2, w21
    b.ge .Loc_next
    cmp w26, w20
    b.ge .Loc_ok

    lsr w3, w26, #3
    and w4, w26, #7
    ldr x5, =msg_buf
    ldrb w6, [x5, x3]
    lsr w6, w6, w4
    and w6, w6, #1

    ldrb w7, [x28, x2]
    and w7, w7, #0xFE
    orr w7, w7, w6
    strb w7, [x28, x2]

    add w26, w26, #1
    add w2, w2, #1
    b .Loc_col

.Loc_next:
    add w25, w25, #1
    b .Loc_fila

.Loc_ok:
    mov w0, #0
    b .Loc_end

.Loc_error:
    ldr x1, =msg_err_cap
    ldr x2, =len_err_cap
    bl write_str
    mov w0, #1

.Loc_end:
    ldp x27, x28, [sp, #80]
    ldp x25, x26, [sp, #64]
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #96
    ret


//extraer_mensaje
//Retorna w0 = 0 exito, 1 error
.global extraer_mensaje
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
    mul w20, w20, w2

    ldr x1, =stride
    ldr w21, [x1]

    ldr x1, =alto
    ldr w23, [x1]

    ldr x1, =offset_pixeles
    ldr w2, [x1]
    ldr x1, =buf_bmp
    ldr x22, [x1]
    add x22, x22, x2

    mov w19, #0
    mov w26, #0
    mov w27, #0
    mov w24, #0

.Lex_fila:
    cmp w24, w23
    b.ge .Lex_error
    mov w0, w24
    mul w0, w0, w21
    add x28, x22, w0, uxtw
    mov w25, #0
.Lex_col:
    cmp w25, w20
    b.ge .Lex_next

    ldrb w0, [x28, x25]
    and w0, w0, #1
    lsl w0, w0, w27
    orr w26, w26, w0

    add w27, w27, #1
    cmp w27, #8
    b.lt .Lex_next_b

    cbz w26, .Lex_found
    cmp w19, #100
    b.ge .Lex_error

    ldr x1, =out_buf
    strb w26, [x1, x19]
    add w19, w19, #1
    mov w26, #0
    mov w27, #0

.Lex_next_b:
    add w25, w25, #1
    b .Lex_col

.Lex_next:
    add w24, w24, #1
    b .Lex_fila

.Lex_found:
    ldr x1, =out_buf
    mov w2, #0
    strb w2, [x1, x19]

    mov x1, x1
    mov x2, x19
    bl write_str

    ldr x1, =msg_nl_est
    ldr x2, =len_nl_est
    bl write_str

    mov w0, #0
    b .Lex_end

.Lex_error:
    ldr x1, =msg_err_no_null
    ldr x2, =len_err_no_null
    bl write_str
    mov w0, #1

.Lex_end:
    ldp x27, x28, [sp, #80]
    ldp x25, x26, [sp, #64]
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #96
    ret
