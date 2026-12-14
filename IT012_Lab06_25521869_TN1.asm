.data
prompt: .asciiz "Nhap chi so: "
err: .asciiz "Chi so khong hop le\n"
msg: .asciiz "Muc "
dash: .asciiz " - "
nl: .asciiz "\n"
n1: .asciiz "Tot"
n2: .asciiz "Trung binh"
n3: .asciiz "Kem"
n4: .asciiz "Xau"
n5: .asciiz "Rat xau"
n6: .asciiz "Nguy hai"
.align 2
names: .word n1, n2, n3, n4, n5, n6
.text
.globl main
main:
input:
    li $v0, 4
    la $a0, prompt
    syscall
    li $v0, 5
    syscall
    add $s0, $v0, $zero
    # neu $s0<0 hoac $s0>500 thi in err-> quay lai input
    slt $t0, $s0, $zero
    bne $t0, $zero, bad
    slti $t0, $s0, 501
    bne $t0, $zero, ok
bad:
    li $v0, 4
    la $a0, err
    syscall
    j input
ok:
    add $a0, $s0, $zero
    jal aqi_level
    add $s1, $v0, $zero    # $s1 = muc (1-6)
    li $v0, 4
    la $a0, msg
    syscall
    li $v0, 1
    add $a0, $s1, $zero
    syscall
    li $v0, 4
    la $a0, dash
    syscall
    #lay dia chi ten muc tu strings roi in
    la   $t0, names
    addi $t1, $s1, -1	# m - 1
    sll  $t1, $t1, 2	# 4 * (m - 1)
    add  $t0, $t0, $t1	# dia chi strings[m-1]
    lw   $a0, 0($t0)	# dia chi chuoi ten muc
    li   $v0, 4
    syscall
    li   $v0, 4
    la   $a0, nl
    syscall
    li   $v0, 10
    syscall
aqi_level:
    li   $v0, 1             # muc ban dau = 1
    slti $t0, $a0, 51       # AQI < 51?
    bne  $t0, $zero, lv
    li   $v0, 2
    slti $t0, $a0, 101
    bne  $t0, $zero, lv
    li   $v0, 3
    slti $t0, $a0, 151
    bne  $t0, $zero, lv
    li   $v0, 4
    slti $t0, $a0, 201
    bne  $t0, $zero, lv
    li   $v0, 5
    slti $t0, $a0, 301
    bne  $t0, $zero, lv
    li   $v0, 6             # con lai: 301..500
lv:
    jr   $ra