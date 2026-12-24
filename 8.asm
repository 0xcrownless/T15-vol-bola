# TUGAS T15 ASSEMBLY MIPS - KASUS H (VOLUME BOLA)
# Kelompok 8 

.data

header:    .ascii  "T15 Assembly MIPS - Kelompok 8 (Kasus H: Volume Bola)\n"
           .ascii  "Anggota Kelompok:\n"
           .ascii  "1. Muhammad Reval Satria Pratama (1030325300015)\n"
           .ascii  "2. I Gede Arya Yoga Saputra (103032530026)\n"
           .ascii  "3. Fahri Al Kahfi (103032500049)\n"
           .ascii  "4. Farhan Haidar Arrasyid (103032500015)\n"
           .ascii  "-----------------------------------------------------\n"
           .asciiz "Petunjuk: Masukkan 8008 pada Jari-jari 1 untuk keluar\n"

prompt_r1: .asciiz "\nMasukkan Jari-jari Bola 1 : "
prompt_r2: .asciiz "Masukkan Jari-jari Bola 2 : "
msg_err:   .asciiz "Error: Bilangan harus positif (> 0)! Silakan input ulang.\n"
msg_exit:  .asciiz "\nProgram selesai. Terima kasih.\n"

msg_v1:     .asciiz "\nVolume Bola 1 = "
msg_v2:     .asciiz "\nVolume Bola 2 = "
msg_kat:    .asciiz "\nKategori      : "
kat_ringan: .asciiz "BOLA 1 LEBIH RINGAN\n"
kat_sama:   .asciiz "KEDUA BOLA SAMA BERAT\n"
kat_berat:  .asciiz "BOLA 1 LEBIH BERAT\n"


.text
.globl main

main:
    li   $v0, 4                
    la   $a0, header
    syscall

main_loop:
    jal  MASUKAN                
    jal  HITUNG                 
    jal  KELUARAN              
    j    main_loop             

exit_prog:
    li   $v0, 4                 
    la   $a0, msg_exit
    syscall

    li   $v0, 10               
    syscall



# Output  : $s0 = r1, $s1 = r2
MASUKAN:
input_r1:
    li   $v0, 4                
    la   $a0, prompt_r1
    syscall

    li   $v0, 5                
    syscall

    li   $t0, 8008              
    beq  $v0, $t0, exit_prog    

    bgtz $v0, save_r1           
    li   $v0, 4              
    la   $a0, msg_err
    syscall
    j    input_r1             

save_r1:
    move $s0, $v0              
input_r2:
    li   $v0, 4                 
    la   $a0, prompt_r2
    syscall

    li   $v0, 5                 
    syscall

    bgtz $v0, save_r2           
    li   $v0, 4                 
    la   $a0, msg_err
    syscall
    j    input_r2             

save_r2:
    move $s1, $v0            
    jr   $ra                   

HITUNG:
    mul  $t0, $s0, $s0
    mul  $t0, $t0, $s0
    li   $s2, 0
    li   $t1, 4
loop_v1:
    add  $s2, $s2, $t0
    addi $t1, $t1, -1
    bgtz $t1, loop_v1

    mul  $t0, $s1, $s1
    mul  $t0, $t0, $s1
    li   $s3, 0
    li   $t1, 4
loop_v2:
    add  $s3, $s3, $t0
    addi $t1, $t1, -1
    bgtz $t1, loop_v2

    li   $s4, 1
    beq  $s2, $s3, akhir_hitung
    blt  $s2, $s3, bola1_ringan
    li   $s4, 2
    jr   $ra
bola1_ringan:
    li   $s4, 0
akhir_hitung:
    jr   $ra

KELUARAN:
    li   $v0, 4
    la   $a0, msg_v1
    syscall
    li   $v0, 1
    move $a0, $s2
    syscall

    li   $v0, 4
    la   $a0, msg_v2
    syscall
    li   $v0, 1
    move $a0, $s3
    syscall

    li   $v0, 4
    la   $a0, msg_kat
    syscall

    la   $a0, kat_ringan
    beq  $s4, $zero, cetak_kat
    la   $a0, kat_sama
    beq  $s4, 1, cetak_kat
    la   $a0, kat_berat

cetak_kat:
    syscall
    jr   $ra
