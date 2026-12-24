# TUGAS T15 ASSEMBLY MIPS - KASUS H (VOLUME BOLA)
# Kelompok 8
# Rumus    : V = (4/3) * phi * r^3, dengan phi = 3 -> V = 4 * r^3
#            (r^3 pakai mul, sedangkan * 4 pakai loop penjumlahan 4x)
# Register : $s0=r1, $s1=r2, $s2=V1, $s3=V2, $s4=kategori (0/1/2)
#            $t0=r^3 atau 8008, $t1=counter loop (4->0), $v0/$a0=syscall

.data
# Header kelompok dan petunjuk keluar
header:    .ascii  "T15 Assembly MIPS - Kelompok 8 (Kasus H: Volume Bola)\n"
           .ascii  "Anggota Kelompok:\n"
           .ascii  "1. Muhammad Reval Satria Pratama (1030325300015)\n"
           .ascii  "2. I Gede Arya Yoga Saputra (103032530026)\n"
           .ascii  "3. Fahri Al Kahfi (103032500049)\n"
           .ascii  "4. Farhan Haidar Arrasyid (103032500015)\n"
           .ascii  "-----------------------------------------------------\n"
           .asciiz "Petunjuk: Masukkan 8008 pada Jari-jari 1 untuk keluar\n"

# Pesan input, error validasi, dan keluar program
prompt_r1: .asciiz "\nMasukkan Jari-jari Bola 1 : "
prompt_r2: .asciiz "Masukkan Jari-jari Bola 2 : "
msg_err:   .asciiz "Error: Bilangan harus positif (> 0)! Silakan input ulang.\n"
msg_exit:  .asciiz "\nProgram selesai. Terima kasih.\n"

# Label output volume dan kategori perbandingan
msg_v1:     .asciiz "\nVolume Bola 1 = "
msg_v2:     .asciiz "\nVolume Bola 2 = "
msg_kat:    .asciiz "\nKategori      : "
kat_ringan: .asciiz "BOLA 1 LEBIH RINGAN\n"
kat_sama:   .asciiz "KEDUA BOLA SAMA BERAT\n"
kat_berat:  .asciiz "BOLA 1 LEBIH BERAT\n"

.text
.globl main

# Program utama: cetak header lalu loop panggil 3 prosedur
main:
    li   $v0, 4                 # syscall 4: cetak string
    la   $a0, header            # muat alamat header kelompok
    syscall

main_loop:
    jal  MASUKAN                # panggil prosedur input & validasi
    jal  HITUNG                 # panggil prosedur hitung volume & kategori
    jal  KELUARAN               # panggil prosedur cetak hasil
    j    main_loop              # ulangi terus sampai r1 == 8008

exit_prog:
    li   $v0, 4                 # syscall 4: cetak pesan keluar
    la   $a0, msg_exit
    syscall

    li   $v0, 10                # syscall 10: hentikan program
    syscall

# Prosedur MASUKAN: baca & validasi r1, r2 (> 0); 8008 pada r1 untuk keluar
# Output  : $s0 = r1, $s1 = r2
MASUKAN:
input_r1:
    li   $v0, 4                 # cetak prompt Jari-jari Bola 1
    la   $a0, prompt_r1
    syscall

    li   $v0, 5                 # syscall 5: baca integer ke $v0
    syscall

    li   $t0, 8008              # kode keluar program
    beq  $v0, $t0, exit_prog    # jika r1 == 8008, keluar program

    bgtz $v0, save_r1           # jika r1 > 0, valid -> simpan ke $s0
    li   $v0, 4                 # jika r1 <= 0, cetak pesan error
    la   $a0, msg_err
    syscall
    j    input_r1               # ulangi input r1

save_r1:
    move $s0, $v0               # simpan r1 ke $s0
input_r2:
    li   $v0, 4                 # cetak prompt Jari-jari Bola 2
    la   $a0, prompt_r2
    syscall

    li   $v0, 5                 # syscall 5: baca integer ke $v0
    syscall

    bgtz $v0, save_r2           # jika r2 > 0, valid -> simpan ke $s1
    li   $v0, 4                 # jika r2 <= 0, cetak pesan error
    la   $a0, msg_err
    syscall
    j    input_r2               # ulangi input r2

save_r2:
    move $s1, $v0               # simpan r2 ke $s1
    jr   $ra                    # kembali ke main_loop

# Prosedur HITUNG: V = 4 * r^3 (loop tambah 4x) & kategori ($s4: 0/1/2)
# Input   : $s0 = r1, $s1 = r2 | Output : $s2 = V1, $s3 = V2, $s4 = kategori
HITUNG:
    mul  $t0, $s0, $s0          # $t0 = r1^2
    mul  $t0, $t0, $s0          # $t0 = r1^3
    li   $s2, 0                 # inisialisasi V1 = 0
    li   $t1, 4                 # counter loop = 4
loop_v1:
    add  $s2, $s2, $t0          # penjumlahan berulang: V1 += r1^3
    addi $t1, $t1, -1           # counter--
    bgtz $t1, loop_v1           # ulangi selama counter > 0 (4x)

    mul  $t0, $s1, $s1          # $t0 = r2^2
    mul  $t0, $t0, $s1          # $t0 = r2^3
    li   $s3, 0                 # inisialisasi V2 = 0
    li   $t1, 4                 # counter loop = 4
loop_v2:
    add  $s3, $s3, $t0          # penjumlahan berulang: V2 += r2^3
    addi $t1, $t1, -1           # counter--
    bgtz $t1, loop_v2           # ulangi selama counter > 0 (4x)

    li   $s4, 1                 # default: sama berat ($s4 = 1)
    beq  $s2, $s3, akhir_hitung # jika V1 == V2, selesai ($s4 = 1)
    blt  $s2, $s3, bola1_ringan # jika V1 < V2, lompat ke set $s4 = 0
    li   $s4, 2                 # selain itu (V1 > V2), lebih berat ($s4 = 2)
    jr   $ra                    # kembali ke main_loop
bola1_ringan:
    li   $s4, 0                 # V1 < V2, lebih ringan ($s4 = 0)
akhir_hitung:
    jr   $ra                    # kembali ke main_loop

# Prosedur KELUARAN: cetak V1, V2, dan string kategori sesuai $s4
# Input   : $s2 = V1, $s3 = V2, $s4 = kategori (0/1/2)
KELUARAN:
    li   $v0, 4                 # cetak label Volume Bola 1
    la   $a0, msg_v1
    syscall
    li   $v0, 1                 # syscall 1: cetak integer V1
    move $a0, $s2
    syscall

    li   $v0, 4                 # cetak label Volume Bola 2
    la   $a0, msg_v2
    syscall
    li   $v0, 1                 # syscall 1: cetak integer V2
    move $a0, $s3
    syscall

    li   $v0, 4                 # cetak label Kategori ($v0 tetap 4)
    la   $a0, msg_kat
    syscall

    la   $a0, kat_ringan        # opsi 0: BOLA 1 LEBIH RINGAN
    beq  $s4, $zero, cetak_kat  # jika $s4 == 0, cetak kat_ringan
    la   $a0, kat_sama          # opsi 1: KEDUA BOLA SAMA BERAT
    beq  $s4, 1, cetak_kat      # jika $s4 == 1, cetak kat_sama
    la   $a0, kat_berat         # opsi 2: BOLA 1 LEBIH BERAT

cetak_kat:
    syscall                     # tampilkan string kategori ($v0 = 4)
    jr   $ra                    # kembali ke main_loop
