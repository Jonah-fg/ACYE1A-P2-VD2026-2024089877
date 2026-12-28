// ============================================================
// filtros.s - Filtros sepia, gris y negativo
// Usado por main.s (no tiene _start)
// ============================================================

.section .data

msg_pixel0_hdr:
    .ascii "\n===== PIXEL 0 (primeros 24 bits) =====\n"
    .set len_pixel0_hdr, . - msg_pixel0_hdr

msg_orig_r:
    .ascii "Original R = "
    .set len_orig_r, . - msg_orig_r

msg_orig_g:
    .ascii "Original G = "
    .set len_orig_g, . - msg_orig_g

msg_orig_b:
    .ascii "Original B = "
    .set len_orig_b, . - msg_orig_b

msg_canal_r:
    .ascii "Canal R' (K1=402, K2=787, K3=194):\n"
    .set len_canal_r, . - msg_canal_r

msg_canal_g:
    .ascii "Canal G' (K1=357, K2=702, K3=172):\n"
    .set len_canal_g, . - msg_canal_g

msg_canal_b:
    .ascii "Canal B' (K1=279, K2=547, K3=134):\n"
    .set len_canal_b, . - msg_canal_b

msg_s_val:
    .ascii "  S = K1*R + K2*G + K3*B = "
    .set len_s_val, . - msg_s_val

msg_s_redondeo:
    .ascii "  S + 512 = "
    .set len_s_redondeo, . - msg_s_redondeo

msg_c_val:
    .ascii "  C = (S + 512) >> 10 = "
    .set len_c_val, . - msg_c_val

msg_saturado:
    .ascii "  Valor saturado = "
    .set len_saturado, . - msg_saturado

msg_res_r:
    .ascii "Resultado R' = "
    .set len_res_r, . - msg_res_r

msg_res_g:
    .ascii "Resultado G' = "
    .set len_res_g, . - msg_res_g

msg_res_b:
    .ascii "Resultado B' = "
    .set len_res_b, . - msg_res_b

msg_nl_f:
    .ascii "\n"
    .set len_nl_f, . - msg_nl_f

msg_gris_canal:
    .ascii "Canal Y (K1=306, K2=601, K3=117):\n"
    .set len_gris_canal, . - msg_gris_canal

msg_gris_res:
    .ascii "Resultado R'=G'=B' = "
    .set len_gris_res, . - msg_gris_res

.section .bss
.balign 8

orig_b:
    .skip 4
orig_g:
    .skip 4
orig_r:
    .skip 4

.section .text

//------------------------------------------------------------
sepia_aplicar:
    mov w10, w0
    mov w11, w1
    mov w12, w2

    mov w13, #402
    mul w13, w13, w12
    mov w14, #787
    mul w14, w14, w11
    add w13, w13, w14
    mov w14, #194
    mul w14, w14, w10
    add w13, w13, w14
    add w13, w13, #512
    lsr w13, w13, #10
    mov w14, #255
    cmp w13, w14
    csel w13, w13, w14, ls

    mov w14, #357
    mul w14, w14, w12
    mov w15, #702
    mul w15, w15, w11
    add w14, w14, w15
    mov w15, #172
    mul w15, w15, w10
    add w14, w14, w15
    add w14, w14, #512
    lsr w14, w14, #10
    mov w15, #255
    cmp w14, w15
    csel w14, w14, w15, ls

    mov w15, #279
    mul w15, w15, w12
    mov w16, #547
    mul w16, w16, w11
    add w15, w15, w16
    mov w16, #134
    mul w16, w16, w10
    add w15, w15, w16
    add w15, w15, #512
    lsr w15, w15, #10
    mov w16, #255
    cmp w15, w16
    csel w15, w15, w16, ls

    mov w0, w15
    mov w1, w14
    mov w2, w13
    ret

//--------------------------------------------------------------
gris_aplicar:
    mov w10, w2
    mov w11, w1
    mov w12, w0

    mov w13, #306
    mul w13, w13, w10
    mov w14, #601
    mul w14, w14, w11
    add w13, w13, w14
    mov w14, #117
    mul w14, w14, w12
    add w13, w13, w14
    add w13, w13, #512
    lsr w13, w13, #10
    mov w14, #255
    cmp w13, w14
    csel w13, w13, w14, ls

    mov w0, w13
    mov w1, w13
    mov w2, w13
    ret

