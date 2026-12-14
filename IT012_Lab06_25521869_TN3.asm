.data
aqi: .word 62, 58, 55, 52, 50, 57, 78, 112, 135, 128, 104, 92
     .word 85, 80, 83, 95, 118, 300, 168, 155, 131, 108, 88, 70
cnt: .word 0, 0, 0, 0, 0, 0 #count gio cua muc
n1: .asciiz "Tot"
n2: .asciiz "Trung binh"
n3: .asciiz "Kem"
n4: .asciiz "Xau"
n5: .asciiz "Rat xau"
n6: .asciiz "Nguy hai"
c2ham: .asciiz ": "
hrs: .asciiz " gio\n"
bad: .asciiz "Tu muc Kem tro len: "
m1: .asciiz "Cao nhat: "
m2: .asciiz " luc "
names: .word n1, n2, n3, n4, n5, n6
.text
.globl main
main:
    li $s0, 111  #2 gia tri de kiem tra
    li $s1, 222
    la $a0, aqi
    li $a1, 24
    la $a2, cnt
    jal day_report
    add $s2, $v0, $zero  #so gio tu muc kem tro len
    la $a0, cnt
    jal print_counts
    li $v0, 4
    la $a0, bad
    syscall
    li $v0, 1
    add $a0, $s2, $zero
    syscall
    li $v0, 4
    la $a0, hrs
    syscall
    la $a0, aqi
    li $a1, 24
    jal max_hour
    add $s3, $v0, $zero  #aqi cao nhat
    add $s4, $v1, $zero  #gio cao nhat
    li $v0, 4
    la $a0, m1
    syscall
    li $v0, 1
    add $a0, $s3, $zero
    syscall
    li $v0, 4
    la $a0, m2
    syscall
    li $v0, 1
    add $a0, $s4, $zero
    syscall
    li $v0, 4
    la $a0, hrs
    syscall
    li $v0, 10
    syscall

#$a0 dia chi aqi, $a1 so gio, $a2 dia chi cnt
#tra ve $v0 = so gio co muc >= 3
#khung 24 byte: $ra, $s0-$s4 (aqi, n, cnt, i, dem)
day_report:
    addi $sp, $sp, -24
    sw $ra, 0($sp)
    sw $s0, 4($sp)
    sw $s1, 8($sp)
    sw $s2, 12($sp)
    sw $s3, 16($sp)
    sw $s4, 20($sp)
    add $s0, $a0, $zero
    add $s1, $a1, $zero
    add $s2, $a2, $zero
    li $s3, 0   # i
    li $s4, 0   # dem
dr_loop:
    beq $s3, $s1, dr_done
    sll $t0, $s3, 2
    add $t0, $t0, $s0
    lw $a0, 0($t0)   # a0 = aqi[i]
    jal aqi_level
    addi $t1, $v0, -1
    sll $t1, $t1, 2
    add $t1, $t1, $s2   # dia chi cnt[muc-1]
    lw $t2, 0($t1)
    addi $t2, $t2, 1
    sw $t2, 0($t1)
    slti $t0, $v0, 3
    bne $t0, $zero, dr_next
    addi $s4, $s4, 1   # muc >= 3 thi dem++
dr_next:
    addi $s3, $s3, 1
    j dr_loop
dr_done:
    add $v0, $s4, $zero
    lw $ra, 0($sp)
    lw $s0, 4($sp)
    lw $s1, 8($sp)
    lw $s2, 12($sp)
    lw $s3, 16($sp)
    lw $s4, 20($sp)
    addi $sp, $sp, 24
    jr $ra
aqi_level:
    li   $v0, 1	# muc ban dau = 1
    slti $t0, $a0, 51	# AQI < 51?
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
    li   $v0, 6 # con lai: 301..500
lv:
    jr $ra
#$a0 dia chi mang, $a1 so phan tu
max_hour:
    lw $v0, 0($a0) # max = a[0]
    li $v1, 0
    li $t0, 1 # i = 1
mloop:
    beq $t0, $a1, mend
    sll $t1, $t0, 2
    add $t1, $t1, $a0
    lw $t2, 0($t1) # a[i]
    slt $t3, $v0, $t2 # max < a[i] ?
    beq $t3, $zero, mnext
    add $v0, $t2, $zero
    add $v1, $t0, $zero
mnext:
    addi $t0, $t0, 1
    j mloop
mend:
    jr $ra

#print_counts: $a0 = dia chi cnt
print_counts:
    add $t0, $a0, $zero # con tro vao cnt
    la $t1, names # con tro vao bang ten
    li $t2, 6 # so muc con lai
pc_loop:
    beq $t2, $zero, pc_done
    li $v0, 4
    lw $a0, 0($t1) # ten muc
    syscall
    la $a0, c2ham
    syscall
    li $v0, 1
    lw $a0, 0($t0) # so gio cua muc
    syscall
    li $v0, 4
    la $a0, hrs
    syscall
    addi $t0, $t0, 4
    addi $t1, $t1, 4
    addi $t2, $t2, -1
    j pc_loop
pc_done:
    jr $ra