// -------------------------------------------------------------------------------
.global filtro_sepia
filtro_sepia:
    stp x29, x30, [sp, #-64]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]

    ldr x1, =alto
    ldr w19, [x1]
    ldr x1, =stride
    ldr w20, [x1]
    ldr x1, =ancho
    ldr w21, [x1]
    mov w2, #3
    mul w21, w21, w2

    ldr x1, =offset_pixeles
    ldr w2, [x1]
    ldr x1, =buf_bmp
    ldr x22, [x1]
    add x22, x22, x2

    ldrb w0, [x22]
    ldrb w1, [x22, #1]
    ldrb w2, [x22, #2]
    ldr x3, =orig_b
    str w0, [x3]
    ldr x3, =orig_g
    str w1, [x3]
    ldr x3, =orig_r
    str w2, [x3]

    mov w24, #0
.Lsep_fila:
    cmp w24, w19
    b.ge .Lsep_fin
    mov w0, w24
    mul w0, w0, w20
    add x23, x22, w0, uxtw
    mov w25, #0
.Lsep_col:
    cmp w25, w21
    b.ge .Lsep_next
    ldrb w0, [x23]
    ldrb w1, [x23, #1]
    ldrb w2, [x23, #2]
    bl sepia_aplicar
    strb w0, [x23]
    strb w1, [x23, #1]
    strb w2, [x23, #2]
    add x23, x23, #3
    add w25, w25, #3
    b .Lsep_col
.Lsep_next:
    add w24, w24, #1
    b .Lsep_fila
.Lsep_fin:
    bl sepia_print
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #64
    ret

// ----------------------------------------------------------------------------------------------
sepia_print:
    stp x29, x30, [sp, #-96]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]
    stp x25, x26, [sp, #64]
    stp x27, x28, [sp, #80]

    ldr x1, =orig_b
    ldr w19, [x1]
    ldr x1, =orig_g
    ldr w20, [x1]
    ldr x1, =orig_r
    ldr w21, [x1]

    ldr x1, =msg_pixel0_hdr
    ldr x2, =len_pixel0_hdr
    bl write_str

    ldr x1, =msg_orig_r
    ldr x2, =len_orig_r
    bl write_str
    mov w0, w21
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_orig_g
    ldr x2, =len_orig_g
    bl write_str
    mov w0, w20
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_orig_b
    ldr x2, =len_orig_b
    bl write_str
    mov w0, w19
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    // R'
    ldr x1, =msg_canal_r
    ldr x2, =len_canal_r
    bl write_str

    mov w22, #402
    mul w22, w22, w21
    mov w23, #787
    mul w23, w23, w20
    add w22, w22, w23
    mov w23, #194
    mul w23, w23, w19
    add w22, w22, w23

    ldr x1, =msg_s_val
    ldr x2, =len_s_val
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    add w22, w22, #512
    ldr x1, =msg_s_redondeo
    ldr x2, =len_s_redondeo
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    lsr w22, w22, #10
    ldr x1, =msg_c_val
    ldr x2, =len_c_val
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    mov w23, #255
    cmp w22, w23
    csel w22, w22, w23, ls
    ldr x1, =msg_saturado
    ldr x2, =len_saturado
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_res_r
    ldr x2, =len_res_r
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str
    mov w24, w22

    // G'
    ldr x1, =msg_canal_g
    ldr x2, =len_canal_g
    bl write_str

    mov w22, #357
    mul w22, w22, w21
    mov w23, #702
    mul w23, w23, w20
    add w22, w22, w23
    mov w23, #172
    mul w23, w23, w19
    add w22, w22, w23

    ldr x1, =msg_s_val
    ldr x2, =len_s_val
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    add w22, w22, #512
    ldr x1, =msg_s_redondeo
    ldr x2, =len_s_redondeo
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    lsr w22, w22, #10
    ldr x1, =msg_c_val
    ldr x2, =len_c_val
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    mov w23, #255
    cmp w22, w23
    csel w22, w22, w23, ls
    ldr x1, =msg_saturado
    ldr x2, =len_saturado
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_res_g
    ldr x2, =len_res_g
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str
    mov w25, w22

    // B'
    ldr x1, =msg_canal_b
    ldr x2, =len_canal_b
    bl write_str

    mov w22, #279
    mul w22, w22, w21
    mov w23, #547
    mul w23, w23, w20
    add w22, w22, w23
    mov w23, #134
    mul w23, w23, w19
    add w22, w22, w23

    ldr x1, =msg_s_val
    ldr x2, =len_s_val
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    add w22, w22, #512
    ldr x1, =msg_s_redondeo
    ldr x2, =len_s_redondeo
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    lsr w22, w22, #10
    ldr x1, =msg_c_val
    ldr x2, =len_c_val
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    mov w23, #255
    cmp w22, w23
    csel w22, w22, w23, ls
    ldr x1, =msg_saturado
    ldr x2, =len_saturado
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_res_b
    ldr x2, =len_res_b
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldp x27, x28, [sp, #80]
    ldp x25, x26, [sp, #64]
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #96
    ret

// ------------------------------------------------------------------------
.global filtro_gris
filtro_gris:
    stp x29, x30, [sp, #-64]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]
    stp x23, x24, [sp, #48]

    ldr x1, =alto
    ldr w19, [x1]
    ldr x1, =stride
    ldr w20, [x1]
    ldr x1, =ancho
    ldr w21, [x1]
    mov w2, #3
    mul w21, w21, w2

    ldr x1, =offset_pixeles
    ldr w2, [x1]
    ldr x1, =buf_bmp
    ldr x22, [x1]
    add x22, x22, x2

    ldrb w0, [x22]
    ldrb w1, [x22, #1]
    ldrb w2, [x22, #2]
    ldr x3, =orig_b
    str w0, [x3]
    ldr x3, =orig_g
    str w1, [x3]
    ldr x3, =orig_r
    str w2, [x3]

    mov w24, #0
.Lgris_fila:
    cmp w24, w19
    b.ge .Lgris_fin
    mov w0, w24
    mul w0, w0, w20
    add x23, x22, w0, uxtw
    mov w25, #0
.Lgris_col:
    cmp w25, w21
    b.ge .Lgris_next
    ldrb w0, [x23]
    ldrb w1, [x23, #1]
    ldrb w2, [x23, #2]
    bl gris_aplicar
    strb w0, [x23]
    strb w1, [x23, #1]
    strb w2, [x23, #2]
    add x23, x23, #3
    add w25, w25, #3
    b .Lgris_col
.Lgris_next:
    add w24, w24, #1
    b .Lgris_fila
.Lgris_fin:
    bl gris_print
    ldp x23, x24, [sp, #48]
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #64
    ret

// --------------------------------------------------------------------------------------
gris_print:
    stp x29, x30, [sp, #-48]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]

    ldr x1, =orig_b
    ldr w19, [x1]
    ldr x1, =orig_g
    ldr w20, [x1]
    ldr x1, =orig_r
    ldr w21, [x1]

    ldr x1, =msg_pixel0_hdr
    ldr x2, =len_pixel0_hdr
    bl write_str

    ldr x1, =msg_orig_r
    ldr x2, =len_orig_r
    bl write_str
    mov w0, w21
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_orig_g
    ldr x2, =len_orig_g
    bl write_str
    mov w0, w20
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_orig_b
    ldr x2, =len_orig_b
    bl write_str
    mov w0, w19
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_gris_canal
    ldr x2, =len_gris_canal
    bl write_str

    mov w22, #306
    mul w22, w22, w21
    mov w23, #601
    mul w23, w23, w20
    add w22, w22, w23
    mov w23, #117
    mul w23, w23, w19
    add w22, w22, w23

    ldr x1, =msg_s_val
    ldr x2, =len_s_val
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    add w22, w22, #512
    ldr x1, =msg_s_redondeo
    ldr x2, =len_s_redondeo
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    lsr w22, w22, #10
    ldr x1, =msg_c_val
    ldr x2, =len_c_val
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    mov w23, #255
    cmp w22, w23
    csel w22, w22, w23, ls
    ldr x1, =msg_saturado
    ldr x2, =len_saturado
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldr x1, =msg_gris_res
    ldr x2, =len_gris_res
    bl write_str
    mov w0, w22
    bl print_dec
    ldr x1, =msg_nl_f
    ldr x2, =len_nl_f
    bl write_str

    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #48
    ret

// -----------------------------------------------------------------
.global filtro_negativo
filtro_negativo:
    stp x29, x30, [sp, #-48]!
    stp x19, x20, [sp, #16]
    stp x21, x22, [sp, #32]

    ldr x1, =alto
    ldr w19, [x1]
    ldr x1, =stride
    ldr w20, [x1]
    ldr x1, =ancho
    ldr w21, [x1]
    mov w2, #3
    mul w21, w21, w2

    ldr x1, =offset_pixeles
    ldr w2, [x1]
    ldr x1, =buf_bmp
    ldr x22, [x1]
    add x22, x22, x2

    mov w24, #0
.Lneg_fila:
    cmp w24, w19
    b.ge .Lneg_fin
    mov w0, w24
    mul w0, w0, w20
    add x23, x22, w0, uxtw
    mov w25, #0
.Lneg_col:
    cmp w25, w21
    b.ge .Lneg_next
    ldrb w0, [x23]
    ldrb w1, [x23, #1]
    ldrb w2, [x23, #2]
    eor w0, w0, #0xFF
    eor w1, w1, #0xFF
    eor w2, w2, #0xFF
    strb w0, [x23]
    strb w1, [x23, #1]
    strb w2, [x23, #2]
    add x23, x23, #3
    add w25, w25, #3
    b .Lneg_col
.Lneg_next:
    add w24, w24, #1
    b .Lneg_fila
.Lneg_fin:
    ldp x21, x22, [sp, #32]
    ldp x19, x20, [sp, #16]
    ldp x29, x30, [sp], #48
    ret
    